import ctypes
import json
import os
import socket
import struct
import sys
import time

DEFAULT_PORT = 55155
CONFIG_FILE = "config.json"


class XINPUT_GAMEPAD(ctypes.Structure):
    _fields_ = [
        ("wButtons", ctypes.c_ushort),
        ("bLeftTrigger", ctypes.c_ubyte),
        ("bRightTrigger", ctypes.c_ubyte),
        ("sThumbLX", ctypes.c_short),
        ("sThumbLY", ctypes.c_short),
        ("sThumbRX", ctypes.c_short),
        ("sThumbRY", ctypes.c_short),
    ]


class XINPUT_STATE(ctypes.Structure):
    _fields_ = [
        ("dwPacketNumber", ctypes.c_uint32),
        ("Gamepad", XINPUT_GAMEPAD),
    ]


def load_config():
    base_dir = os.path.dirname(os.path.abspath(sys.argv[0]))
    config_path = os.path.join(base_dir, CONFIG_FILE)
    if not os.path.exists(config_path):
        print(f"Error: '{CONFIG_FILE}' not found! Run install_service.bat first.")
        return None, None
    try:
        with open(config_path, "r", encoding="utf-8") as f:
            data = json.load(f)
            return data.get("vm_ip", ""), int(data.get("port", DEFAULT_PORT))
    except Exception as e:
        print(f"Error reading config: {e}")
        return None, None


def pack_gamepad(g):
    return struct.pack(
        "<HBBhhhh",
        g.wButtons,
        g.bLeftTrigger,
        g.bRightTrigger,
        g.sThumbLX,
        g.sThumbLY,
        g.sThumbRX,
        g.sThumbRY,
    )


def main():
    if len(sys.argv) > 1:
        vm_ip = sys.argv[1]
        port = DEFAULT_PORT
    else:
        vm_ip, port = load_config()
        if not vm_ip:
            sys.exit(1)

    xinput = ctypes.WinDLL("xinput1_4.dll")
    xinput_get_state = xinput.XInputGetState
    xinput_get_state.argtypes = [ctypes.c_uint32, ctypes.POINTER(XINPUT_STATE)]
    xinput_get_state.restype = ctypes.c_uint32

    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    target = (vm_ip, port)
    empty_packet = b"\x00" * 12

    state = XINPUT_STATE()
    last_packet = None
    was_connected = False
    tick = 0

    print(f"Transmitting to {vm_ip}:{port}. Waiting for Xbox controller...")

    try:
        while True:
            connected = False
            active_slot = 0

            for i in range(4):
                if xinput_get_state(i, ctypes.byref(state)) == 0:
                    connected = True
                    active_slot = i
                    break

            if connected:
                if not was_connected:
                    print(f"Controller connected (slot {active_slot}).")
                    was_connected = True
                    last_packet = None

                if state.dwPacketNumber != last_packet or tick >= 25:
                    sock.sendto(pack_gamepad(state.Gamepad), target)
                    last_packet = state.dwPacketNumber
                    tick = 0

                tick += 1
                time.sleep(0.008)  # ~125 Hz when active
            else:
                if was_connected:
                    print("Controller disconnected.")
                    sock.sendto(empty_packet, target)
                    was_connected = False
                time.sleep(0.25)  # 0% CPU load when controller is off
    except KeyboardInterrupt:
        if was_connected:
            sock.sendto(empty_packet, target)
    finally:
        sock.close()


if __name__ == "__main__":
    main()