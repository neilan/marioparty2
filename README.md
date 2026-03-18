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

- **Linux** (recommended), or **WSL2** on Windows — the toolchain expects a Unix-like environment (`make`, `bash`, MIPS GNU binutils, bundled GCC 2.7.2 for MIPS).
- **macOS** may work with MIPS cross-binutils installed via Homebrew or similar (not officially covered by `install.sh`).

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

From the directory that contains this `README.md` and `Makefile`:

```bash
chmod +x install.sh
./install.sh
```

That script (Debian-based only) installs `python3-venv`, `gcc-mips-linux-gnu`, creates `venv/`, and installs Python packages from `requirements.txt`.

**Manual equivalent:**

```bash
sudo apt update
sudo apt install -y python3-venv python3-pip gcc-mips-linux-gnu build-essential

python3 -m venv venv
source venv/bin/activate   # On Windows WSL: same command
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

Native Windows builds are **not** supported: the Makefile and bundled MIPS GCC expect a Linux-style environment. Use **WSL2 (Ubuntu)** and follow the Linux steps inside WSL, with the project (and baserom) on the Linux filesystem or accessible from `/mnt/...` (WSL on `/mnt` can be slower).

---

## Project layout (short)

| Path              | Role                                      |
|-------------------|-------------------------------------------|
| `src/`            | Decompiled C                              |
| `asm/`            | Disassembled asm (from splat)             |
| `include/`        | Headers                                   |
| `marioparty2.yaml`| Splat segment configuration               |
| `tools/`          | `n64cksum.py`, bundled GCC 2.7.2, helpers |
| `venv/`           | Python virtualenv (created locally)       |

---

## Troubleshooting

- **`Baserom 'baserom.us.z64' not found`** — Put the US ROM in the same directory as the `Makefile`, named exactly `baserom.us.z64`.
- **SHA-1 mismatch** — Wrong region or bad dump; use the US version that matches the SHA-1 above.
- **`mips-linux-gnu-as` not found** — Install `gcc-mips-linux-gnu` (package name may differ on non-Debian distros).
- **Splat / import errors** — Activate the venv: `source venv/bin/activate` and `pip install -r requirements.txt`.

---

## Links

- Upstream reference: [decomp.yaml](decomp.yaml) lists the GitHub remote for this project.

Community decompilation projects are for education and preservation; respect Nintendo’s IP and only use ROMs you are entitled to use.
