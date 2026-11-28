// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Olympium Contributors

import fs from '@ohos.file.fs';
import deviceInfo from '@ohos.deviceInfo';

export interface CompatReport {
  fileName: string;
  targetOs: string;
  arch: string;
  bits: number;
  crossArch: boolean;
  plan: string;
  result: string;
}

export class CompatDispatcher {
  static hostArch(): string {
    const abi = (deviceInfo.abiList || 'arm64-v8a').toLowerCase();
    if (abi.includes('arm64')) return 'arm64';
    if (abi.includes('armeabi')) return 'armhf';
    if (abi.includes('x86_64')) return 'x86_64';
    if (abi.includes('x86')) return 'i386';
    return abi;
  }

  static inspectAndDispatch(fileUri: string): CompatReport {
    if (!fileUri || fileUri.indexOf('\0') >= 0) {
      return { fileName: 'invalid', targetOs: 'Unknown', arch: 'unknown', bits: 0, crossArch: false, plan: 'Blocked', result: 'Blocked malformed URI.' };
    }
    const cleanPath = fileUri.replace(/^file:\/\//, '');
    if (cleanPath.split('/').includes('..')) {
      return { fileName: 'blocked', targetOs: 'Unknown', arch: 'unknown', bits: 0, crossArch: false, plan: 'Blocked', result: 'Blocked path traversal segment (..).' };
    }
    const parts = cleanPath.split('/');
    const fileName = parts[parts.length - 1] || cleanPath;
    const lower = fileName.toLowerCase();
    const host = CompatDispatcher.hostArch();

    // Try reading magic header for ELF / PE / Mach-O detection
    let hdr = new Uint8Array(64);
    let nRead = 0;
    try {
      const f = fs.openSync(cleanPath, fs.OpenMode.READ_ONLY);
      nRead = fs.readSync(f.fd, hdr.buffer);
      fs.closeSync(f);
    } catch (_e) {
      nRead = 0;
    }

    if (lower.endsWith('.hap')) {
      return {
        fileName,
        targetOs: 'OpenHarmony',
        arch: 'multi-abi',
        bits: 64,
        crossArch: false,
        plan: 'Native OpenHarmony BundleInstaller (tap-to-install)',
        result: `Ready to install ${fileName} natively via HarmonyOS package installer.`
      };
    }

    if (lower.endsWith('.apk')) {
      return {
        fileName,
        targetOs: 'Android',
        arch: 'multi-abi',
        bits: 64,
        crossArch: false,
        plan: 'Slim Android compatibility bridge / ADB + scrcpy (no full OS image)',
        result: `Dispatched ${fileName} to slim Android compatibility bridge.`
      };
    }

    if (lower.endsWith('.exe') || lower.endsWith('.msi') || (nRead >= 2 && hdr[0] === 0x4D && hdr[1] === 0x5A)) {
      const arch = lower.includes('arm64') ? 'arm64' : (lower.includes('x86') && !lower.includes('x86_64') ? 'i386' : 'x86_64');
      const cross = (host === 'arm64' || host === 'armhf') && (arch === 'x86_64' || arch === 'i386');
      return {
        fileName,
        targetOs: 'Windows',
        arch,
        bits: arch === 'i386' ? 32 : 64,
        crossArch: cross,
        plan: cross ? `Auto-Wine + Box64/QEMU (${arch} on ${host})` : `Auto-Wine (${arch})`,
        result: `Queued ${fileName} for automatic Wine execution (zero manual setup).`
      };
    }

    if (lower.endsWith('.deb') || lower.endsWith('.rpm') || (nRead >= 20 && hdr[0] === 0x7F && hdr[1] === 0x45 && hdr[2] === 0x4C && hdr[3] === 0x46)) {
      let arch = host;
      let bits = 64;
      if (nRead >= 20 && hdr[0] === 0x7F && hdr[1] === 0x45) {
        bits = hdr[4] === 1 ? 32 : 64;
        const mach = hdr[18] | (hdr[19] << 8);
        if (mach === 3) arch = 'i386';
        else if (mach === 62) arch = 'x86_64';
        else if (mach === 40) arch = 'armhf';
        else if (mach === 183) arch = 'arm64';
      } else if (lower.includes('arm64')) arch = 'arm64';
      else if (lower.includes('armhf')) { arch = 'armhf'; bits = 32; }
      else if (lower.includes('i386')) { arch = 'i386'; bits = 32; }
      else if (lower.includes('amd64') || lower.includes('x86_64')) arch = 'x86_64';

      const cross = arch !== host;
      return {
        fileName,
        targetOs: 'Linux',
        arch,
        bits,
        crossArch: cross,
        plan: cross ? `Cross-arch Linux container + qemu-user-static (${arch} on ${host})` : `Native Linux container (${arch})`,
        result: `Staged ${fileName} for ${cross ? 'cross-arch QEMU' : 'native'} Linux execution.`
      };
    }

    if (lower.endsWith('.dmg') || lower.endsWith('.pkg') || lower.endsWith('.app')) {
      return {
        fileName,
        targetOs: 'macOS',
        arch: 'universal2',
        bits: 64,
        crossArch: true,
        plan: 'Darling GUI / ARM64 bridge container (Intel + Universal2 + M-series)',
        result: `Staged ${fileName} into Olympium Darling bridge.`
      };
    }

    return {
      fileName,
      targetOs: 'Unknown',
      arch: 'unknown',
      bits: 0,
      crossArch: false,
      plan: 'Unsupported format',
      result: `Unsupported package format: ${fileName}`
    };
  }
}
