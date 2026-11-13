#!/usr/bin/env bash
#
# Install the build host dependencies:
#   1. Host packages required by the Yocto Project (apt, Debian/Ubuntu only).
#   2. A Python venv with bitbake-setup and the Python modules BitBake needs.
#
# Package list source: yocto-docs, documentation/tools/host_packages_scripts/
# ubuntu_essential.sh (release 6.0 'wrynose'), plus a few extras listed below.
#
# Safe to run several times.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENV_DIR="${REPO_ROOT}/bitbake-setup-venv"

info() { echo "[setup-host-deps] $*"; }
die()  { echo "[setup-host-deps] ERROR: $*" >&2; exit 1; }

# Essential packages, as documented by the Yocto Project for Ubuntu/Debian.
YOCTO_ESSENTIAL_PKGS=(
    build-essential chrpath cpio debianutils diffstat file gawk gcc git
    iputils-ping libacl1 libcrypt-dev locales python3 python3-git
    python3-jinja2 python3-pexpect python3-pip python3-subunit socat
    texinfo unzip wget xz-utils zstd
)

# Extra packages used by this project.
EXTRA_PKGS=(
    python3-venv        # to create the bitbake-setup venv
    python3-websockets  # wss:// hash equivalence server (sstate-mirror-cdn fragment)
    bmap-tools          # bmaptool, to flash .wic images to the SD card
)

# Python modules installed in the venv. When the venv is active, BitBake runs
# with the venv's python, which does not see the system packages above.
VENV_PKGS=(
    bitbake-setup
    websockets          # wss:// hash equivalence server (sstate-mirror-cdn fragment)
)

# 1. Host packages
if command -v apt-get >/dev/null 2>&1; then
    info "Installing host packages with apt (requires sudo)."
    sudo apt-get update
    sudo apt-get install -y "${YOCTO_ESSENTIAL_PKGS[@]}" "${EXTRA_PKGS[@]}"
else
    info "apt-get not found: skipping host packages."
    info "Install the equivalent of these packages with your distribution's package manager:"
    info "  ${YOCTO_ESSENTIAL_PKGS[*]} ${EXTRA_PKGS[*]}"
fi

# 2. Python venv
if [ ! -x "${VENV_DIR}/bin/python3" ]; then
    info "Creating venv in ${VENV_DIR}."
    python3 -m venv "${VENV_DIR}" || die "venv creation failed (is python3-venv installed?)."
else
    info "Reusing existing venv in ${VENV_DIR}."
fi

info "Installing/upgrading Python packages in the venv: ${VENV_PKGS[*]}"
"${VENV_DIR}/bin/python3" -m pip install --upgrade "${VENV_PKGS[@]}"

info "Done. Activate the venv with:"
info "  source ${VENV_DIR}/bin/activate"
