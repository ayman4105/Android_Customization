# ADB with Cuttlefish — Quick Guide

A quick-study guide for understanding how **Android Studio**, **Gradle**, **ADB**, and **Cuttlefish** work together during Android app development.

---

## 1. Core Idea

```text
Android Studio writes the app.
Gradle builds the APK.
ADB sends commands and files to Android.
Cuttlefish runs Android.
Cloud Android only displays the Cuttlefish screen.
```

```text
Kotlin + XML
     ↓
   Gradle
     ↓
app-debug.apk
     ↓
    ADB
     ↓
Cuttlefish Android
     ↓
Cloud Android Web UI
```

---

## 2. What Is ADB?

**ADB** means:

```text
Android Debug Bridge
```

ADB is the communication bridge between the development computer and an Android device.

The Android device can be:

- A physical Android phone
- Android Emulator
- Cuttlefish
- Android running as a virtual machine above a hypervisor

```text
Development Computer
        ↕
       ADB
        ↕
Android Device
```

ADB does not build the application and does not start Cuttlefish. It only communicates with an Android system that is already running.

---

## 3. ADB Architecture

ADB has three main parts:

```text
┌─────────────────────────────────┐
│ Ubuntu Host                     │
│                                 │
│ Android Studio / Terminal       │
│              ↓                  │
│ ADB Client                      │
│              ↓                  │
│ ADB Server                      │
└──────────────┬──────────────────┘
               │
               │ USB or TCP
               ▼
┌─────────────────────────────────┐
│ Cuttlefish Android              │
│                                 │
│ adbd Daemon                     │
│              ↓                  │
│ Android System                  │
└─────────────────────────────────┘
```

### ADB Client

The command or tool that requests an operation.

Examples:

```bash
adb devices
adb install app.apk
```

Android Studio also acts as an ADB client when the **Run** button is pressed.

### ADB Server

A background process on Ubuntu that manages communication with Android devices.

It normally listens locally on TCP port:

```text
5037
```

### `adbd`

A daemon running inside Android. It receives ADB requests and asks Android services to execute them.

---

## 4. ADB and Cuttlefish

Cuttlefish is started separately:

```bash
launch_cvd
```

After Android boots, ADB can see the virtual device.

Example Cuttlefish serial:

```text
0.0.0.0:6520
```

```text
Ubuntu
   │
   │ ADB over TCP
   ▼
0.0.0.0:6520
   │
   ▼
adbd inside Cuttlefish
   │
   ▼
Android Automotive OS
```

Check connected devices:

```bash
adb devices -l
```

Typical result:

```text
List of devices attached
0.0.0.0:6520    device product:hypernova_cockpit_x86_64 model:HyperNova_Cockpit
```

The word `device` means the connection is ready.

---

## 5. Selecting a Specific Device

Use `-s` when more than one Android device is connected.

```bash
adb -s 0.0.0.0:6520 shell
```

```text
-s = Select device by serial
```

```text
                 ┌── Physical phone
ADB ─────────────┼── Android Emulator
                 └── Cuttlefish 0.0.0.0:6520
                           ▲
                           │
                      Selected device
```

---

## 6. Opening an Android Shell

```bash
adb -s 0.0.0.0:6520 shell
```

This opens a terminal inside Cuttlefish Android.

```text
Before adb shell:
Ubuntu terminal

After adb shell:
Android terminal inside Cuttlefish
```

Example commands inside Android:

```bash
getprop ro.product.model
getprop ro.product.device
pm list packages
ls /system
```

Exit the Android shell:

```bash
exit
```

Run one Android command without entering the interactive shell:

```bash
adb -s 0.0.0.0:6520 shell getprop ro.product.model
```

---

## 7. Installing an APK

Android Studio builds an APK such as:

```text
app-debug.apk
```

Manual installation:

```bash
adb -s 0.0.0.0:6520 install app-debug.apk
```

Reinstall an existing development application:

```bash
adb -s 0.0.0.0:6520 install -r app-debug.apk
```

```text
-r = Replace the installed application
```

Installation flow:

