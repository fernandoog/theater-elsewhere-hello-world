# Theater Elsewhere — Hello World (IMM local)

Proyecto mínimo: sube un `.imm` local a una Meta Quest por USB y lo abre dentro de **Theater Elsewhere** (`com.facebook.arvr.quillplayer`) con un intent ADB.

**No** publica en el catálogo de Meta (Media Studio). Solo reproduce un fichero ya en el headset.

---

## Historia del formato IMM

IMM nace del problema de **distribuir cine VR que sigue siendo 3D** hasta el momento de verlo. Un corto Quill no es un MP4: son strokes, capas, audio espacial y timeline. Aplanar eso a vídeo 360 pierde el 6DoF. Hacía falta un formato de *delivery* (como un JPG de la escena inmersiva), no de autoría.

| Momento | Historia del formato |
|---------|----------------------|
| **~2019** | Con **Quill Theater** en Quest, Oculus necesita empaquetar “Quillustrations” para streamear/cargar en el headset. El runtime de distribución que usa ese player es lo que después se conoce como **IMM** (*Immersive Media*): scenegraph + timeline sin comprimir, assets comprimidos, acceso random, contenedores versionados. |
| **2019–2021** | IMM vive como formato **cerrado** del pipeline Quill → Media Studio / Oculus TV. Playback nativo casi solo en hardware Oculus; fuera de ahí había que exportar a FBX/Alembic/vídeo y perder el player nativo. Obras tempranas entregadas así: *The Remedy*, series como *Tales from Soda Island*, etc. |
| **Jun 2021** | Aparece el repo público [Immersive-Foundation/IMM](https://github.com/Immersive-Foundation/IMM) (GitHub). |
| **Sep 2021** | Al ceder Quill a **Smoothstep**, Meta/Smoothstep **open-sourcean IMM** y un player de referencia (Apache 2.0): importer, exporter, ImmViewer (Windows GL/DX), plugin Unity, ruta Android. Objetivo declarado: ampliar el ecosistema de creadores/audiencia y que el playback no quede atrapado solo en Oculus. |
| **2021–2024** | El formato sigue siendo el paquete que consume el viewer de Quest (VR Animation Player). Spec de facto = código C++ (`libImmImporter` / `libImmExporter`); no hay un RFC byte-a-byte separado. |
| **Oct 2024** | El viewer Meta se relanza como **[Theater Elsewhere](https://www.meta.com/experiences/theater-elsewhere/2515021945210953/)**; sigue leyendo `.imm` (catálogo curado + uploads vía Media Studio). |
| **2025–** | **Icosa Foundation** preserva builds reproducibles y deps ([icosa-mirror/IMM](https://github.com/icosa-mirror/IMM)), con miras a Unity/Godot/Web y a que las obras Quill sigan reproducibles si Meta retira el catálogo. |

Idea clave: **IMM no es el formato de proyecto de Quill**; es el de **entrega**. Autoreas en Quill (o con `libImmExporter`), exportas `.imm`, y cualquier player compatible lo reproduce — Theater Elsewhere, ImmViewer OSS, Unity, o este Hello World por ADB.

```text
Autoría (cerrada / PCVR)     Entrega (IMM, abierto)        Playback
Quill / exporter  ────────►  .imm (Immersiv…)  ────────►  Theater Elsewhere
                                                      └─► ImmViewer / Unity / sideload
```

Este repo usa un `.imm` de sample OSS y lo abre en Theater Elsewhere **sin** pasar por Media Studio.

---

## El formato IMM

**IMM** (*Immersive Media*) es un contenedor binario de **entrega runtime** para cine/animación **6DoF**. El espectador está *dentro* del espacio; no es vídeo 360 ni light-field: se mantiene geometría 3D (strokes Quill, mallas, imágenes en espacio, audio espacial, timeline) hasta el render en el headset.

| Propiedad | Detalle |
|-----------|---------|
| Extensión | `.imm` |
| Licencia (stack OSS) | **Apache 2.0** |
| Magic / firma | ASCII `Immersiv` (8 bytes) |
| Analogía | Como un **JPG**: para almacenar, streamear y reproducir; **no** para reeditar. Autorea en Quill (o fuente) y re-exporta. |
| Spec de facto | Código de `libImmImporter` / `libImmExporter` |

Diseño:

1. **Scenegraph + timeline** sin comprimir (fácil de parsear / streamear).  
2. **Assets comprimidos** con codec por tipo de contenedor.  
3. Lectura en **orden aleatorio** → carga bajo demanda.  
4. Contenedores **versionados** (formato vivo).  
5. API-neutral: el mismo fichero alimenta OpenGL, DirectX, GLES, Unity, etc.

Contenido típico: `Quill.Paint`, `Quill.Picture`, `Quill.Sound`, grupos/capas, timeline, spawn areas, fondos.

```text
┌──────────────────────────────────────┐
│ Header: "Immersiv" + versionado      │
├──────────────────────────────────────┤
│ Metadatos sin comprimir              │
│  scenegraph · timeline · spawn       │
├──────────────────────────────────────┤
│ Assets comprimidos (random access)   │
│  paint · pictures · audio · …        │
└──────────────────────────────────────┘
```

El `hello-world.imm` de este repo es el sample oficial `exampleImmFiles/sample1.imm` (~5.6 MB): bosque con paint, partículas, audio y una imagen de fondo.

Límites de **Media Studio** (solo si publicas al catálogo Meta; no aplican al player OSS): ≤65 draw cells, ≤1.5 GB RAM, ≤1.2 M triángulos/frame, ≤20 canales de sonido, ≤6 spawn areas, estado “Mobile VR Ready” en Quill.

---

## Alternativas (sin pasar por el catálogo Meta)

IMM **no es propiedad de Meta**. Puedes reproducir y, con más trabajo, distribuir fuera de Theater Elsewhere / Media Studio.

| Objetivo | Camino |
|----------|--------|
| Ver `.imm` en PC | [ImmViewer](https://github.com/Immersive-Foundation/IMM) (OpenGL/DX); plugin Unity |
| Ver `.imm` en Quest sin Theater Elsewhere | Sideload del ImmViewer Android ([icosa-mirror/IMM](https://github.com/icosa-mirror/IMM) documenta `…/files/IMM/`) |
| Ver `.imm` en Theater Elsewhere sin publicar | **Este repo** (`QUILL_PATH` + ADB) |
| Crear look Quill | [Quill by Smoothstep](https://quill.art/) — PCVR + Link (gratis); no hay autor standalone Quill |
| Crear pintura VR **en las gafas** sin Meta | **[Open Brush](https://docs.openbrush.app/)** (ex Tilt Brush) → GLB / `.tilt` → [Icosa Gallery](https://opencollective.com/icosa) |
| Pipeline DCC | Quill exporta FBX / Alembic / USD hacia Maya, Unity, Blender, etc. |
| Vídeo 180/360 | YouTube VR, DeoVR (Quest TV UGC de vídeo se cerró en 2025) |

```text
Con Meta     Quill → .imm → Media Studio → Theater Elsewhere
Sin Meta     .imm → ImmViewer / Unity / sideload / intent local (este repo)
Otro mundo   Open Brush → GLB/tilt → Icosa Gallery   (no es IMM)
```

**Resumen:** para *consumir* IMM no hace falta Media Studio. Para *crear* el estilo Quill casi siempre hace falta Quill en PC. Para un ecosistema de creación+publicación 100 % abierto en standalone Quest, hoy Open Brush + Icosa es más maduro; IMM es la vía abierta para **preservar y reproducir** el corpus Quill.

---

## Requisitos

- Meta Quest con [Theater Elsewhere](https://www.meta.com/experiences/theater-elsewhere/2515021945210953/) instalado  
- USB debugging / Developer Mode  
- [`adb`](https://developer.android.com/tools/adb) en el PC  

## Uso rápido

Ponte las gafas y ejecuta:

```powershell
cd theater-elsewhere-hello-world
.\launch-hello.ps1
```

Linux / macOS:

```bash
adb push hello-world.imm /sdcard/Android/data/com.facebook.arvr.quillplayer/files/hello-world.imm
adb push launch-hello.sh /sdcard/launch-hello-theater.sh
adb shell "sed -i 's/\r$//' /sdcard/launch-hello-theater.sh; sh /sdcard/launch-hello-theater.sh"
```

## Contenido del repo

| Archivo | Descripción |
|---------|-------------|
| `hello-world.imm` | Sample Immersive Foundation (`sample1.imm`) |
| `launch-hello.ps1` | Windows: push + wake + launch |
| `launch-hello.sh` | Launcher en-device / `adb shell` |
| `LICENSE` | Apache-2.0 |

## Cómo funciona el intent

Theater Elsewhere lee el extra **`QUILL_PATH`** (no `EXTRA_QUILL_PATH`):

```text
am start -a com.facebook.arvr.demoquillplayer.QuillPlayerVrActivity.VIEW \
  -n com.facebook.arvr.quillplayer/com.facebook.arvr.demoquillplayer.QuillPlayerVrActivity \
  --es QUILL_PATH /sdcard/Android/data/com.facebook.arvr.quillplayer/files/hello-world.imm \
  --es QUILL_NAME HelloWorld
```

Alternativa `intent_cmd` (estilo VrShell): pares `CLAVE=valor` separados por `;`, **no** un objeto JSON:

```text
QUILL_PATH=/sdcard/.../hello-world.imm;QUILL_NAME=HelloWorld
```

## Verificación (logcat)

```text
handleMessageLoadImmPath .../hello-world.imm
Loaded in CPU! (... ms), Immersive file: .../hello-world.imm
```

Si aparece `doffing headset`, ponte las gafas y vuelve a lanzar.

## Enlaces

- [Immersive-Foundation/IMM](https://github.com/Immersive-Foundation/IMM) · [icosa-mirror/IMM](https://github.com/icosa-mirror/IMM)  
- [quill.art](https://quill.art/) · [Open Brush](https://docs.openbrush.app/) · [Icosa](https://opencollective.com/icosa)  
- [Theater Elsewhere — Meta Store](https://www.meta.com/experiences/theater-elsewhere/2515021945210953/)  
- [Blog Meta — Theater Elsewhere (2024)](https://www.meta.com/blog/theater-elsewhere-vr-animation-quill-smoothstep-goro-fujita/)  
- [A New Milestone for Quill (2021)](https://www.meta.com/blog/a-new-milestone-for-quill/)

## Créditos

- Sample IMM: Immersive Foundation / linaje Smoothstep–Quill  
- Theater Elsewhere: paquete `com.facebook.arvr.quillplayer`
