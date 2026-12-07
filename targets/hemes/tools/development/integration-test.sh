#!/usr/bin/env bash
# ==============================================================================
# Hemes End-to-End Integration Test
# - Installs backend & frontend npm dependencies
# - Verifies PostgreSQL (5432), Node.js Backend (8000), and React Frontend (3000)
# - Tests cross-tier connectivity (Frontend -> Backend -> PostgreSQL + WebSocket)
# - Cleans up test processes and test DB rows on exit, reporting any failures
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HEMES_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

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
        kill "$BACKEND_PID" 2>/dev/null || true
        wait "$BACKEND_PID" 2>/dev/null || true
        echo "[*] Stopped test backend (PID $BACKEND_PID)"
    fi

    if [ -n "$FRONTEND_PID" ] && kill -0 "$FRONTEND_PID" 2>/dev/null; then
        kill "$FRONTEND_PID" 2>/dev/null || true
        wait "$FRONTEND_PID" 2>/dev/null || true
        echo "[*] Stopped test frontend (PID $FRONTEND_PID)"
    fi

    # Remove temporary test users created during the run
    PGPASSWORD=postgres psql -h 127.0.0.1 -U postgres -d hemes \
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
        echo "  Logs saved at: $BACKEND_LOG and $FRONTEND_LOG"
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
echo "  2. Testing PostgreSQL Server (Port 5432)"
echo "============================================================"

if ! pg_isready -h 127.0.0.1 -p 5432 >/dev/null 2>&1; then
    sudo systemctl start postgresql 2>/dev/null || true
    sleep 2
fi

if pg_isready -h 127.0.0.1 -p 5432 >/dev/null 2>&1; then
    record_pass "PostgreSQL is accepting connections on 127.0.0.1:5432"

    # Ensure database and schema exist
    sudo -u postgres psql -tc "SELECT 1 FROM pg_database WHERE datname = 'hemes'" 2>/dev/null | grep -q 1 || \
        sudo -u postgres psql -c "CREATE DATABASE hemes;" >/dev/null 2>&1 || true

    if PGPASSWORD=postgres psql -h 127.0.0.1 -U postgres -d hemes -f "$HEMES_ROOT/database/migrations/001_create_users.sql" >/dev/null 2>&1; then
        record_pass "PostgreSQL 'hemes' database and users schema verified"
    else
        record_fail "PostgreSQL schema migration failed (check postgres user password/pg_hba.conf)"
    fi
else
    record_fail "PostgreSQL server is NOT running or unreachable on 127.0.0.1:5432"
fi

echo ""
echo "============================================================"
echo "  3. Starting & Testing Node.js Backend (Port 8000)"
echo "============================================================"

if ss -lnt | grep -q ':8000 '; then
    record_fail "Port 8000 is already in use before test started"
