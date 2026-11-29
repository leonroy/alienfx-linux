#!/usr/bin/env bash
set -euo pipefail

project_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
systemd_dir="$project_dir/systemd"
source_binary="$project_dir/build/alienfx_cli"
installed_binary=/usr/local/sbin/alienfx_cli
sudoers_file=/etc/sudoers.d/alienfx
unit=alienfx-defaults.service
resume_hook=alienfx-resume

if (( EUID != 0 )); then
    printf 'Run this installer with sudo:\n  sudo %q\n' "$0" >&2
    exit 1
fi

target_user=${1:-${SUDO_USER:-}}
if [[ -z "$target_user" || "$target_user" == root ]]; then
    printf 'Could not determine the non-root user. Run: sudo %q USERNAME\n' "$0" >&2
    exit 1
fi

if ! id "$target_user" >/dev/null 2>&1; then
    printf 'User does not exist: %s\n' "$target_user" >&2
    exit 1
fi

if [[ ! -x "$source_binary" ]]; then
    printf 'CLI binary is missing or not executable: %s\n' "$source_binary" >&2
    printf 'Build alienfx_cli first, then rerun this installer.\n' >&2
    exit 1
fi

if ! cli_help=$("$source_binary" --help) || [[ "$cli_help" != *--no-init-brightness* ]]; then
    printf 'Rebuild alienfx_cli from this checkout before running the installer.\n' >&2
    exit 1
fi

if ! command -v visudo >/dev/null 2>&1; then
    printf 'visudo is required but was not found.\n' >&2
    exit 1
fi

if ! command -v systemctl >/dev/null 2>&1; then
    printf 'systemctl is required but was not found.\n' >&2
    exit 1
fi

for setup_file in "$unit" "$resume_hook"; do
    if [[ ! -f "$systemd_dir/$setup_file" ]]; then
        printf 'Missing installer file: %s\n' "$systemd_dir/$setup_file" >&2
        exit 1
    fi
done

sudoers_tmp=$(mktemp)
trap 'rm -f -- "$sudoers_tmp"' EXIT
printf '%s ALL=(root) NOPASSWD: %s\n' "$target_user" "$installed_binary" >"$sudoers_tmp"
chmod 0440 "$sudoers_tmp"
visudo -cf "$sudoers_tmp"

install -D -o root -g root -m 0755 "$source_binary" "$installed_binary"
install -o root -g root -m 0440 "$sudoers_tmp" "$sudoers_file"
visudo -cf "$sudoers_file"

install -o root -g root -m 0644 "$systemd_dir/$unit" "/etc/systemd/system/$unit"
install -D -o root -g root -m 0755 "$systemd_dir/$resume_hook" \
    "/usr/lib/systemd/system-sleep/$resume_hook"
install -D -o root -g root -m 0644 "$project_dir/alienfx_aliases.sh" \
    /usr/local/libexec/alienfx/alienfx_aliases.sh
systemctl daemon-reload
systemctl enable "$unit"

printf 'Installed %s\n' "$installed_binary"
printf 'Installed passwordless sudo rule for %s at %s\n' "$target_user" "$sudoers_file"
printf 'Enabled AlienFX lighting defaults at boot and installed the resume hook.\n'
printf '\nWarning: the rule permits every alienfx_cli subcommand, including probe.\n'
printf 'Do not use probe with this build; it can disable the internal keyboard.\n'
printf '\nLoad the aliases with:\n  source %s/alienfx_aliases.sh\n' "$project_dir"
