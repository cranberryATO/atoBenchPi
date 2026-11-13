#!/usr/bin/env bash
#
# Install an AppArmor profile that allows BitBake to create unprivileged
# user namespaces.
#
# Why: BitBake runs tasks in user namespaces (e.g. to disable network access
# for tasks that must not fetch). Ubuntu 24.04+ restricts unprivileged user
# namespaces through AppArmor (kernel.apparmor_restrict_unprivileged_userns=1),
# which makes the OE sanity check fail with:
#   "User namespaces are not usable by BitBake, possibly due to AppArmor."
#
# The profile only applies to bitbake executables (any */bitbake/bin/*), so
# the restriction stays in place for the rest of the system.
#
# Only needed on hosts with AppArmor and the userns restriction enabled.
# Safe to run several times.

set -euo pipefail

PROFILE_NAME="bitbake"
PROFILE_PATH="/etc/apparmor.d/${PROFILE_NAME}"
SYSCTL_KEY="kernel.apparmor_restrict_unprivileged_userns"

info() { echo "[setup-apparmor] $*"; }
die()  { echo "[setup-apparmor] ERROR: $*" >&2; exit 1; }

# 1. Is AppArmor present and restricting user namespaces?
if [ ! -d /sys/kernel/security/apparmor ]; then
    info "AppArmor is not enabled on this host: nothing to do."
    exit 0
fi

restrict=$(sysctl -n "${SYSCTL_KEY}" 2>/dev/null || echo "0")
if [ "${restrict}" != "1" ]; then
    info "${SYSCTL_KEY} is not set: user namespaces are not restricted, nothing to do."
    exit 0
fi

command -v apparmor_parser >/dev/null 2>&1 \
    || die "apparmor_parser not found (install the 'apparmor' package)."

# The 'userns' rule requires AppArmor ABI 4.0.
[ -e /etc/apparmor.d/abi/4.0 ] \
    || die "AppArmor ABI 4.0 not available on this host; this script targets Ubuntu 24.04 and later."

# 2. Write the profile (only if missing or different).
profile_content='abi <abi/4.0>,
include <tunables/global>

# Allow BitBake to create user namespaces (installed by scripts/setup-apparmor.sh)
profile bitbake /**/bitbake/bin/* flags=(unconfined) {
  userns,
}'

if [ -f "${PROFILE_PATH}" ] && [ "$(cat "${PROFILE_PATH}")" = "${profile_content}" ]; then
    info "Profile ${PROFILE_PATH} already up to date."
else
    info "Writing ${PROFILE_PATH} (requires sudo)."
    printf '%s\n' "${profile_content}" | sudo tee "${PROFILE_PATH}" >/dev/null
fi

# 3. Load (or reload) the profile into the kernel.
info "Loading profile into the kernel (requires sudo)."
sudo apparmor_parser -r "${PROFILE_PATH}"

info "Done. BitBake can now use user namespaces."
