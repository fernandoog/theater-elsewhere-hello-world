#!/system/bin/sh
# Launch a local .imm inside Theater Elsewhere (com.facebook.arvr.quillplayer).
# Extra key must be QUILL_PATH (not EXTRA_QUILL_PATH).
# intent_cmd alternative: "QUILL_PATH=/path/file.imm;QUILL_NAME=HelloWorld"

IMM="${1:-/sdcard/Android/data/com.facebook.arvr.quillplayer/files/hello-world.imm}"
PKG=com.facebook.arvr.quillplayer
ACT=$PKG/com.facebook.arvr.demoquillplayer.QuillPlayerVrActivity
VIEW=com.facebook.arvr.demoquillplayer.QuillPlayerVrActivity.VIEW

am force-stop "$PKG"
sleep 1
am start -a "$VIEW" -n "$ACT" --es QUILL_PATH "$IMM" --es QUILL_NAME HelloWorld --es QUILL_ARTIST_NAME Quest2Lab
echo launched="$IMM"
