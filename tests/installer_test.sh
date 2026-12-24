#!/usr/bin/env bash
# Runs installers/unix.sh in throwaway config folders, with a `curl` that serves dist/ instead of
# the network: bash tests/installer_test.sh
set -euo pipefail
cd "$(dirname "$0")/.."
./build.sh >/dev/null

root=$(mktemp -d)
trap 'rm -rf "${root}"' EXIT
mkdir "${root}/bin"
# `curl -fsSL -o FILE URL`; $BROKEN names a file it fails on, as curl does on a 404.
cat > "${root}/bin/curl" <<'SH'
#!/usr/bin/env bash
file=${4##*/}
[ "${file}" != "${BROKEN:-}" ] || exit 22
cp "${DIST}/${file}" "$3"
SH
chmod +x "${root}/bin/curl"

export DIST="${PWD}/dist"
failed=0
check() {
	if ! eval "$2"; then
		echo "FAIL: $1"
		failed=1
	fi
}
# Config in a path with a space, as on many Macs.
install_into() {
	config="${root}/$1/mpv config"
	env -u MPV_HOME PATH="${root}/bin:${PATH}" MPV_CONFIG_DIR="${config}" BROKEN="${2:-}" \
		/bin/bash -c "$(cat installers/unix.sh)" >"${root}/log" 2>&1
}
clean='[ -z "$(find "${config}" -name ".akaire-install*")" ]'

install_into fresh
check "a fresh install has the script" 'diff -r -x LICENSE akaire "${config}/scripts/akaire"'
check "a fresh install has the settings" 'cmp -s script-opts/akaire.conf "${config}/script-opts/akaire.conf"'
check "a fresh install leaves nothing behind" "${clean}"

echo "api_key=mine" > "${config}/script-opts/akaire.conf"
touch "${config}/scripts/akaire/gone.lua" "${config}/scripts/other.lua"
install_into fresh
check "an update drops files of the old version" '[ ! -e "${config}/scripts/akaire/gone.lua" ]'
check "an update keeps the settings" 'grep -qx "api_key=mine" "${config}/script-opts/akaire.conf"'
check "an update keeps other scripts" '[ -e "${config}/scripts/other.lua" ]'

touch "${config}/scripts/akaire/old.lua"
check "a failed download is a failure" '! install_into fresh akaire.zip'
check "a failed download keeps the old version" '[ -e "${config}/scripts/akaire/old.lua" ] && [ -e "${config}/scripts/akaire/main.lua" ]'
check "a failed download leaves nothing behind" "${clean}"

install_into bare akaire.conf
check "installs without the settings file" '[ -e "${config}/scripts/akaire/main.lua" ] && [ ! -e "${config}/script-opts/akaire.conf" ]'

mkdir -p "${root}/linked/mpv config/scripts"
ln -s "${PWD}/akaire" "${root}/linked/mpv config/scripts/akaire"
check "a linked working copy is refused" '! install_into linked'
check "a linked working copy stays" '[ -L "${config}/scripts/akaire" ] && [ -e akaire/main.lua ]'

[ "${failed}" -eq 0 ] && echo "all passed"
exit "${failed}"
