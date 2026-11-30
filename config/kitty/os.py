# kitty runs this through `geninclude` and reads what it prints as config:
# the include for this OS (macOS or Omarchy).
import sys

print("include macos.conf" if sys.platform == "darwin" else "include linux.conf")
