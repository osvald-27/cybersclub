import sys
import urllib.request
import json

host = sys.argv[1] if len(sys.argv) > 1 else "127.0.0.1"
url = f"http://{host}:8000/api/health"

print(f"[*] Querying {url} ...")
try:
    with urllib.request.urlopen(url, timeout=3) as resp:
        print(f"[+] Status: {resp.status}")
        print(f"[+] Headers:\n{resp.headers}")
        body = json.loads(resp.read().decode())
        print(f"[+] JSON Body: {body}")
except Exception as err:
    print(f"[-] Request failed: {err}")
