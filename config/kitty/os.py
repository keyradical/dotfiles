# kitty runs this through `geninclude` and reads what it prints as config:
# the OS defaults, followed by an optional hostname-specific override.
import re
import socket
import sys
from pathlib import Path

print("include macos.conf" if sys.platform == "darwin" else "include linux.conf")

hostname = socket.gethostname().split(".", 1)[0].lower()
if re.fullmatch(r"[A-Za-z0-9_-]+", hostname):
    machine_config = Path(__file__).resolve().parent / "machines" / f"{hostname}.conf"
    if machine_config.is_file():
        print(f"include machines/{hostname}.conf")