else
    (cd "$HEMES_ROOT/apps/backend" && node src/server.js >"$BACKEND_LOG" 2>&1) &
    BACKEND_PID=$!

    for _ in $(seq 1 15); do
        if curl -sf http://127.0.0 >/dev/null 2>&1; then
            break
        fi
        sleep 0.5
    done

    HEALTH_RES=$(curl -sf http://127.0.0 || true)
    if echo "$HEALTH_RES" | grep -q '"status":"ok"'; then
        record_pass "Backend HTTP server responded healthy on port 8000"
    else
        record_fail "Backend failed to start or respond on port 8000 (see $BACKEND_LOG)"
    fi
fi

echo ""
echo "============================================================"
echo "  4. Testing Backend <-> PostgreSQL & WebSocket Relay"
echo "============================================================"

TS=$(date +%s)
USER_A="inttest_a_${TS}"
USER_B="inttest_b_${TS}"

REG_A=$(curl -sf -X POST http://127.0.0 \
    -H "Content-Type: application/json" \
    -d "{\"username\":\"$USER_A\",\"password\":\"Pass1234\"}" || true)

REG_B=$(curl -sf -X POST http://127.0.0 \
    -H "Content-Type: application/json" \
    -d "{\"username\":\"$USER_B\",\"password\":\"Pass1234\"}" || true)

if echo "$REG_A" | grep -q '"token"' && echo "$REG_B" | grep -q '"token"'; then
    record_pass "Backend <-> PostgreSQL write verified (registered $USER_A and $USER_B)"
else
    record_fail "Backend could not register users in PostgreSQL (check DB connection/credentials)"
fi

LOGIN_A=$(curl -sf -X POST http://127.0.0 \
    -H "Content-Type: application/json" \
    -d "{\"username\":\"$USER_A\",\"password\":\"Pass1234\"}" || true)

TOKEN_A=$(node -e "try { console.log(JSON.parse(process.argv[1]).token || ''); } catch { console.log(''); }" "$LOGIN_A")
TOKEN_B=$(node -e "try { console.log(JSON.parse(process.argv[1]).token || ''); } catch { console.log(''); }" "$REG_B")

if [ -n "$TOKEN_A" ]; then
    record_pass "Backend <-> PostgreSQL read/auth verified (login returned JWT)"
else
    record_fail "Backend login query against PostgreSQL failed"
fi

SEARCH_RES=$(curl -sf "http://127.0.0" \
    -H "Authorization: Bearer $TOKEN_A" || true)

if echo "$SEARCH_RES" | grep -q "$USER_B"; then
    record_pass "Friend discovery verified ($USER_A found $USER_B via PostgreSQL)"
else
    record_fail "Friend search endpoint failed to locate registered peer"
fi

# Verify two WebSocket clients can connect to Backend and relay a live message
WS_CHECK=$(NODE_PATH="$HEMES_ROOT/apps/backend/node_modules" node -e '
const WebSocket = require("ws");
const tokenA = process.argv[1];
const tokenB = process.argv[2];
const userB = process.argv[3];

const wsA = new WebSocket(`ws://127.0.0.1:8000/ws?token=${tokenA}`);
const wsB = new WebSocket(`ws://127.0.0.1:8000/ws?token=${tokenB}`);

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
' "$TOKEN_A" "$TOKEN_B" "$USER_B" 2>/dev/null || echo "WS_ERROR")

if [ "$WS_CHECK" = "RELAY_OK" ]; then
    record_pass "WebSocket real-time relay verified ($USER_A -> Backend -> $USER_B)"
else
    record_fail "WebSocket message relay failed ($WS_CHECK)"
fi

echo ""
echo "============================================================"
echo "  5. Starting & Testing React Frontend (Port 3000)"
echo "============================================================"

if ss -lnt | grep -q ':3000 '; then
    record_fail "Port 3000 is already in use before test started"
else
    (cd "$HEMES_ROOT/apps/web-client" && npm run dev >"$FRONTEND_LOG" 2>&1) &
    FRONTEND_PID=$!

    for _ in $(seq 1 20); do
        if curl -sf http://127.0.0.1:3000 >/dev/null 2>&1; then
            break
        fi
        sleep 0.5
    done

    FRONT_HTML=$(curl -sf http://127.0.0.1:3000 || true)
    if echo "$FRONT_HTML" | grep -q "Hemes"; then
        record_pass "React frontend server served index.html on port 3000"
    else
        record_fail "React frontend failed to start or respond on port 3000 (see $FRONTEND_LOG)"
    fi

    # Verify Frontend -> Backend visibility (CORS & API route reachable from Frontend origin)
    CORS_HEADERS=$(curl -sI -X OPTIONS http://127.0.0 \
        -H "Origin: http://127.0.0.1:3000" \
        -H "Access-Control-Request-Method: GET" || true)

    if echo "$CORS_HEADERS" | grep -qi "Access-Control-Allow-Origin"; then
        record_pass "Frontend (3000) <-> Backend (8000) cross-origin visibility verified"
    else
        record_fail "Frontend (3000) cannot communicate with Backend (8000) due to missing CORS headers"
    fi
fi

if [ ${#FAILURES[@]} -ne 0 ]; then
    exit 1
fi
