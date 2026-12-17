# 🎮 Xbox-to-VM

**Xbox-to-VM** is a lightweight, zero-latency wireless bridge designed to route modern Bluetooth gamepads (such as **Xbox Series X|S** and **Xbox One** controllers) from a modern Windows 10/11 host into legacy virtual machines (like **Windows 7 32-bit** on VMware or VirtualBox). 

Play your favorite childhood PC classics wirelessly without bulky hardware adapters (like 8BitDo or official wireless dongles) and without occupying physical USB ports.

---

## 🌟 Key Features

*   **100% Wireless via Bluetooth:** Pair your modern Xbox controller directly to your Windows 11 host PC over native Bluetooth.
*   **Sub-Millisecond Latency:** Transmits raw 12-byte gamepad packets over local UDP at ~125 Hz for lag-free, responsive input.
*   **Zero Bloat & Invisible:** Operates silently in the background on both systems:
    *   **Host:** Managed via Windows Task Scheduler (`pythonw.exe`, 0% CPU when controller is idle).
    *   **Guest VM:** Native lightweight background process (0% CPU, ~2.5 MB RAM).
*   **Tested & Verified Games:** Confirmed working in *Disney's Tarzan* (1999), *Disney's Dinosaur* (2000), *102 Dalmatians: Puppies to the Rescue* (2000), *Disney Pixar Cars* (2006), and *Disney Pixar WALL-E* (2008).
*   **Self-Compiling Guest:** The guest installer automatically compiles the receiver from pure C# source code on the target machine using Windows built-in tools — no third-party precompiled executables required.

---

## 🚀 Installation & Setup Guide

### 1. Get the Project
Download the latest `.zip` from [Releases](https://github.com/Quazzy23/Xbox-to-VM/releases), or clone the repo:
`git clone https://github.com/Quazzy23/Xbox-to-VM.git`

### 2. Guest VM Setup (Windows 7)
1.  **Install vJoy Driver:**
    *   Download and install [vJoy v2.1.8](https://sourceforge.net/projects/vjoystick/files/Beta%202.x/2.1.8.39-270518/vJoySetup.exe/download) inside the Windows 7 VM.
2.  **Configure vJoy:**
    *   Open **Configure vJoy** from the Start Menu.
    *   **Axes:** Check `X`, `Y`, `Z`, `Rx`, `Ry` *(leave `Rz` unchecked)*.
    *   **Number of Buttons:** Set to `10`.
    *   **POV Hat Switch:** Select `Continuous`, count `1`.
    *   **Force Feedback:** Ensure `Enable Effects` is checked.
    *   Click **Apply**.
3.  **Install Receiver:**
    *   Copy the **`guest/`** folder into the VM (e.g., into `Documents`).
    *   Run **`install_guest.bat`** → **Run as Administrator**.
    *   The script will automatically detect vJoy, compile `XboxReceiver.exe`, configure the firewall, and register the background startup task.

### 3. Host Setup (Windows 10 / 11)
1.  **Pair Controller:** Turn on your Xbox controller and pair it to your host PC via **Windows Bluetooth Settings**.
2.  **Install Host Service:**
    *   Open the **`host/`** folder.
    *   Run **`install_host.bat`** → **Run as Administrator**.
    *   Enter your Windows 7 VM local IPv4 address (find it by running `ipconfig` inside the VM).
    *   Verify execution via `taskschd.msc` (ensure `XboxToVMTransceiver` state is **Running**).

### 4. Playing Games
*   **Classic Games:** Launch your game (*Tarzan*, *Dinosaur*, *102 Dalmatians*, *Cars*) — the controller works immediately.
*   **XInput Era Games (e.g., WALL-E):**
    *   Some games from 2007–2012 require an Xbox 360 controller via XInput.
    *   Simply copy both files from the **`extras/`** folder (`xinput1_3.dll` and `x360ce.ini`) directly into the folder containing the game's executable (`.exe`).

### 5. Uninstallation
*   **Host:** Run **`host/uninstall_host.bat`** as Administrator to remove the background task and local config.
*   **Guest:** Run **`guest/uninstall_guest.bat`** as Administrator inside the VM to stop the receiver, clean up firewall rules, and remove startup entries.

---

## 👥 Authors & Credits

*   **Project Lead:** Quazzy ([@Quazzy23](https://github.com/Quazzy23))
*   **Development:** Created with the support of Google AI Gemini.