#!/bin/bash

set -e

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

MAP_SOURCE="$REPO_ROOT/docs/linux-setup-map.txt"
MAN_SOURCE="$REPO_ROOT/docs/linux_setup.7"

MAP_TARGET_DIR="/usr/local/share/linux_setup"
MAP_TARGET="$MAP_TARGET_DIR/linux-setup-map.txt"

MAN_TARGET_DIR="/usr/local/share/man/man7"
MAN_TARGET="$MAN_TARGET_DIR/linux_setup.7"

CMD_TARGET="/usr/local/bin/linux-setup-map"

echo "[+] Installing linux_setup help files..."

if [[ ! -f "$MAP_SOURCE" ]]; then
	echo "ERRORE: guida testuale non trovata:"
	echo "  $MAP_SOURCE"
	exit 1
fi

if [[ ! -f "$MAN_SOURCE" ]]; then
	echo "ERRORE: pagina man non trovata:"
	echo "  $MAN_SOURCE"
	exit 1
fi

echo "[+] Installing text map..."

sudo mkdir -p "$MAP_TARGET_DIR"
sudo install -o root -g root -m 0644 "$MAP_SOURCE" "$MAP_TARGET"

echo "[+] Installing man page..."

sudo mkdir -p "$MAN_TARGET_DIR"
sudo install -o root -g root -m 0644 "$MAN_SOURCE" "$MAN_TARGET"

echo "[+] Installing linux-setup-map command..."

sudo tee "$CMD_TARGET" >/dev/null <<EOF
#!/bin/sh

GUIDE_FILE="$MAP_TARGET"

case "\$1" in
	man)
		exec man linux_setup
		;;
	""|help|--help|-h)
		if command -v less >/dev/null 2>&1; then
			exec less "\$GUIDE_FILE"
		else
			exec cat "\$GUIDE_FILE"
		fi
		;;
	*)
		echo "Uso:"
		echo "  linux-setup-map"
		echo "  linux-setup-map man"
		echo ""
		echo "Comandi:"
		echo "  linux-setup-map      apre la guida testuale"
		echo "  linux-setup-map man  apre la pagina man"
		exit 1
		;;
esac
EOF

sudo chmod +x "$CMD_TARGET"

if command -v mandb >/dev/null 2>&1; then
	echo "[+] Updating man database..."
	sudo mandb
else
	echo "[=] mandb non trovato, salto update database man."
	echo "    La pagina potrebbe comunque essere visibile con:"
	echo "    man /usr/local/share/man/man7/linux_setup.7"
fi

echo ""
echo "[+] Installazione completata."
echo ""
echo "Ora puoi usare:"
echo ""
echo "  linux-setup-map"
echo "  linux-setup-map man"
echo "  man linux_setup"
echo ""

