#!/usr/bin/env bash

# Cuttlefish ADB serial used in this project.
DEVICE="0.0.0.0:6520"

# List all connected Android devices.
adb devices -l

# Read basic device identity.
adb -s "$DEVICE" shell getprop ro.product.model
adb -s "$DEVICE" shell getprop ro.product.device

# Open an interactive Android shell.
# adb -s "$DEVICE" shell

# Check the development launcher path.
adb -s "$DEVICE" shell pm path com.hypernova.launcher.dev

# Show launcher version and installation path.
adb -s "$DEVICE" shell dumpsys package com.hypernova.launcher.dev \
    | grep -E "versionCode|versionName|codePath"

# Start the development launcher Activity.
adb -s "$DEVICE" shell am start \
    -n com.hypernova.launcher.dev/com.hypernova.launcher.MainActivity

# Read logs related to HyperNova.
# adb -s "$DEVICE" logcat | grep -i hypernova
