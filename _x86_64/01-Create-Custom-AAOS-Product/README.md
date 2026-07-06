# 01 — Create a Custom AAOS Product on Top of Trout

## Goal

Create the first **HyperNova Cockpit** customization layer without modifying Google Trout directly.

The idea is:

```text
AOSP
  ↓
AAOS
  ↓
Trout x86_64
  ↓ inherit
HyperNova Cockpit x86_64
```

At this stage, we are **not changing the UI yet**. We are creating our own Android product and inheriting the existing Trout product as the base.

---

## Why Start With a Custom Product?

Editing files directly inside:

```text
device/google/trout/
```

would mix our changes with the reference platform.

Instead, keep our work in a separate directory:

```text
device/hypernova/cockpit/
```

This gives us a clean layer for future work:

```text
HyperNova Product
│
├── Branding
├── Product properties
├── Resource overlays
├── System apps
├── Init services
├── SELinux policy
├── VHAL integration
└── QNX communication
```

---

## Directory Structure

From the AOSP root:

```bash
mkdir -p device/hypernova/cockpit
```

Initial structure:

```text
device/hypernova/cockpit/
│
├── AndroidProducts.mk
└── hypernova_cockpit_x86_64.mk
```

The two files have different jobs:

```text
AndroidProducts.mk
        │
        └── Registers the product with the Android build system

hypernova_cockpit_x86_64.mk
        │
        └── Describes the product configuration itself
```

---

# 1. AndroidProducts.mk

Create:

```text
device/hypernova/cockpit/AndroidProducts.mk
```

Content:

```makefile
PRODUCT_MAKEFILES := \
    hypernova_cockpit_x86_64:$(LOCAL_DIR)/hypernova_cockpit_x86_64.mk

COMMON_LUNCH_CHOICES := \
    hypernova_cockpit_x86_64-trunk_staging-userdebug
```

## Line-by-Line Explanation

### `PRODUCT_MAKEFILES := \`

```makefile
PRODUCT_MAKEFILES := \
```

This variable exposes product definition files to the Android build system.

Mental model:

```text
Android Build System
        │
        ▼
Which products are available?
        │
        ▼
PRODUCT_MAKEFILES
```

### `hypernova_cockpit_x86_64:...`

```makefile
hypernova_cockpit_x86_64:$(LOCAL_DIR)/hypernova_cockpit_x86_64.mk
```

This maps:

```text
Product name
hypernova_cockpit_x86_64
        │
        ▼
Product definition file
device/hypernova/cockpit/hypernova_cockpit_x86_64.mk
```

### `$(LOCAL_DIR)`

Inside this file:

```text
$(LOCAL_DIR)
```

refers to:

```text
device/hypernova/cockpit
```

Therefore:

```text
$(LOCAL_DIR)/hypernova_cockpit_x86_64.mk
```

resolves to:

```text
device/hypernova/cockpit/hypernova_cockpit_x86_64.mk
```

### `COMMON_LUNCH_CHOICES`

```makefile
COMMON_LUNCH_CHOICES := \
    hypernova_cockpit_x86_64-trunk_staging-userdebug
```

This exposes the lunch configuration used in this project:

```text
hypernova_cockpit_x86_64-trunk_staging-userdebug
│                         │             │
│                         │             └── Build variant
│                         └──────────────── Release configuration
└────────────────────────────────────────── Product
```

For this project:

```text
Product        = hypernova_cockpit_x86_64
Release config = trunk_staging
Variant        = userdebug
```

---

# 2. hypernova_cockpit_x86_64.mk

Create:

```text
device/hypernova/cockpit/hypernova_cockpit_x86_64.mk
```

Content:

```makefile
# Use Trout x86_64 as the virtualization-ready AAOS base.
$(call inherit-product, device/google/trout/aosp_trout_x86_64.mk)

# HyperNova product identity.
PRODUCT_NAME := hypernova_cockpit_x86_64
PRODUCT_MODEL := HyperNova Cockpit
PRODUCT_BRAND := HyperNova
PRODUCT_MANUFACTURER := HyperNova Team
```

## Line-by-Line Explanation

### Inherit Trout

```makefile
$(call inherit-product, device/google/trout/aosp_trout_x86_64.mk)
```

This is the most important line in the task.

It means:

```text
HyperNova Product
        │
        │ inherit
        ▼
Trout x86_64 Product
```

The final product starts from the Trout configuration and then adds or overrides HyperNova-specific configuration.

Mental model:

```text
Trout Base
│
├── AAOS configuration
├── Automotive packages
├── Guest-side virtualization configuration
├── HAL configuration
├── Properties
├── SELinux integration
├── Audio configuration
├── Vehicle HAL configuration
└── Other product configuration
        │
        ▼ inherit
HyperNova Cockpit
        │
        ├── Branding
        ├── Custom apps
        ├── Resource overlays
        ├── Custom services
        ├── Vehicle integration
        └── QNX integration
```

Important:

```text
inherit-product
≠ copy the Trout files
```

