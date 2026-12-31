#!/system/bin/sh
# Kuntao configfs transaction; do not bind until the relevant FFS is ready.
set -eu
g=/config/usb_gadget/g1
c=$g/configs/b.1
mode="$1"
udc=$(getprop sys.usb.controller)
[ "$udc" = 7000000.dwc3 ] && [ -e "/sys/class/udc/$udc" ]
[ "$(getprop sys.usb.config)" = "$mode" ] || exit 1
case "$mode" in
  adb|sideload) pid=0xd001; f1=ffs.adb; f2= ;;
  fastboot) pid=0x4ee0; f1=ffs.fastboot; f2= ;;
  mtp,adb) pid=0x4ee2; f1=ffs.mtp; f2=ffs.adb ;;
  mass_storage,adb) pid=0xd002; f1=mass_storage.usb0; f2=ffs.adb ;;
  *) exit 1 ;;
esac
[ "$(getprop sys.usb.ffs.ready)" = 1 ]
if [ "$mode" = mtp,adb ]; then [ "$(getprop sys.usb.ffs.mtp.ready)" = 1 ]; fi
same_link() {
  [ -L "$c/$1" ] && [ "$(readlink -f "$c/$1")" = "$g/functions/$2" ]
}
composition_matches() {
  same_link f1 "$f1" || return 1
  if [ -n "$f2" ]; then same_link f2 "$f2" || return 1
  else [ ! -e "$c/f2" ] && [ ! -L "$c/f2" ] || return 1; fi
  [ ! -e "$c/f3" ] && [ ! -L "$c/f3" ]
}
bound=$(cat "$g/UDC")
if [ -n "$bound" ]; then
  # The identical configuration is already genuinely bound. Do not disconnect.
  [ "$bound" = "$udc" ] && composition_matches &&
     [ "$(cat "$g/idProduct")" = "$pid" ] || {
       echo "Kuntao recovery USB: composition conflict; waiting for normal none transition" >/dev/kmsg
       exit 1
     }
  setprop sys.usb.state "$mode"
  exit 0
fi
rm -f "$c/f1" "$c/f2" "$c/f3"
echo 0x18d1 > "$g/idVendor"
echo "$pid" > "$g/idProduct"
echo "$mode" > "$c/strings/0x409/configuration"
ln -s "$g/functions/$f1" "$c/f1"
if [ -n "$f2" ]; then ln -s "$g/functions/$f2" "$c/f2"; fi
# Property may have changed during setup; never bind stale config.
[ "$(getprop sys.usb.config)" = "$mode" ]
echo "$udc" > "$g/UDC"
[ "$(cat "$g/UDC")" = "$udc" ] && composition_matches
setprop sys.usb.state "$mode"
