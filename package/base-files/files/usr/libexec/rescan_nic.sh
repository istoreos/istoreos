#!/bin/sh

CFG="${CFG:-/etc/board.json}"

. /lib/functions/uci-defaults.sh

board_config_update

if json_is_a network object; then
    [ "$1" = "-k" ] && exit 0
    # Create new network object
    json_add_object "network"
    json_close_object
    # Fix duplicate "network" in jshn.sh's K_J_V, which generates invalid network object
    _json_get_var FIELDS K_J_V
    _json_set_var K_J_V "$(echo $FIELDS | sed 's/ network//g' ) network"
    unset FIELDS
fi

INTERFACES=$(ls /sys/class/net/ | grep eth)
ETHNUM=$(echo $INTERFACES | wc -w)
[ $ETHNUM -eq 0 ] && exit 0

if [ $ETHNUM -eq 1 ]; then
    ucidef_set_interface_lan 'eth0' 'dhcp'
else
    ucidef_set_interface_wan 'eth0'
    lan_interface=""
    for eth_interface in $INTERFACES; do
        [ "$eth_interface" = "eth0" ] || lan_interface="$lan_interface $eth_interface"
    done
    [ -n "$lan_interface" ] && ucidef_set_interface_lan "$lan_interface"
fi

# Keep the old files and pending UCI edits until the new network is committed.
backup=$(mktemp -d /etc/.rescan_nic.XXXXXX) || exit 1
trap 'rm -rf "$backup"' EXIT
[ ! -e "$CFG" ] || cp -p "$CFG" "$backup/board" || exit 1
[ ! -e /etc/config/network ] || cp -p /etc/config/network "$backup/network" || exit 1
[ ! -e /tmp/.uci/network ] || cp -p /tmp/.uci/network "$backup/delta" || exit 1

restore_file() {
    if [ -e "$backup/$1" ]; then
        mv -f "$backup/$1" "$2"
    else
        rm -f "$2"
    fi
}

trap '
    restore_file board "$CFG"
    restore_file network /etc/config/network
    restore_file delta /tmp/.uci/network
    rmdir "$backup"
' EXIT
trap 'exit 1' HUP INT TERM

board_config_flush || exit 1

[ -s "$CFG" ] || {
    echo "Board config file $CFG is empty!" >&2
    exit 1
}

dhcp_default_duid=$(uci -q get network.globals.dhcp_default_duid)
ula_prefix=$(uci -q get network.globals.ula_prefix)

rm -f /etc/config/network || exit 1

/bin/config_generate >/dev/null || exit 1
[ -s /etc/config/network ] || exit 1
uci -q get network.lan.device >/dev/null || exit 1

if [ -n "$dhcp_default_duid" ]; then
    uci -q set network.globals.dhcp_default_duid="$dhcp_default_duid" || exit 1
fi

if [ -n "$ula_prefix" ]; then
    uci -q set network.globals.ula_prefix="$ula_prefix" || exit 1
fi
uci -q commit network || exit 1

trap - EXIT HUP INT TERM
rm -rf "$backup"

[ "$1" = "-k" ] || /etc/init.d/network reload
