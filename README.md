# CPH2121 under-display fingerprint fix

Magisk module for the Oppo A93 (CPH2121) on a GSI. (Tested on Android 16 and Android 17)
Status: experimental, reads can still be unreliable.

## Install
Flash the zip from Releases in Magisk, reboot, enroll a finger.

## Commands (as root)
`sh /data/adb/modules/cph2121_oplus_udfps_bridge/service.sh [status|restart|stop|delay N|lead N|off N|dim N]`

## Layout
- `module/`: contents of the flashable zip
- `overlay_src/`: source of CPH2121Udfps.apk (sensor position)
