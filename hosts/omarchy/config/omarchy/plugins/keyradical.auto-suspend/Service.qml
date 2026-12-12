import QtQuick
import Quickshell.Io
import Quickshell.Wayland

// Omarchy's idle service only starts the screensaver and locks; this suspends.
Item {
  // Injected by omarchy-shell (the service loader).
  property var shell: null

  IdleMonitor {
    timeout: 30 * 60 // seconds
    // Video playback and calls keep the computer awake.
    respectInhibitors: true
    onIsIdleChanged: if (isIdle) suspend.running = true
  }

  // Super+Ctrl+I (Stay Awake) creates this file; it stops the suspend too.
  Process {
    id: suspend
    command: ["bash", "-c", "[[ -e ~/.local/state/omarchy/indicators/stay-awake ]] || systemctl suspend"]
  }
}
