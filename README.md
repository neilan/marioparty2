# Mario Party 2 — N64 decompilation

This repository contains a work-in-progress **decompilation** of *Mario Party 2* (Nintendo 64, North America). The build system recompiles C and assembly sources and links them into a `.z64` ROM that can be played in emulators.

> **Legal:** You must supply your **own** legally dumped copy of the game as `baserom.us.z64`. This project does not include game assets or a ROM. Do not distribute ROMs.

---

## What you get after building

| Output            | Path                     |
|-------------------|--------------------------|
| Playable ROM      | `build/marioparty2.z64`  |
| ELF (debugging)   | `build/marioparty2.elf`  |
| Link map          | `build/marioparty2.map`  |

When the decomp **fully matches** the base ROM, `make` verifies byte-for-byte identity with the baserom. Until then, use `COMPARE=0` to produce a ROM without that check (see below).

---

## Requirements

### OS

- **Linux** (recommended), or **WSL2** with **Ubuntu** on Windows 11/10 — the toolchain expects a Unix-like environment (`make`, `bash`, MIPS GNU binutils, bundled GCC 2.7.2 for MIPS).
- **macOS** may work with MIPS cross-binutils installed via Homebrew or similar (not officially covered by `install.sh`).

On WSL, run all commands **inside** the Ubuntu (or other Debian-based) distribution, not in PowerShell or CMD.

### Software

| Dependency        | Purpose                                      |
|-------------------|----------------------------------------------|
| `python3` + `venv`| Splat, checksum script, Python deps          |
| `gcc-mips-linux-gnu` (or equivalent) | `as`, `ld`, `objcopy`, `strip` for MIPS |
| `make`            | Build orchestration                          |
| Host `gcc`        | Syntax-check pass on C sources               |

### Base ROM (US)

Place a **US** dump of Mario Party 2 in the project root as:

**`baserom.us.z64`**

Expected **SHA-1** (must match for a matching build):

```text
166eda1c05670d337e2c3f15a5db528ae1e5d6e3
```

Verify (Linux/WSL):

```bash
sha1sum baserom.us.z64
```

---

## Quick setup (Debian / Ubuntu / WSL)

From the directory that contains this `README.md` and `Makefile` (in WSL, use a path like `/mnt/c/git/marioparty2` or—preferably—a clone under your Linux home, e.g. `~/marioparty2`):

```bash
bash ./install.sh
```

`install.sh` (Debian-based distros only):

- Stops on the first error (`set -euo pipefail`).
- Runs `apt-get update` and, on **Ubuntu**, enables the **`universe`** repository (needed for `python3-venv`, `python3-pip`, and `gcc-mips-linux-gnu` on minimal images such as default WSL Ubuntu).
- Installs Python venv support (falls back to `python3.x-venv` if the `python3-venv` metapackage is unavailable).
- Installs **`rsync`** (used by **`wsl-ephemeral-build.sh`** when building from `/mnt/...` on WSL).
- Creates **`venv/`** and installs packages from `requirements.txt`.

### WSL and the project on a Windows drive (`/mnt/c/...`, `/mnt/d/...`, …)

Python virtualenvs **cannot** be created reliably inside a repo that lives on DrvFS (paths under `/mnt/<letter>/`). In that case the script:

1. Creates the real environment under **`~/.venvs/marioparty2-<id>/`** (on the Linux filesystem).
2. Places a **`venv` symlink** in the repo pointing there.

Use **`source venv/bin/activate`** as usual; `pip` and `make` still see `./venv`. Each repo path gets its own `~/.venvs/...` directory.

**Optional:** Clone or copy the project to **`~/marioparty2`** (ext4) for a normal in-repo `venv/` folder and often faster I/O than `/mnt/...`.

**Manual equivalent** (typical Linux filesystem path only):