```text
app-debug.apk
      ↓
ADB sends the file
      ↓
adbd receives it
      ↓
Android Package Manager checks it
      ↓
Application is installed in /data/app
```

The Android Package Manager checks:

- Application ID
- Version code
- Signature
- Minimum SDK
- Available storage
- APK validity

ADB transfers the APK, but Android decides whether installation is allowed.

---

## 8. What Happens When Android Studio Runs the App?

When **Run** is pressed:

```text
1. Gradle compiles Kotlin and XML
             ↓
2. Gradle creates app-debug.apk
             ↓
3. Android Studio selects Cuttlefish
             ↓
4. ADB sends the APK
             ↓
5. Package Manager installs it
             ↓
6. ADB starts MainActivity
             ↓
7. Android renders the app
             ↓
8. Cloud Android displays the screen
```

Manual equivalent:

```bash
adb -s 0.0.0.0:6520 install -r app-debug.apk
```

Then:

```bash
adb -s 0.0.0.0:6520 shell am start \
    -n com.hypernova.launcher.dev/com.hypernova.launcher.MainActivity
```

```text
am = Activity Manager
start = Start an Activity
```

---

## 9. Development App vs System App

### Development App

Installed by ADB:

```text
/data/app/
```

It can normally be removed using:

```bash
adb uninstall com.example.app
```

### System or Privileged App

Built into the Android image:

```text
/system/app/
/system/priv-app/
/system_ext/priv-app/
/product/app/
/product/priv-app/
```

It cannot normally be removed using `adb uninstall` because it is part of a read-only Android image.

In the HyperNova case:

```text
/system_ext/priv-app/HyperNovaLauncher/HyperNovaLauncher.apk
```

This was the system launcher already included in the Cuttlefish image.

---

## 10. The Version Downgrade Problem

The system image contained:

```text
Package: com.hypernova.launcher
Version code: 35
```

The Android Studio project initially created:

```text
Package: com.hypernova.launcher
Version code: 1
```

Android rejected the installation:

```text
INSTALL_FAILED_VERSION_DOWNGRADE
```

Flow:

```text
ADB sends APK successfully
         ↓
Package Manager reads versionCode
         ↓
Installed version = 35
New version = 1
         ↓
Android rejects the downgrade
```

This error proves that ADB communication was working. Android itself refused the package.

---

## 11. Why `adb uninstall` Failed

Command:

```bash
adb -s 0.0.0.0:6520 uninstall com.hypernova.launcher
```

Result:

```text
Failure [DELETE_FAILED_INTERNAL_ERROR]
```

Reason:

```text
com.hypernova.launcher
        ↓
/system_ext/priv-app/
        ↓
Part of the Android system image
        ↓
Cannot be removed like a normal /data/app package
```

ADB delivered the uninstall request correctly. Android rejected it because the package was a system application.

---

## 12. The Development Package Solution

The debug build was given a suffix:

```text
Base application ID:
com.hypernova.launcher

Debug application ID:
com.hypernova.launcher.dev
```

This allowed both applications to exist together:

```text
Cuttlefish Android
│
├── /system_ext/priv-app/
│      └── com.hypernova.launcher
│          System launcher
│
└── /data/app/
       └── com.hypernova.launcher.dev
           Android Studio development build
```

Check the development package:

```bash
adb -s 0.0.0.0:6520 shell pm path com.hypernova.launcher.dev
```

Expected output:

```text
package:/data/app/.../base.apk
```

---

## 13. Cloud Android Web UI

The page at:

```text
https://localhost:8443
```

is only a visual interface for Cuttlefish.

It does not build or install applications.

```text
Android Studio
      ↓
Gradle builds APK
      ↓
ADB installs and starts the app
      ↓
Cuttlefish renders the screen
      ↓
Cloud Android shows the screen in the browser
```

Think of Cloud Android as a virtual HDMI display and control panel.

---

## 14. Essential ADB Commands

### List devices

```bash
adb devices -l
```

### Open Android shell

```bash
adb -s 0.0.0.0:6520 shell
```

### Read a system property

```bash
adb -s 0.0.0.0:6520 shell getprop ro.product.model
```

### Install an APK

