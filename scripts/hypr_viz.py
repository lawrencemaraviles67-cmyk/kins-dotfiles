#!/usr/bin/env python3
import ctypes
import os
import socket
import subprocess
import tempfile

# 1. Load libcava and declare exact C prototypes from cavacore.h
libcava = ctypes.CDLL("libcava.so")

libcava.cava_init.argtypes = [
    ctypes.c_int,     # number_of_bars
    ctypes.c_uint,    # rate
    ctypes.c_int,     # channels
    ctypes.c_int,     # autosens
    ctypes.c_double,  # noise_reduction
    ctypes.c_int,     # low_cut_off
    ctypes.c_int,     # high_cut_off
    ctypes.c_int,     # scaling_mode
]
libcava.cava_init.restype = ctypes.c_void_p

libcava.cava_execute.argtypes = [
    ctypes.POINTER(ctypes.c_double),
    ctypes.c_int,
    ctypes.POINTER(ctypes.c_double),
    ctypes.c_void_p,
]
libcava.cava_execute.restype = None

libcava.cava_destroy.argtypes = [ctypes.c_void_p]
libcava.cava_destroy.restype = None

# 2. Paths: RAM-backed file symlinked to ~/.config/hypr/viz_state.lua for require()
HOME = os.path.expanduser("~")
LUA_LINK = os.path.join(HOME, ".config/hypr/viz_state.lua")
LUA_RAM = "/tmp/viz_state.lua"

HIS = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE")
XDG_RUNTIME = os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
SOCK_PATH = f"{XDG_RUNTIME}/hypr/{HIS}/.socket.sock"


def ensure_ram_symlink() -> None:
    if not os.path.exists(LUA_RAM):
        with open(LUA_RAM, "w") as f:
            f.write('return { active_border = "rgba(0050ffee)", shadow_color = "rgba(0050ffee)" }\n')
    if os.path.islink(LUA_LINK) or os.path.exists(LUA_LINK):
        if os.path.realpath(LUA_LINK) != LUA_RAM:
            os.remove(LUA_LINK)
            os.symlink(LUA_RAM, LUA_LINK)
    else:
        os.symlink(LUA_RAM, LUA_LINK)


def overwrite_lua_module(hex_color: str) -> None:
    """Atomically overwrite viz_state.lua so Hyprland can require('viz_state') safely."""
    content = (
        "return {\n"
        f'  active_border = "{hex_color}",\n'
        f'  shadow_color = "{hex_color}",\n'
        "}\n"
    )
    with tempfile.NamedTemporaryFile("w", dir="/tmp", delete=False) as tmp:
        tmp.write(content)
        tmp_path = tmp.name
    os.replace(tmp_path, LUA_RAM)


def send_hypr_ipc(hex_color: str) -> None:
    """Push live border and shadow color updates to Hyprland's UNIX socket."""
    if not HIS:
        return
    cmd = f"[[BATCH]]keyword general:col.active_border {hex_color};keyword decoration:shadow:color {hex_color}"
    try:
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as sock:
            sock.connect(SOCK_PATH)
            sock.sendall(cmd.encode("utf-8"))
    except OSError:
        pass


def level_to_rgba(level: float) -> str:
    """Blue (0, 80, 255) when low -> Red (255, 20, 30) when high."""
    level = max(0.0, min(1.0, level))
    r = int(level * 255)
    g = int(80 - (level * 60))
    b = int(255 - (level * 225))
    return f"rgba({r:02x}{g:02x}{b:02x}ee)"


def main() -> None:
    ensure_ram_symlink()

    # Initialize cava_plan: 1 bar per channel (2 total outputs for stereo), 44100 Hz, 2 channels
    plan = libcava.cava_init(1, 44100, 2, 1, 0.77, 50, 10000, 0)
    if not plan:
        raise RuntimeError("cava_init returned NULL")

    # Capture desktop audio output monitor via PipeWire
    audio_proc = subprocess.Popen(
        [
            "pw-cat",
            "--record",
            "-P", '{ "stream.capture.sink": true }',
            "--format=f32",
            "--rate=44100",
            "--channels=2",
            "-",
        ],
        stdout=subprocess.PIPE,
    )

    samples_per_frame = (44100 // 60) * 2
    cava_in = (ctypes.c_double * samples_per_frame)()
    cava_out = (ctypes.c_double * 2)()

    last_color = ""
    try:
        assert audio_proc.stdout is not None
        while True:
            raw = audio_proc.stdout.read(samples_per_frame * 4)
            if not raw:
                break

            floats = memoryview(raw).cast("f")
            count = min(len(floats), samples_per_frame)
            for i in range(count):
                cava_in[i] = float(floats[i])

            libcava.cava_execute(cava_in, count, cava_out, plan)

            # Average left and right stereo outputs cleanly
            level = sum(cava_out) / 2.0
            color = level_to_rgba(level)

            if color != last_color:
                last_color = color
                overwrite_lua_module(color)
                send_hypr_ipc(color)
    except KeyboardInterrupt:
        pass
    finally:
        audio_proc.terminate()
        libcava.cava_destroy(plan)


if __name__ == "__main__":
    main()
