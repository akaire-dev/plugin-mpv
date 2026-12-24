#!/usr/bin/env bash
# Installs or updates akaire for mpv on Linux and macOS:
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/akaire-dev/plugin-mpv/HEAD/installers/unix.sh)"
#
# The new version is downloaded and unpacked beside the old one and only then takes its place, so
# a failure at any step leaves what was installed. Settings (script-opts/akaire.conf) are written
# only when there are none. Works in macOS's bash 3.2.
set -euo pipefail

release_url=https://github.com/akaire-dev/plugin-mpv/releases/latest/download
staging=
target=

fail() {
	echo "Помилка: $1" >&2
	exit 1
}

# Runs however the script ends: puts the old version back if the new one did not take its place.
cleanup() {
	[ -n "${staging}" ] || return 0
	if [ -e "${staging}/old" ] && [ ! -e "${target}" ]; then
		if ! mv "${staging}/old" "${target}"; then
			echo "Не вдалося повернути попередню версію, вона тут: ${staging}/old" >&2
			return 0
		fi
	fi
	rm -rf "${staging}"
}

# mpv's config folder. A folder of the Flatpak or Snap package means that package is in use.
find_config_dir() {
	if [ -n "${MPV_CONFIG_DIR:-}" ]; then
		echo "${MPV_CONFIG_DIR}"
	elif [ -n "${MPV_HOME:-}" ]; then
		echo "${MPV_HOME}"
	elif [ -d "${HOME}/.var/app/io.mpv.Mpv" ]; then
		echo "${HOME}/.var/app/io.mpv.Mpv/config/mpv"
	elif [ -d "${HOME}/snap/mpv" ]; then
		echo "${HOME}/snap/mpv/current/.config/mpv"
	elif [ -d "${HOME}/snap/mpv-wayland" ]; then
		echo "${HOME}/snap/mpv-wayland/common/.config/mpv"
	else
		echo "${XDG_CONFIG_HOME:-${HOME}/.config}/mpv"
	fi
}

download() {
	curl -fsSL -o "$2" "$1" || fail "не вдалося завантажити $1"
}

main() {
	local name config_dir conf
	for name in curl unzip; do
		command -v "${name}" >/dev/null || fail "потрібна програма ${name}: встановіть її та спробуйте ще раз"
	done

	config_dir=$(find_config_dir)
	echo "Тека налаштувань mpv: ${config_dir}"
	mkdir -p "${config_dir}/scripts" "${config_dir}/script-opts" || fail "не вдалося створити теки в ${config_dir}"
	target="${config_dir}/scripts/akaire"
	conf="${config_dir}/script-opts/akaire.conf"
	# A link leads to somebody's working copy: not ours to replace.
	[ ! -L "${target}" ] || fail "${target} — символьне посилання; приберіть його, щоб встановити akaire"

	# In the config folder, so that taking the old version's place is a rename.
	staging=$(mktemp -d "${config_dir}/.akaire-install.XXXXXX") || fail "не вдалося писати в ${config_dir}"
	trap cleanup EXIT
	trap 'exit 130' INT
	trap 'exit 143' TERM

	echo "Завантаження…"
	download "${release_url}/akaire.zip" "${staging}/akaire.zip"
	unzip -q "${staging}/akaire.zip" -d "${staging}/new" || fail "не вдалося розпакувати архів"
	[ -f "${staging}/new/scripts/akaire/main.lua" ] || fail "в архіві немає скрипту akaire"

	if [ -e "${target}" ]; then
		mv "${target}" "${staging}/old" || fail "не вдалося замінити ${target}"
	fi
	mv "${staging}/new/scripts/akaire" "${target}" || fail "не вдалося записати ${target}"

	# The script works without this file, so failing to get it is not a failed install.
	if [ ! -e "${conf}" ] && [ ! -L "${conf}" ]; then
		if curl -fsSL -o "${staging}/akaire.conf" "${release_url}/akaire.conf"; then
			mv "${staging}/akaire.conf" "${conf}"
		else
			echo "Файл налаштувань завантажити не вдалося; akaire працюватиме зі звичайними."
		fi
	fi

	echo "akaire встановлено. Перезапустіть mpv; Alt+a — меню субтитрів."
}

main
