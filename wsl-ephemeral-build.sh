#!/usr/bin/env bash
# Build the ROM on Linux filesystem (RAM/tmp) while keeping the repo on /mnt/... (Windows drive).
# The bundled gcc 2.7.2 cannot preprocess headers on DrvFS ("Value too large for defined data type").
set -euo pipefail

repo=$(cd "$(dirname "$0")" && pwd -P)

if ! grep -qi microsoft /proc/version 2>/dev/null; then
	echo "This script is only needed on WSL." >&2
	exit 1
fi

if [[ "$repo" != /mnt/* ]]; then
	echo "Repo is already on Linux filesystem ($repo); run: make" >&2
	exit 0
fi

if [[ ! -f "$repo/baserom.us.z64" ]]; then
	echo "Missing baserom.us.z64 in $repo" >&2
	exit 1
fi

dst=${WSL_EPHEMERAL_BUILD_DIR:-${TMPDIR:-/tmp}/marioparty2-ephemeral-build-$$}
cleanup() {
	if [[ "${KEEP_EPHEMERAL_BUILD:-}" != "1" ]] && [[ -n "${dst:-}" ]] && [[ -d "$dst" ]]; then
		rm -rf "$dst"
	fi
}
trap cleanup EXIT

echo "Syncing repo to $dst (Linux FS)..."
mkdir -p "$dst"
rsync -a --delete \
	--exclude build \
	--exclude venv \
	--exclude .git \
	"$repo/" "$dst/"

# GCC 2.7.2's cpp chokes on \r in backslash-continued macros.
find "$dst" \( -name '*.c' -o -name '*.h' -o -name '*.s' \) -exec sed -i 's/\r$//' {} +

cd "$dst"
echo "Creating venv and installing Python deps..."
python3 -m venv venv
# shellcheck disable=SC1091
source venv/bin/activate
pip install -q -r requirements.txt

if [[ ! -f marioparty2.ld ]] || [[ ! -d asm ]] || [[ -z "$(ls -A asm 2>/dev/null || true)" ]]; then
	echo "Running make setup (first-time split)..."
	make setup
fi

echo "Building ROM (make $*)..."
make "$@"

mkdir -p "$repo/build"
rsync -r "$dst/build/" "$repo/build/"
echo "Done. Outputs synced to $repo/build/ (e.g. build/marioparty2.z64)"
