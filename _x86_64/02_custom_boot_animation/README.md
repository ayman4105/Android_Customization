# HyperNova Cockpit — Custom Boot Animation

## 1. Goal

Replace the default AAOS/Cuttlefish boot animation with a HyperNova Cockpit boot animation while keeping the original Trout base unchanged.

```text
Cuttlefish Boot
      ↓
Android Boot Process
      ↓
BootAnimation Service
      ↓
/product/media/bootanimation.zip
      ↓
HyperNova Boot Animation
      ↓
Launcher Starts
      ↓
Splash Screen
      ↓
Home Screen
```

> Important: the boot animation is not the Launcher and not the Launcher splash screen. It runs during Android boot, before the Launcher Home UI becomes available.

---

## 2. Current HyperNova Product Structure

```text
device/hypernova/cockpit/
├── AndroidProducts.mk
├── hypernova_cockpit_x86_64.mk
└── bootanimation/
    ├── bootanimation.zip
    ├── generate_bootanimation.py
    └── output/
        ├── desc.txt
        ├── part0/
        └── part1/
```

The HyperNova product inherits from Trout:

```text
Trout Base Product
        ↓ inherit
HyperNova Custom Product
        ↓
HyperNova Branding + Custom Assets
```

---

## 3. Original Boot Animation

The original system used:

```text
/system/media/bootanimation.zip
```

This was verified using:

```bash
adb -s 0.0.0.0:6520 logcat -d -s BootAnimation
```

The log showed:

```text
/system/media/bootanimation.zip is loaded successfully
```

We did not modify the original Trout or AAOS file.

---

## 4. HyperNova Boot Animation Integration

The custom animation is copied to:

```text
/product/media/bootanimation.zip
```

The HyperNova product makefile contains:

```makefile
# HyperNova custom boot animation
PRODUCT_COPY_FILES += \
    device/hypernova/cockpit/bootanimation/bootanimation.zip:$(TARGET_COPY_OUT_PRODUCT)/media/bootanimation.zip
```

Build flow:

```text
device/hypernova/cockpit/bootanimation/bootanimation.zip
                         ↓
               Android Build System
                         ↓
                    product.img
                         ↓
          /product/media/bootanimation.zip
                         ↓
               BootAnimation Service
```

After booting the HyperNova image, the integration was verified with:

```bash
adb -s 0.0.0.0:6520 logcat -d -s BootAnimation | grep "loaded successfully"
```

Expected result:

```text
/product/media/bootanimation.zip is loaded successfully
```

---

## 5. Boot Animation Format

A traditional Android boot animation is a ZIP file containing image frames and a description file.

```text
bootanimation.zip
├── desc.txt
├── part0/
│   ├── frame0000.png
│   ├── frame0001.png
│   ├── frame0002.png
│   └── ...
└── part1/
    ├── frame0000.png
    ├── frame0001.png
    └── ...
```

For the current Cuttlefish display:

```text
Resolution : 1080 × 600
Density    : 120 dpi
Refresh    : 60 Hz
Orientation: Landscape
```

The animation can use 30 FPS even though the display runs at 60 Hz.

Example `desc.txt`:

```text
1080 600 30
p 1 0 part0
p 0 0 part1
```

Meaning:

```text
1080 600 30
  │    │   │
  │    │   └── Animation FPS
  │    └────── Height
  └─────────── Width
```

```text
p 1 0 part0
  │ │   │
  │ │   └── Frame directory
  │ └────── Pause after the part
  └──────── Play once
```

```text
p 0 0 part1
  │
  └── Repeat until Android finishes booting
```

Animation flow:

```text
Boot Starts
    ↓
part0
    ↓
Intro Animation — Play Once
    ↓
part1
    ↓
Loading Animation — Loop
    ↓
Android Boot Completes
    ↓
BootAnimation Stops
    ↓
Launcher Starts
```

---

## 6. Why Python Was Used

Python is not required by Android.

It was used only as a development tool to automatically generate PNG frames and create the final ZIP file.

```text
Python Script
      ↓
Generate PNG Frames
      ↓
Create desc.txt
      ↓
Create bootanimation.zip
      ↓
AOSP Build
      ↓
product.img
      ↓
Android BootAnimation Service
```

Android does not run the Python script during boot.

Android only reads:

```text
/product/media/bootanimation.zip
```

Python is useful for:

- Fade-in and fade-out effects.
- Moving lines and scan effects.
- Loading bars.
- Simple particles.
- Text animation.
- Automatically generating many frames.
- Rebuilding the animation in a repeatable way.

---

## 7. Other Tools That Can Be Used

Python is only one option.

### After Effects

Best for professional 2D motion graphics.

```text
After Effects
      ↓
Render PNG Sequence
      ↓
part0 / part1
      ↓
bootanimation.zip
```

Good for:

- Logo reveal.
- Glow effects.
- Automotive HUD effects.
- Motion graphics.
- Professional transitions.

### Blender

Best for 3D animation.

```text
Blender Scene
      ↓
Render PNG Sequence
      ↓
part0 / part1
      ↓
bootanimation.zip
```

Good for:

- 3D HyperNova logo.
- Camera movement.
- Lighting effects.
- Metallic automotive effects.
- 3D particles.

### FFmpeg

Useful when the animation already exists as a video.

Example:

