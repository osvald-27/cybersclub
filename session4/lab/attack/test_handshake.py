import socket
import struct
import sys

TARGET = sys.argv[1] if len(sys.argv) > 1 else "127.0.0.1"
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 6000

print(f"[*] Probing C Emes peer at {TARGET}:{PORT} ...")
try:
    with socket.create_connection((TARGET, PORT), timeout=3) as sock:
        # Send 4-byte TCP protocol magic ("TCP\0" = 0x54435000) without any identity proof
        magic = struct.pack("!I", 0x54435000)
        sock.sendall(magic)

        response = sock.recv(1)
        if response == b"\x01":
            print("[!] VULNERABLE: Connection accepted (0x01).")
            print("[!] Finding: Protocol compatibility was treated as authentication. No peer identity verified.")
        elif response == b"\xff":
            print("[+] SECURE: Connection rejected (0xFF).")
        else:
            print(f"[?] Unexpected response: {response.hex()}")
except OSError as err:
    print(f"[-] Connection failed: {err}")