```bash
adb -s 0.0.0.0:6520 install app-debug.apk
```

### Reinstall an APK

```bash
adb -s 0.0.0.0:6520 install -r app-debug.apk
```

### Uninstall a normal application

```bash
adb -s 0.0.0.0:6520 uninstall com.example.app
```

### Show the APK path

```bash
adb -s 0.0.0.0:6520 shell pm path com.example.app
```

### Show package information

```bash
adb -s 0.0.0.0:6520 shell dumpsys package com.example.app
```

### Start an Activity

```bash
adb -s 0.0.0.0:6520 shell am start \
    -n com.example.app/.MainActivity
```

### Stop an application

```bash
adb -s 0.0.0.0:6520 shell am force-stop com.example.app
```

### Read logs

```bash
adb -s 0.0.0.0:6520 logcat
```

### Copy a file to Android

```bash
adb -s 0.0.0.0:6520 push local_file.txt /data/local/tmp/
```

### Copy a file from Android

```bash
adb -s 0.0.0.0:6520 pull /data/local/tmp/file.txt
```

### Take a screenshot

```bash
adb -s 0.0.0.0:6520 exec-out screencap -p > screen.png
```

### Restart Android

```bash
adb -s 0.0.0.0:6520 reboot
```

---

## 15. Common Device States

```text
device
```

The device is connected and ready.

```text
offline
```

ADB knows the device, but communication is not ready.

```text
unauthorized
```

The device has not accepted the computer's ADB key. This is common with physical phones.

An empty device list means ADB cannot currently see Cuttlefish or any other Android device.

---

## 16. Quick Troubleshooting

### Restart the ADB server

```bash
adb kill-server
adb start-server
adb devices -l
```

### Check whether Cuttlefish is visible

```bash
adb devices -l
```

### Check the Android model

```bash
adb -s 0.0.0.0:6520 shell getprop ro.product.model
```

### Check the application path

```bash
adb -s 0.0.0.0:6520 shell pm path com.hypernova.launcher.dev
```

### Check version information

```bash
adb -s 0.0.0.0:6520 shell dumpsys package \
    com.hypernova.launcher.dev | grep -E "versionCode|versionName|codePath"
```

### Read application-related logs

```bash
adb -s 0.0.0.0:6520 logcat | grep -i hypernova
```

---

## 17. Final Flow

```text
┌──────────────────────────────┐
│ Ubuntu                       │
│                              │
│ Android Studio               │
│      ↓                       │
│ Gradle builds APK            │
│      ↓                       │
│ ADB                          │
└──────┬───────────────────────┘
       │
       │ APK + commands + logs
       ▼
┌──────────────────────────────┐
│ Cuttlefish Android           │
│                              │
│ adbd                         │
│      ↓                       │
│ Package Manager              │
│      ↓                       │
│ HyperNovaLauncher.dev        │
│      ↓                       │
│ MainActivity                 │
└──────┬───────────────────────┘
       │
       │ Screen frames
       ▼
┌──────────────────────────────┐
│ Cloud Android Web UI         │
│                              │
│ Application screen           │
└──────────────────────────────┘
```

---

## 18. Questions and Answers

### Is ADB an Android emulator?

No. ADB communicates with Android. Cuttlefish or an emulator runs Android.

### Does ADB build the APK?

No. Gradle builds the APK. ADB installs and starts it.

### Does ADB modify the AOSP image?

No. An ADB-installed app normally goes to `/data/app`. Changing the AOSP image requires an AOSP build.

### Why did `adb uninstall` fail for the original launcher?

Because the launcher was located in `/system_ext/priv-app` and was part of the system image.

### Why was `.dev` added to the debug application ID?

To install the Android Studio development build beside the existing system launcher without a package conflict.

### What does `adb shell` do?

It runs commands inside the Android system instead of on Ubuntu.

### What does `-s 0.0.0.0:6520` mean?

It selects the Cuttlefish device with that serial number.

### Does Cloud Android install the app?

No. It only displays and controls the Cuttlefish screen.

---

## 19. One-Line Summary

```text
ADB is the bridge used to send APKs, commands, files, logs, and debugging data between the development computer and Android.
```
