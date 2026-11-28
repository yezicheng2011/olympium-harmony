# Third-Party Notices — Olympium for OpenHarmony / HarmonyOS

## First-Party Code
All first-party ArkTS source code, Stage Model manifests, and packaging scripts in this repository are licensed under **Apache License, Version 2.0** ([LICENSE](LICENSE), [NOTICE](NOTICE)).

## Third-Party Frameworks & Optional Container Runtimes

| Component | Role on OpenHarmony / HarmonyOS | License | Distribution / Link Model |
| :--- | :--- | :--- | :--- |
| **OpenHarmony Stage Model / ArkUI / ArkTS SDK** (`@ohos.*`) | Native UI, Ability lifecycle, file picker, device info | **Apache-2.0** (OpenHarmony) | Host OpenHarmony / HarmonyOS system framework |
| **Hvigor / ohpm** | Build & `.hap`/`.app` packaging toolchain | **Apache-2.0** | Build-time tool; not bundled in app |
| **OpenHarmony / Linux Kernel** | Host OS kernel | **GPL-2.0-only** (Linux kernel) / **BSD-3-Clause** (LiteOS) | Host OS kernel; not modified or redistributed |
| **Android `adb` & `scrcpy`** (optional bridge) | Slim Android `.apk` compatibility & clipboard sync bridge | **Apache-2.0** | Separate bridge process |
| **microG Services Core (`GmsCore`)** | Open-source GMS APIs for Android apps (no proprietary Play Store bundled) | **Apache-2.0** | Separate APK in Android bridge |
| **QEMU** (`qemu-user-static`, optional container) | Cross-arch `x86`/`x86_64`/`arm32`/`arm64` execution | **GPL-2.0-only** | Separate executable in optional container |
| **Wine** (optional container) | Automatic Windows `.exe`/`.msi` execution | **LGPL-2.1-or-later** | Separate executable in optional container |
| **Box64 / Box86** (optional container) | x86/x86_64 translation on ARM hosts | **MIT** | Separate executable in optional container |
| **Darling** (optional container) | macOS Intel / Universal2 / ARM64 bridge | **GPL-3.0-only** (+ **APSL-2.0** submodules) | Separate executable in optional container |

> **Compliance Note**: The compiled `.hap`/`.app` contains only Apache-2.0 first-party ArkTS code and calls host `@ohos.*` APIs. Optional GPL/LGPL container runtimes remain separate with their own upstream license notices.
