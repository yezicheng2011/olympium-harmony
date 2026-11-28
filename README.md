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

## 已知安全风险与残余限制

```text
====================================================================
Olympium for OpenHarmony / HarmonyOS — 已知安全风险与残余限制
(KNOWN_VULNERABILITIES.txt)
====================================================================

一、已在本次审计中直接修复的代码漏洞
--------------------------------------------------------------------
1. [已修复] URI 畸形输入与路径穿越校验 (CWE-22 / CWE-20):
   - harmony/entry/src/main/ets/runtime/CompatDispatcher.ets 新增对空 URI、
     NUL 字节以及 ".." 路径穿越段的严格阻断，防止恶意 Want URI 探测任意路径。

二、无法单靠本项目代码根除的已知风险
--------------------------------------------------------------------
1. [高] 鸿蒙系统级安装权限与签名限制 (HarmonyOS NEXT / OpenHarmony)
   - 风险与限制：商用 HarmonyOS NEXT 严格要求应用经过华为应用市场/企业签名与
     ACL 授权；任意第三方 .hap/.apk 的静默安装与未签名二进制执行在非开发者模式
     设备上受系统内核/HAP 沙箱拦截。
   - 无法根除原因：属于 OpenHarmony/HarmonyOS 操作系统安全沙箱强制策略。
   - 缓解建议：在 OpenHarmony 开源设备或已开启开发者模式/企业签名的设备上部署。

2. [中] 跨生态容器 (Android / Wine / Linux / Darling) 依赖外部或系统级桥接
   - 风险：普通用户态 ArkTS 应用沙箱无法直接调用 Linux binfmt_misc 或 KVM，
     跨生态运行需通过 HDC / 外部容器服务桥接，桥接通道若暴露在公网存在风险。
   - 缓解建议：桥接服务仅监听本机回环地址，不对外网开放。

3. [中] 剪贴板跨生态同步隐私风险
   - 风险：将 @ohos.pasteboard 文本同步至 Android/Wine/Linux 桥接层时，可能
     暴露复制的敏感信息。
   - 缓解建议：复制敏感凭据时关闭剪贴板共享。
```