It combines product configuration during the Android build configuration process.

---

### `PRODUCT_NAME`

```makefile
PRODUCT_NAME := hypernova_cockpit_x86_64
```

This is the internal product identifier used by the Android build system.

```text
Internal product name:
hypernova_cockpit_x86_64
```

It is used in the lunch target:

```bash
lunch hypernova_cockpit_x86_64-trunk_staging-userdebug
```

---

### `PRODUCT_MODEL`

```makefile
PRODUCT_MODEL := HyperNova Cockpit
```

This sets the human-readable model identity.

```text
Model = HyperNova Cockpit
```

After a successful build and boot, we will inspect the generated runtime product properties with `adb shell getprop`.

---

### `PRODUCT_BRAND`

```makefile
PRODUCT_BRAND := HyperNova
```

Defines the product brand identity:

```text
Brand = HyperNova
```

---

### `PRODUCT_MANUFACTURER`

```makefile
PRODUCT_MANUFACTURER := HyperNova Team
```

Defines the manufacturer identity:

```text
Manufacturer = HyperNova Team
```

---

# Product Inheritance Flow

```text
lunch hypernova_cockpit_x86_64-trunk_staging-userdebug
                         │
                         ▼
               AndroidProducts.mk
                         │
                         ▼
             Find HyperNova product
                         │
                         ▼
        hypernova_cockpit_x86_64.mk
                         │
               ┌─────────┴─────────┐
               │                   │
               ▼                   ▼
         Inherit Trout       HyperNova identity
               │                   │
               └─────────┬─────────┘
                         ▼
               Final Product Config
                         │
                         ▼
                         m
                         │
                         ▼
                 Android Images
                         │
                         ▼
                    launch_cvd
                         │
                         ▼
              HyperNova-based AAOS Guest
```

---

# Commands

From the AOSP root:

```bash
mkdir -p device/hypernova/cockpit
```

Create the product registration file:

```bash
nano device/hypernova/cockpit/AndroidProducts.mk
```

Create the product definition file:

```bash
nano device/hypernova/cockpit/hypernova_cockpit_x86_64.mk
```

Reload the Android build environment:

```bash
source build/envsetup.sh
```

Select the new product:

```bash
lunch hypernova_cockpit_x86_64-trunk_staging-userdebug
```

Verify the selected target:

```bash
echo "$TARGET_PRODUCT"
echo "$TARGET_BUILD_VARIANT"
echo "$TARGET_ARCH"
```

Expected important values:

```text
TARGET_PRODUCT=hypernova_cockpit_x86_64
TARGET_BUILD_VARIANT=userdebug
TARGET_ARCH=x86_64
```

Do not start changing UI files until the custom product is recognized and the lunch step succeeds.

---

# What We Changed vs. What We Did Not Change

## Changed

```text
✅ Added a new product registration
✅ Added a new product definition
✅ Inherited Trout x86_64
✅ Added HyperNova product identity
```

## Not Changed Yet

```text
❌ Android Framework source
❌ AAOS Launcher
❌ UI layout
❌ Boot animation
❌ Wallpaper
❌ System applications
❌ VHAL implementation
❌ QNX communication
```

This first task only creates the customization foundation.

---

# Key Idea

```text
Do not edit Trout for every OEM customization.

Use Trout as the base.
        │
        ▼
Create a separate product layer.
        │
        ▼
Add HyperNova customization on top.
```

Current architecture:

```text
AOSP
  │
  ▼
AAOS
  │
  ▼
Trout x86_64
  │
  │ inherited by
  ▼
HyperNova Cockpit x86_64
```

Future direction:

```text
HyperNova Cockpit Product
│
├── Branding
├── RRO customization
├── System apps
├── Native services
├── Binder/AIDL services
├── SELinux policy
├── Vehicle HAL integration
└── QNX communication layer
```

---

# Quick Questions & Answers

## Q1. What is the purpose of `AndroidProducts.mk`?

It registers product definition files and exposes supported lunch choices to the Android build system.

---

## Q2. What is the purpose of `hypernova_cockpit_x86_64.mk`?

It defines the HyperNova product configuration: its base product and its own identity/customization settings.

---

## Q3. Why do we inherit Trout?

Because Trout already provides the AAOS guest-oriented base we are currently using. Our product can reuse that base and add HyperNova-specific changes on top.

---

## Q4. Does `inherit-product` copy Trout files into our folder?

No. It combines product configuration during the build configuration process.

---

## Q5. Did we create a new Android OS from scratch?

No. We created a new Android product configuration that inherits the Trout product.

---

## Q6. Is this already a visual customization?

Not yet. This task creates the product layer that later customizations will belong to.

---

## Q7. What is the next practical step?

Build and boot the HyperNova product, then trace one product identity value from:

```text
Product Makefile
        ↓
Android Build System
        ↓
Generated image/property
        ↓
Runtime Android Guest
        ↓
adb shell getprop
```

That will be the first full-stack customization trace.
