# Mario Party 2 — N64 decompilation

Work-in-progress **decompilation** of *Mario Party 2* (N64, North America). The build produces a `.z64` ROM you can play in any N64 emulator.

> **Legal:** You must supply your **own** legally dumped US copy of the game as `baserom.us.z64`. This project does not include a ROM.

---

## Requirements

- **Linux** or **WSL2 (Ubuntu)** on Windows 10/11. Use the **WSL terminal** (Ubuntu), not PowerShell or CMD.
- **Base ROM:** Put a US dump in the repo root as **`baserom.us.z64`**.  
  SHA-1: `166eda1c05670d337e2c3f15a5db528ae1e5d6e3`  
  Check with: `sha1sum baserom.us.z64`

---

## Install (Linux / WSL)

From the repo root (where `README.md` and `Makefile` are):

```bash
bash ./install.sh
```

This installs system packages (Python venv, MIPS toolchain, etc.) and creates the Python environment. On WSL with the repo on a Windows drive (e.g. `D:\git\marioparty2` → `/mnt/d/git/marioparty2`), the script puts the venv on the Linux filesystem and links it in the repo—use **`source venv/bin/activate`** as usual.

---

## Build and run

  **First-time setup** (needs `baserom.us.z64` in place):

  ```bash
  source venv/bin/activate
  make setup
  ```

  ### WSL

  **Build the ROM:**
  - **Repo on Linux filesystem** (e.g. `~/marioparty2`): use `make` or `make COMPARE=0` as in the Linux section below.
  - **Repo on a Windows drive** (e.g.`/mnt/c/git/marioparty2`): plain `make` can fail. Use the ephemeral build script (builds on Linux disk, then copies `build/` back):

      ```bash
      source venv/bin/activate
      bash ./wsl-ephemeral-build.sh
      # or: bash ./wsl-ephemeral-build.sh COMPARE=0
      ```

  ### Linux

  **Build the ROM:**
    ```bash
    make
    ```

  If the build doesn't match the base ROM yet (common during decomp work):
    ```bash
    make COMPARE=0
    ```

## Play
Open **`build/marioparty2.z64`** in your N64 emulator (Ares, simple64, Project64, mupen64plus, etc.), or run `make test` if mupen64plus is installed.

---

## Quick reference

| Command | Description |
|--------|-------------|
| `make` | Build `build/marioparty2.z64` |
| `make setup` | First-time: clean + generate linker/asm from baserom |
| `make clean` | Remove `build/` |
| `make COMPARE=0` | Build without comparing to baserom (when not matching) |

---

## Troubleshooting

- **Baserom not found** — Place the US ROM in the repo root as `baserom.us.z64`.
- **`mips-linux-gnu-as` not found** — Run `install.sh`; on Ubuntu/WSL it enables the repos and installs the MIPS toolchain.
- **`python3-venv` / no package** — Run `install.sh`; it enables the Ubuntu **universe** repo if needed.
- **Venv errors on `/mnt/...`** — `install.sh` creates the venv under `~/.venvs/` and links it; keep using `source venv/bin/activate`.
- **`Value too large for defined data type` when running `make`** — Repo is on a Windows drive under WSL. Use **`bash ./wsl-ephemeral-build.sh`** instead of `make`.
- **`$'\r': command not found` in install.sh** — File has Windows line endings. In WSL: `sed -i 's/\r$//' install.sh` then run again.

---

Native Windows builds are not supported; use **WSL2 with Ubuntu** and follow the steps above.
