#!/system/bin/sh
MODDIR=${0%/*}
D=/data/adb
SELF=$MODDIR/service.sh
PID=/dev/fpbridge.pid
HAL=vendor.oplus.hardware.biometrics.fingerprint@2.1-service

stop() {
  [ -f $PID ] && kill $(cat $PID) 2>/dev/null
  rm -f $PID
  pkill -f "[/]system/bin Bridge"
}

start() {
  stop
  for kv in fpdelay:40 fplead:10 fpoff:0 fpdim:0.6; do
    [ -f $D/${kv%:*} ] || echo ${kv#*:} > $D/${kv%:*}
  done
  (
    # only wait for what the bridge needs, not for the whole boot
    until [ -n "$(pidof zygote64)" ] && service check SurfaceFlinger | grep -q ": found"; do sleep 0.2; done
    last= me=
    while true; do
      now=$(pidof $HAL)
      # (re)register if the fingerprint service restarted or the bridge died
      if [ -n "$now" ] && { [ "$now" != "$last" ] || ! kill -0 $me 2>/dev/null; }; then
        [ -n "$me" ] && kill $me 2>/dev/null
        env -i $(cat /proc/$(pidof zygote64)/environ | tr "\0" "\n") CLASSPATH=$MODDIR/fpbridge21.dex app_process /system/bin Bridge $(cat $D/fpdelay) >/dev/fpbridge.log 2>&1 &
        me=$!
        last=$now
      fi
      sleep 1
    done
  ) >/dev/null 2>&1 &
  echo $! > $PID
}

restart() {
  stop
  kill $(pidof $HAL) $(pidof android.hardware.biometrics.fingerprint@2.1-service.oplus.compat) 2>/dev/null
  sleep 3
  nohup setsid sh $SELF >/dev/null 2>&1 &
}

usage() {
  echo "usage: service.sh [restart|stop|status|delay N|lead N|off N|dim N]"
  exit 1
}

case "$1" in
  "") start ;;
  restart) restart ;;
  stop) stop ;;
  status)
    pgrep -f "[/]system/bin Bridge" >/dev/null && echo running || echo stopped
    for f in fpdelay fplead fpoff fpdim; do echo "${f#fp}: $(cat $D/$f 2>/dev/null)"; done ;;
  delay|lead|off|dim)
    case "$2" in ""|*[!0-9.]*|*.*.*) usage ;; esac
    [ "$1" != dim ] && case "$2" in *.*) usage ;; esac
    echo "$2" > $D/fp$1
    # delay is only read at startup, the rest apply on the next touch
    [ "$1" = delay ] && restart ;;
  *) usage ;;
esac
