# Theater Elsewhere — Hello World (local IMM)

Minimal project that pushes a local `.imm` into **Theater Elsewhere** on a USB-connected Meta Quest and launches it via ADB intent.

This does **not** publish to Meta’s public catalog (Media Studio). It only loads a file already on the headset into `com.facebook.arvr.quillplayer`.

## Requirements

- Meta Quest with [Theater Elsewhere](https://www.meta.com/experiences/theater-elsewhere/2515021945210953/) installed  
- USB debugging / Developer Mode  
- [`adb`](https://developer.android.com/tools/adb) on the PC  

## Quick start

Put the headset **on**, then:

```powershell
cd theater-elsewhere-hello-world
.\launch-hello.ps1
```

Linux / macOS (device already has the script):

```bash
adb push hello-world.imm /sdcard/Android/data/com.facebook.arvr.quillplayer/files/hello-world.imm
adb push launch-hello.sh /sdcard/launch-hello-theater.sh
adb shell "sed -i 's/\r$//' /sdcard/launch-hello-theater.sh; sh /sdcard/launch-hello-theater.sh"
```

## Contents

| File | Description |
|------|-------------|
| `hello-world.imm` | Official sample from [Immersive-Foundation/IMM](https://github.com/Immersive-Foundation/IMM) (`exampleImmFiles/sample1.imm`) |
| `launch-hello.ps1` | Windows: push + wake + launch |
| `launch-hello.sh` | On-device / `adb shell` launcher |
| `LICENSE` | Apache-2.0 (IMM sample + scripts) |

## How the intent works

Theater Elsewhere reads the extra key **`QUILL_PATH`** (not `EXTRA_QUILL_PATH`):

```text
am start -a com.facebook.arvr.demoquillplayer.QuillPlayerVrActivity.VIEW \
  -n com.facebook.arvr.quillplayer/com.facebook.arvr.demoquillplayer.QuillPlayerVrActivity \
  --es QUILL_PATH /sdcard/Android/data/com.facebook.arvr.quillplayer/files/hello-world.imm \
  --es QUILL_NAME HelloWorld
```

`intent_cmd` alternative (VrShell style): semicolon-separated `KEY=value` pairs, **not** a JSON object:

```text
QUILL_PATH=/sdcard/.../hello-world.imm;QUILL_NAME=HelloWorld
```

## Verify (logcat)

```text
handleMessageLoadImmPath .../hello-world.imm
Loaded in CPU! (... ms), Immersive file: .../hello-world.imm
```

If you see `doffing headset`, wear the headset and run the launcher again.

## Alternatives without Meta catalog

IMM is open source (Apache-2.0). You can also play `.imm` files with the reference [ImmViewer](https://github.com/Immersive-Foundation/IMM) / [icosa-mirror/IMM](https://github.com/icosa-mirror/IMM) without Theater Elsewhere.

## Credits

- IMM sample: Immersive Foundation / Smoothstep lineage  
- Theater Elsewhere package: `com.facebook.arvr.quillplayer`
