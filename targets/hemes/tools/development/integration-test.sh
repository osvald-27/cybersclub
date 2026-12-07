#!/usr/bin/env bash
# ==============================================================================
# Hemes End-to-End Integration Test
# - Installs backend & frontend npm dependencies
# - Auto-repairs PostgreSQL glibc collation mismatches & initializes 'hemes' DB
# - Tests PostgreSQL (5432), Node.js Backend (8000), and React Frontend (3000)
# - Verifies cross-tier connectivity (Frontend -> Backend -> PostgreSQL + WebSocket)
# - Shuts down test processes & cleans test DB rows on exit
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HEMES_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

HOST="127.0.0.1"
BACKEND_PORT="8000"
FRONTEND_PORT="3000"
API_URL="http://${HOST}:${BACKEND_PORT}/api"
FRONT_URL="http://${HOST}:${FRONTEND_PORT}"

BACKEND_PID=""
FRONTEND_PID=""
BACKEND_LOG="/tmp/hemes-test-backend.log"
FRONTEND_LOG="/tmp/hemes-test-frontend.log"

FAILURES=()

record_fail() {
    FAILURES+=("$1")
    echo "[FAIL] $1"
}

record_pass() {
    echo "[PASS] $1"
}

cleanup() {
    echo ""
    echo "============================================================"
    echo "  Shutting down test processes & cleaning test data..."
    echo "============================================================"

    if [ -n "$BACKEND_PID" ] && kill -0 "$BACKEND_PID" 2>/dev/null; then
        pkill -P "$BACKEND_PID" 2>/dev/null || true
        kill "$BACKEND_PID" 2>/dev/null || true
        wait "$BACKEND_PID" 2>/dev/null || true
        echo "[*] Stopped test backend (PID $BACKEND_PID)"
    fi

    if [ -n "$FRONTEND_PID" ] && kill -0 "$FRONTEND_PID" 2>/dev/null; then
        pkill -P "$FRONTEND_PID" 2>/dev/null || true
        kill "$FRONTEND_PID" 2>/dev/null || true
        wait "$FRONTEND_PID" 2>/dev/null || true
        echo "[*] Stopped test frontend (PID $FRONTEND_PID)"
    fi

    pkill -f "vite --host 0.0.0.0 --port ${FRONTEND_PORT}" 2>/dev/null || true

    PGPASSWORD=postgres psql -h "$HOST" -U postgres -d hemes \
        -c "DELETE FROM users WHERE username LIKE 'inttest_%';" >/dev/null 2>&1 || true

    echo ""
    echo "============================================================"
    echo "  INTEGRATION TEST SUMMARY"
    echo "============================================================"
    if [ ${#FAILURES[@]} -eq 0 ]; then
        echo "  ALL CHECKS PASSED: PostgreSQL, Backend, and Frontend see each other."
    else
        echo "  FAILED CHECKS (${#FAILURES[@]}):"
        for err in "${FAILURES[@]}"; do
            echo "   - $err"
        done
        echo ""
        echo "  --- Backend Log ($BACKEND_LOG) ---"
        tail -n 15 "$BACKEND_LOG" 2>/dev/null || true
        echo "  --- Frontend Log ($FRONTEND_LOG) ---"
        tail -n 15 "$FRONTEND_LOG" 2>/dev/null || true
    fi
    echo "============================================================"
}

trap cleanup EXIT

echo "============================================================"
echo "  1. Installing Packages & Dependencies"
echo "============================================================"

if (cd "$HEMES_ROOT/apps/backend" && npm install --no-audit --no-fund); then
    record_pass "Backend npm packages installed"
else
    record_fail "Backend npm install failed"
fi

if (cd "$HEMES_ROOT/apps/web-client" && npm install --no-audit --no-fund); then
    record_pass "Frontend npm packages installed"
else
    record_fail "Frontend npm install failed"
fi

echo ""
echo "============================================================"
echo "  2. Preparing & Testing PostgreSQL Server (Port 5432)"
echo "============================================================"

if ! pg_isready -h "$HOST" -p 5432 >/dev/null 2>&1; then
    sudo systemctl start postgresql 2>/dev/null || true
    sleep 2
fi

if pg_isready -h "$HOST" -p 5432 >/dev/null 2>&1; then
    record_pass "PostgreSQL is accepting connections on ${HOST}:5432"

    # Auto-fix glibc collation version mismatches (common on Kali/rolling Linux)
    # and ensure 'postgres' password + 'hemes' database exist
    sudo -u postgres psql -c "ALTER USER postgres WITH PASSWORD 'postgres';" >/dev/null 2>&1 || true
    sudo -u postgres psql -d postgres -c "REINDEX DATABASE postgres;" -c "ALTER DATABASE postgres REFRESH COLLATION VERSION;" >/dev/null 2>&1 || true
    sudo -u postgres psql -d template1 -c "REINDEX DATABASE template1;" -c "ALTER DATABASE template1 REFRESH COLLATION VERSION;" >/dev/null 2>&1 || true

    if ! sudo -u postgres psql -tc "SELECT 1 FROM pg_database WHERE datname = 'hemes'" 2>/dev/null | grep -q 1; then
        echo "[*] Creating 'hemes' database..."
        sudo -u postgres psql -c "CREATE DATABASE hemes;" >/dev/null 2>&1 || true
    fi

    DB_ERR=$(PGPASSWORD=postgres psql -h "$HOST" -U postgres -d hemes \
        -f "$HEMES_ROOT/database/migrations/001_create_users.sql" 2>&1)
    if [ $? -eq 0 ]; then
        record_pass "PostgreSQL 'hemes' TCP auth, collation, and users schema verified"
    else
        record_fail "PostgreSQL TCP auth/schema failed: $DB_ERR"
    fi
else
    record_fail "PostgreSQL server is NOT running or unreachable on ${HOST}:5432"
fi

echo ""
echo "============================================================"
echo "  3. Starting & Testing Node.js Backend (Port ${BACKEND_PORT})"
echo "============================================================"

if ss -lnt | grep -q ":${BACKEND_PORT} "; then
    record_fail "Port ${BACKEND_PORT} is already in use before test started"
else
    (cd "$HEMES_ROOT/apps/backend" && node src/server.js >"$BACKEND_LOG" 2>&1) &
    BACKEND_PID=$!

    for _ in $(seq 1 15); do
        if curl -sf "${API_URL}/health" >/dev/null 2>&1; then
            break
        fi
        sleep 0.5
    done

    HEALTH_RES=$(curl -sf "${API_URL}/health" || true)
    if echo "$HEALTH_RES" | grep -q '"status":"ok"'; then
        record_pass "Backend HTTP server responded healthy on port ${BACKEND_PORT}"
    else
        record_fail "Backend failed to start or respond on port ${BACKEND_PORT}"
    fi
fi

echo ""
echo "============================================================"
echo "  4. Testing Backend <-> PostgreSQL & WebSocket Relay"
echo "============================================================"

TS=$(date +%s)
USER_A="inttest_a_${TS}"
USER_B="inttest_b_${TS}"

REG_A=$(curl -sf -X POST "${API_URL}/auth/register" \
    -H "Content-Type: application/json" \
    -d "{\"username\":\"$USER_A\",\"password\":\"Pass1234\"}" || true)

REG_B=$(curl -sf -X POST "${API_URL}/auth/register" \
    -H "Content-Type: application/json" \
    -d "{\"username\":\"$USER_B\",\"password\":\"Pass1234\"}" || true)

if echo "$REG_A" | grep -q '"token"' && echo "$REG_B" | grep -q '"token"'; then
    record_pass "Backend <-> PostgreSQL write verified (registered $USER_A and $USER_B)"
else
    record_fail "Backend could not register users in PostgreSQL"
fi

LOGIN_A=$(curl -sf -X POST "${API_URL}/auth/login" \
    -H "Content-Type: application/json" \
    -d "{\"username\":\"$USER_A\",\"password\":\"Pass1234\"}" || true)

TOKEN_A=$(node -e "try { console.log(JSON.parse(process.argv[1]).token || ''); } catch { console.log(''); }" "$LOGIN_A")
TOKEN_B=$(node -e "try { console.log(JSON.parse(process.argv[1]).token || ''); } catch { console.log(''); }" "$REG_B")

if [ -n "$TOKEN_A" ]; then
    record_pass "Backend <-> PostgreSQL read/auth verified (login returned JWT)"
else
    record_fail "Backend login query against PostgreSQL failed"
fi

SEARCH_RES=$(curl -sf "${API_URL}/users/search?q=${USER_B}" \
    -H "Authorization: Bearer $TOKEN_A" || true)

if echo "$SEARCH_RES" | grep -q "$USER_B"; then
    record_pass "Friend discovery verified ($USER_A found $USER_B via PostgreSQL)"
else
    record_fail "Friend search endpoint failed to locate registered peer"
fi

WS_CHECK=$(NODE_PATH="$HEMES_ROOT/apps/backend/node_modules" node -e '
const WebSocket = require("ws");
const host = process.argv[1];
const port = process.argv[2];
const tokenA = process.argv[3];
const tokenB = process.argv[4];
const userB = process.argv[5];

const wsA = new WebSocket(`ws://${host}:${port}/ws?token=${tokenA}`);
const wsB = new WebSocket(`ws://${host}:${port}/ws?token=${tokenB}`);

const timer = setTimeout(() => { console.log("TIMEOUT"); process.exit(1); }, 4000);

let openCount = 0;
function onOpen() {
    openCount++;
    if (openCount === 2) {
        wsA.send(JSON.stringify({ type: "MSG_SEND", to: userB, text: "ping-from-a" }));
    }
}

wsA.on("open", onOpen);
wsB.on("open", onOpen);
wsB.on("message", (data) => {
    const pkt = JSON.parse(data.toString());
    if (pkt.type === "MSG_DELIVER" && pkt.text === "ping-from-a") {
        clearTimeout(timer);
        console.log("RELAY_OK");
        wsA.close();
        wsB.close();
        process.exit(0);
    }
});
' "$HOST" "$BACKEND_PORT" "$TOKEN_A" "$TOKEN_B" "$USER_B" 2>/dev/null || echo "WS_ERROR")

if [ "$WS_CHECK" = "RELAY_OK" ]; then
    record_pass "WebSocket real-time relay verified ($USER_A -> Backend -> $USER_B)"
else
    record_fail "WebSocket message relay failed ($WS_CHECK)"
fi

echo ""
echo "============================================================"
echo "  5. Starting & Testing React Frontend (Port ${FRONTEND_PORT})"
echo "============================================================"

if ss -lnt | grep -q ":${FRONTEND_PORT} "; then
    record_fail "Port ${FRONTEND_PORT} is already in use before test started"
else
    (cd "$HEMES_ROOT/apps/web-client" && npm run dev >"$FRONTEND_LOG" 2>&1) &
    FRONTEND_PID=$!

    for _ in $(seq 1 20); do
        if curl -sf "$FRONT_URL" >/dev/null 2>&1; then
            break
        fi
        sleep 0.5
    done

    FRONT_HTML=$(curl -sf "$FRONT_URL" || true)
    if echo "$FRONT_HTML" | grep -q "Hemes"; then
        record_pass "React frontend server served index.html on port ${FRONTEND_PORT}"
    else
        record_fail "React frontend failed to start or respond on port ${FRONTEND_PORT}"
    fi

    CORS_HEADERS=$(curl -sI -X OPTIONS "${API_URL}/health" \
        -H "Origin: ${FRONT_URL}" \
        -H "Access-Control-Request-Method: GET" || true)

    if echo "$CORS_HEADERS" | grep -qi "Access-Control-Allow-Origin"; then
        record_pass "Frontend (${FRONTEND_PORT}) <-> Backend (${BACKEND_PORT}) cross-origin visibility verified"
    else
        record_fail "Frontend (${FRONTEND_PORT}) cannot communicate with Backend (${BACKEND_PORT}) due to missing CORS headers"
    fi
fi

if [ ${#FAILURES[@]} -ne 0 ]; then
    exit 1
fi
