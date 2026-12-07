import subprocess
import sys

target = sys.argv[1] if len(sys.argv) > 1 else "127.0.0.1"
port = sys.argv[2] if len(sys.argv) > 2 else "6000"

print(f"[*] Re-running handshake test against {target}:{port} to verify remediation...")
result = subprocess.run(
    [sys.executable, "session4/lab/attack/test_handshake.py", target, port],
    capture_output=True,
    text=True
)
print(result.stdout.strip())

if "SECURE" in result.stdout:
    print("[PASS] Remediation verified: unauthenticated peer rejected.")
else:
    print("[FAIL] Target still accepts unauthenticated connections.")
