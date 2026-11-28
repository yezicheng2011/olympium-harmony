# Olympium for OpenHarmony / HarmonyOS (多 ABI HAP / APP)

本目录为 **Olympium for OpenHarmony / HarmonyOS** 独立发布包，基于 Stage Model (ArkTS, API 12+) 构建，支持 `arm64-v8a`、`armeabi-v7a`、`x86_64` 多 ABI 及手机/平板/2in1 设备形态。

## 目录内容

- `harmony/`：完整 ArkTS Stage Model 工程、Hvigor 打包脚本、统一金色龙图标及 `LICENSE` / `NOTICE` / `THIRD_PARTY_NOTICES.md`
- `BUILD.txt`：DevEco CLI / Hvigor 打包与 HDC 安装命令手册

## 核心能力

1. **鸿蒙原生点按安装体验**：通过 `ohos.want.action.viewData` 文件协议接收 `.hap`/`.apk`/`.exe`/`.msi`/`.deb`/`.rpm`/`.dmg`/`.pkg`；`.hap` 走原生鸿蒙安装，其余跨平台与跨架构（x86/x86_64/ARM32/ARM64）格式通过精简 Android/Wine+Box64/QEMU/Darling 桥接分发。
2. **互联互通 + 开源 microG**：支持 `@ohos.pasteboard` 双向共享剪切板、跨平台小组件桥接、开源 microG 核心支持（Apache-2.0，不含闭源 Play 商店）及原生 ArkUI 开关控制显示/隐藏 Google Play 手动安装指南。
3. **开源许可**：第一方代码采用 **Apache License 2.0**；第三方组件均保留原许可证（详见 `harmony/THIRD_PARTY_NOTICES.md`）。

## 使用方法

本目录已包含源码，请按同级目录的 `BUILD.txt` 执行打包与 HDC 安装。
