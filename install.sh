#!/usr/bin/env bash
# SnakeInSpace Probespiel — Linux. Prüft die Umgebung, legt mit Zustimmung nach, startet.
# Zwei Betriebsarten:
#   lokal:  liegt SnakeInSpace.x86_64 neben diesem Skript, wird es direkt gestartet.
#   remote: sonst wird das Paket von BASE_URL geladen, per SHA-256 geprüft und nach ~/SnakeInSpace entpackt.
set -u
BASE_URL="${SNAKE_BASE_URL:-https://github.com/RiswanHassen/SnakeInSpace-playtest/releases/download/v0.2.0-playtest}"
VERSION="0.2.0-playtest"
PKG="SnakeInSpace_${VERSION}_linux_x86_64"
INSTALL_DIR="${HOME}/SnakeInSpace"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || pwd)"

say() { printf '%s\n' "$*"; }
ask() { local a=""; if [ -r /dev/tty ]; then read -r -p "$1 [j/N] " a </dev/tty || a=""; else say "$1 — keine Eingabe möglich, nehme Nein."; fi; case "$a" in j|J|y|Y) return 0 ;; *) return 1 ;; esac; }
die() { say "Abbruch: $*"; exit 1; }

# 1. Architektur
[ "$(uname -m)" = "x86_64" ] || die "Dieses Paket ist für x86_64-Linux, gefunden: $(uname -m)."

# 2. Paket beschaffen
if [ -x "${HERE}/SnakeInSpace.x86_64" ] || [ -f "${HERE}/SnakeInSpace.x86_64" ]; then
	BIN="${HERE}/SnakeInSpace.x86_64"
else
	command -v curl >/dev/null || die "curl fehlt (sudo apt install curl)."
	command -v sha256sum >/dev/null || die "sha256sum fehlt."
	mkdir -p "${INSTALL_DIR}" && cd "${INSTALL_DIR}" || die "Kann ${INSTALL_DIR} nicht anlegen."
	say "Lade ${PKG}.tar.gz von ${BASE_URL} ..."
	curl -fsSL -o "${PKG}.tar.gz" "${BASE_URL}/${PKG}.tar.gz" || die "Download fehlgeschlagen."
	curl -fsSL -o SHA256SUMS.txt "${BASE_URL}/SHA256SUMS.txt" || die "Prüfsummen-Download fehlgeschlagen."
	grep " ${PKG}.tar.gz\$" SHA256SUMS.txt | sha256sum -c --quiet - || die "Prüfsumme stimmt nicht — Paket beschädigt oder manipuliert."
	tar -xzf "${PKG}.tar.gz" || die "Entpacken fehlgeschlagen."
	BIN="${INSTALL_DIR}/${PKG}/SnakeInSpace.x86_64"
	say "Entpackt nach ${INSTALL_DIR}/${PKG}"
fi
chmod +x "${BIN}"

# 3. Vulkan-Treiber (Godot 4 braucht Vulkan)
have_vulkan() {
	local d f
	for d in /usr/share/vulkan/icd.d /etc/vulkan/icd.d /usr/local/share/vulkan/icd.d "${HOME}/.local/share/vulkan/icd.d"; do
		for f in "$d"/*.json; do [ -e "$f" ] && return 0; done
	done
	return 1
}
if ! have_vulkan; then
	say "Kein Vulkan-Treiber gefunden (Godot 4 braucht Vulkan)."
	if command -v apt-get >/dev/null; then
		ask "Mesa-Vulkan-Treiber jetzt per apt installieren (sudo)?" || die "Ohne Vulkan startet das Spiel nicht."
		sudo apt-get update && sudo apt-get install -y mesa-vulkan-drivers vulkan-tools || die "apt-Installation fehlgeschlagen."
	elif command -v dnf >/dev/null; then
		ask "Mesa-Vulkan-Treiber jetzt per dnf installieren (sudo)?" || die "Ohne Vulkan startet das Spiel nicht."
		sudo dnf install -y mesa-vulkan-drivers vulkan-tools || die "dnf-Installation fehlgeschlagen."
	elif command -v pacman >/dev/null; then
		say "Arch: bitte vulkan-icd-loader plus vulkan-radeon / vulkan-intel / nvidia-utils installieren."; exit 1
	else
		say "Bitte den Vulkan-Treiber deiner Distribution installieren."; exit 1
	fi
fi

# 4. Fehlende Systembibliotheken
if command -v ldd >/dev/null; then
	MISSING="$(ldd "${BIN}" 2>/dev/null | awk '/not found/ {print $1}' | tr '\n' ' ')"
	if [ -n "${MISSING}" ]; then
		say "Fehlende Bibliotheken: ${MISSING}"
		if command -v apt-get >/dev/null; then
			ask "Übliche Laufzeitbibliotheken per apt nachinstallieren (sudo)?" || die "Bitte die Bibliotheken von Hand installieren."
			sudo apt-get install -y libxcursor1 libxinerama1 libxrandr2 libxi6 libgl1 libasound2t64 libpulse0 libdbus-1-3 libfontconfig1 libudev1 2>/dev/null \
				|| sudo apt-get install -y libxcursor1 libxinerama1 libxrandr2 libxi6 libgl1 libasound2 libpulse0 libdbus-1-3 libfontconfig1 libudev1 \
				|| die "apt-Installation fehlgeschlagen."
		else
			die "Bitte diese Bibliotheken über die Paketverwaltung installieren."
		fi
	fi
fi

# 5. Start (SNAKE_NO_START=1 nur prüfen und installieren, nicht starten)
if [ "${SNAKE_NO_START:-0}" = "1" ]; then say "Bereit: ${BIN}"; exit 0; fi
say "Starte SnakeInSpace ${VERSION} ... (Beenden: ESC auf dem Startbildschirm)"
exec "${BIN}"