```bash
mkdir -p part0

ffmpeg \
    -i hypernova_intro.mp4 \
    -vf "scale=1080:600,fps=30" \
    part0/frame%04d.png
```

Flow:

```text
MP4 Video
    ↓
FFmpeg
    ↓
PNG Frames
    ↓
Boot Animation Structure
    ↓
bootanimation.zip
```

### Figma / Photoshop / GIMP

These tools can create the visual assets and static frames.

Typical flow:

```text
Figma / Photoshop / GIMP
           ↓
     Create Visual Assets
           ↓
After Effects / Blender / Python
           ↓
        Animation Frames
           ↓
      bootanimation.zip
```

---

## 8. Recommended Workflow for HyperNova

For quick prototypes:

```text
Python
   ↓
Generate Frames
   ↓
bootanimation.zip
   ↓
AOSP Build
```

For a final professional demo:

```text
Figma / Illustrator
        ↓
Logo and Visual Design
        ↓
After Effects or Blender
        ↓
Animation Render
        ↓
FFmpeg
        ↓
1080 × 600 PNG Frames
        ↓
bootanimation.zip
        ↓
AOSP Product Build
```

---

# Build and Run Steps

## Step 1 — Enter the AOSP Root Directory

```bash
cd /mnt/wwn-0x5002538e7006e10b-part3
```

## Step 2 — Load the Android Build Environment

```bash
source build/envsetup.sh
```

## Step 3 — Select the HyperNova Product

```bash
lunch hypernova_cockpit_x86_64-trunk_staging-userdebug
```

## Step 4 — Generate the Boot Animation

Only needed when using the Python generator:

```bash
python3 device/hypernova/cockpit/bootanimation/generate_bootanimation.py
```

Check the generated ZIP:

```bash
ls -lh device/hypernova/cockpit/bootanimation/bootanimation.zip
```

Check the ZIP structure:

```bash
unzip -l device/hypernova/cockpit/bootanimation/bootanimation.zip | head -20
```

Check `desc.txt`:

```bash
unzip -p \
device/hypernova/cockpit/bootanimation/bootanimation.zip \
desc.txt
```

## Step 5 — Build Android

```bash
m -j$(nproc)
```

## Step 6 — Stop the Running Cuttlefish Instance

```bash
stop_cvd
```

## Step 7 — Launch the New Build

```bash
launch_cvd \
    --config=auto \
    --resume=false \
    --daemon
```

## Step 8 — Check ADB

```bash
adb devices -l
```

Current device serial:

```text
0.0.0.0:6520
```

## Step 9 — Verify the Boot Animation Path

```bash
adb -s 0.0.0.0:6520 logcat -d -s BootAnimation \
    | grep "loaded successfully"
```

Expected result:

```text
/product/media/bootanimation.zip is loaded successfully
```

## Step 10 — Watch the Animation

Open the Cuttlefish WebRTC viewer in the browser, then reboot the Android guest:

```bash
adb -s 0.0.0.0:6520 reboot
```

Watch the complete flow:

```text
Boot Animation
      ↓
Launcher Starts
      ↓
Splash Screen
      ↓
Home Screen
```

---

# Quick Troubleshooting

### The old animation still appears

Check which file Android loaded:

```bash
adb -s 0.0.0.0:6520 logcat -d -s BootAnimation
```

Expected:

```text
/product/media/bootanimation.zip is loaded successfully
```

### The custom ZIP exists in source but not in Android

Check:

```bash
adb -s 0.0.0.0:6520 shell \
    ls -lh /product/media/bootanimation.zip
```

If the file is missing, check `PRODUCT_COPY_FILES` and rebuild.

### The animation ZIP is invalid

Check:

```bash
unzip -t device/hypernova/cockpit/bootanimation/bootanimation.zip
```

Correct structure:

```text
desc.txt
part0/frameXXXX.png
part1/frameXXXX.png
```

Do not add an extra top-level directory such as:

```text
bootanimation/desc.txt
bootanimation/part0/
```

The files must be directly at the ZIP root.

---

# Questions and Answers

### Is the Boot Animation the Launcher?

No.

```text
Boot Animation
      ↓
Android becomes ready
      ↓
Launcher starts
      ↓
Launcher Splash Screen
      ↓
Home Screen
```

### Is Python required?

No.

Python was used only to generate animation assets automatically.

Other options include:

```text
After Effects
Blender
FFmpeg
Figma
Photoshop
GIMP
```

### Does Android run the Python script?

No.

Android only reads the final file:

```text
/product/media/bootanimation.zip
```

### Why use `/product/media/`?

Because the animation belongs to the HyperNova product customization layer.

This keeps the original Trout and AAOS system files unchanged.

```text
Trout Base
    +
HyperNova Product Layer
    ↓
/product/media/bootanimation.zip
```

### What is the main goal of this task?

To prove that HyperNova can override a default AAOS visual asset through its own product layer without directly modifying the Trout base product.

---

## Final Status

```text
[✓] HyperNova custom product created
[✓] HyperNova product identity verified
[✓] Cuttlefish booted successfully
[✓] Default boot animation path identified
[✓] Custom animation copied to product partition
[✓] BootAnimation Service loads HyperNova product file
[✓] Custom animation generation workflow created

Next focus:
[ ] Launcher Splash Screen
[ ] HyperNova Home Screen
```
