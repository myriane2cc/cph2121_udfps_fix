# remove leftovers from earlier versions so only one bridge runs
rm -f /data/adb/service.d/fpbridge.sh
for m in oplus_fpbridge cph2121_uplus_udfps_bridge a93fpcolor; do
  [ -d /data/adb/modules/$m ] && touch /data/adb/modules/$m/remove
done