```bash
sudo apt update
sudo apt install -y software-properties-common
sudo add-apt-repository -y universe   # Ubuntu: required on many WSL installs
sudo apt update
sudo apt install -y python3-venv python3-pip gcc-mips-linux-gnu build-essential

python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

If the repo is on **`/mnt/...`** under WSL, create the venv on Linux disk instead, then link it:

```bash
mkdir -p ~/.venvs
python3 -m venv ~/.venvs/marioparty2
ln -sfn ~/.venvs/marioparty2 venv
source venv/bin/activate
pip install -r requirements.txt
```

---

## First-time build (generate linker script + assemble)

`splat` generates `marioparty2.ld`, `asm/`, asset layout, and related files from the baserom. **You need the baserom in place first.**

```bash
source venv/bin/activate   # if not already active
make setup
```

`make setup` runs `distclean` then `split` (splat). Use **`make split`** alone if you only need to regenerate from YAML without wiping as much.

Then build the ROM:

```bash
make
```

**WSL:** If the repo lives under **`/mnt/d/...`** (or any **`/mnt/<drive>/`** path), plain **`make`** cannot compile C there: bundled **gcc 2.7.2** fails on DrvFS (**`cpp: ... Value too large for defined data type`**). **`make setup`**, **`make split`**, and **`make clean`** still work on `/mnt/`.

**Option A — Ephemeral build (no permanent Linux copy):** syncs to **`/tmp`** (Linux FS), builds, copies **`build/`** back. **`install.sh`** installs **`rsync`**. Edit on `D:` as usual; run after saving:

```bash
bash ./wsl-ephemeral-build.sh
# Optional: bash ./wsl-ephemeral-build.sh COMPARE=0 -j$(nproc)
```

Set **`KEEP_EPHEMERAL_BUILD=1`** to leave the temp tree for debugging. Set **`WSL_EPHEMERAL_BUILD_DIR=/path`** to reuse a fixed directory instead of `/tmp/...`.

**Option B — Full copy under `~/`:** keep a second checkout only on Linux disk (see previous README revision) if you prefer normal **`make`** there.

- **Success with matching ROM:** build prints `OK` and `build/marioparty2.z64` matches `baserom.us.z64`.
- **Success but non-matching (expected during active decomp):**

  ```bash
  make COMPARE=0
  ```

- **Non-matching / experimental C changes:**

  ```bash
  make NON_MATCHING=1
  ```
  (implies `COMPARE=0`.)

---

## Playing the built ROM

1. Open **`build/marioparty2.z64`** in a Nintendo 64 emulator (e.g. **Ares**, **simple64**, **RMG**, **Project64**, **mupen64plus**).
2. The `make test` target runs `mupen64plus` on the built ROM if that emulator is installed and on your `PATH`.

---

## Useful targets

| Command           | Description                                      |
|-------------------|--------------------------------------------------|
| `make` / `make all` | Build `build/marioparty2.z64`                  |
| `make clean`      | Remove `build/`                                  |
| `make distclean`  | Remove `build/`, `asm/`, `assets/`, generated linker files |
| `make setup`      | Full clean + splat split (needs baserom)         |
| `make split`      | Run splat only                                   |
| `make test`       | Launch built ROM with mupen64plus                |

---

## Windows (native)

Native Windows builds are **not** supported: the Makefile and bundled MIPS GCC expect a Linux-style environment. Use **WSL2 with Ubuntu**, open a **WSL terminal**, and follow **Quick setup** and the build steps above.

- **Repo location:** Works from **`/mnt/c/...`** (etc.) or from **`~/...`**. The installer handles venv on Windows-mounted paths automatically.
- **Line endings:** If `install.sh` fails with `$'\r': command not found` or odd `fi` errors, the file has Windows (CRLF) line endings. From WSL: `sed -i 's/\r$//' install.sh`, or configure Git/editor to use LF for `*.sh`.

---

## Project layout (short)

| Path              | Role                                      |
|-------------------|-------------------------------------------|
| `src/`            | Decompiled C                              |
| `asm/`            | Disassembled asm (from splat)             |
| `include/`        | Headers                                   |
| `marioparty2.yaml`| Splat segment configuration               |
| `tools/`          | `n64cksum.py`, bundled GCC 2.7.2, helpers |
| `venv/`           | Python virtualenv (local dir, or **symlink** to `~/.venvs/...` on WSL when the repo is under `/mnt/`) |

---

## Troubleshooting

- **`Baserom 'baserom.us.z64' not found`** — Put the US ROM in the same directory as the `Makefile`, named exactly `baserom.us.z64`.
- **SHA-1 mismatch** — Wrong region or bad dump; use the US version that matches the SHA-1 above.
- **`mips-linux-gnu-as` not found** — Install `gcc-mips-linux-gnu` (on Ubuntu/WSL, enable **universe**—`install.sh` does this—or `sudo apt install gcc-mips-linux-gnu` after `add-apt-repository universe`).
- **`python3-venv` / no installation candidate** — Run `install.sh`, or manually enable **universe** and `sudo apt update` (see Quick setup).
- **venv / `ensurepip` / Operation not permitted on `/mnt/...`** — Use `install.sh` (venv under `~/.venvs` + symlink), or move the repo to your Linux home directory.
- **Splat / import errors** — Activate the venv: `source venv/bin/activate` and `pip install -r requirements.txt`.
- **GitHub Desktop / `open("venv"): Function not implemented`** — After WSL `install.sh`, `venv` may be a **symlink** to `~/.venvs/...`. Windows Git can’t open that target, so commits fail unless `venv` is ignored. This repo ignores both `venv/` and `venv` in `.gitignore`; pull latest, then retry. If it still fails, remove the symlink (`rm venv` in WSL), commit, then run `install.sh` again. You can also commit from **WSL** (`git add` / `git commit` in the repo).
- **`cpp: include/common.h: Value too large for defined data type`** — Repo on **`/mnt/...`** under WSL. Use **`bash ./wsl-ephemeral-build.sh`** or build from a copy under **`~/...`**. Plain **`make`** on `/mnt/` is blocked by the Makefile with a short explanation.

---

## Links

- Upstream reference: [decomp.yaml](decomp.yaml) lists the GitHub remote for this project.

Community decompilation projects are for education and preservation; respect Nintendo’s IP and only use ROMs you are entitled to use.
