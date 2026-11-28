// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Olympium Contributors

import picker from '@ohos.file.picker';
import { CompatDispatcher, CompatReport } from '../runtime/CompatDispatcher';
import { InteropHub } from '../runtime/InteropHub';

@Entry
@Component
struct Index {
  @StorageLink('incomingUri') @Watch('onIncomingUriChange') incomingUri: string = '';
  @StorageLink('showGooglePlayGuide') showGooglePlayGuide: boolean = true;
  @StorageLink('sharedClipboardEnabled') sharedClipboardEnabled: boolean = true;
  @State lastReport: string = 'Ready. Tap any .hap / .apk / .exe / .msi / .deb / .rpm / .dmg / .pkg file to install natively.';

  aboutToAppear(): void {
    InteropHub.initDefaults();
    if (this.incomingUri && this.incomingUri.length > 0) {
      this.handleFile(this.incomingUri);
    }
  }

  onIncomingUriChange(): void {
    if (this.incomingUri && this.incomingUri.length > 0) {
      this.handleFile(this.incomingUri);
    }
  }

  private handleFile(uri: string): void {
    const report: CompatReport = CompatDispatcher.inspectAndDispatch(uri);
    this.lastReport =
      `File     : ${report.fileName}\n` +
      `Target   : ${report.targetOs} / ${report.arch} (${report.bits}-bit)\n` +
      `CrossArch: ${report.crossArch}\n` +
      `Plan     : ${report.plan}\n` +
      `Result   : ${report.result}`;
  }

  private async pickPackage(): Promise<void> {
    try {
      const docPicker = new picker.DocumentViewPicker();
      const opts = new picker.DocumentSelectOptions();
      opts.maxSelectNumber = 1;
      const uris = await docPicker.select(opts);
      if (uris && uris.length > 0) {
        this.handleFile(uris[0]);
      }
    } catch (err) {
      this.lastReport = `File picker cancelled or failed: ${JSON.stringify(err)}`;
    }
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
        Image($r('app.media.icon'))
          .width(96)
          .height(96)
          .borderRadius(20)

        Text(`Olympium for OpenHarmony (${CompatDispatcher.hostArch()})`)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)

        Text(
          '• OpenHarmony .hap : Native HarmonyOS installer\n' +
          '• Android .apk     : Slim bridge + open-source microG Core (Apache-2.0, no Play Store)\n' +
          '• Shared Clipboard : Bidirectional HarmonyOS <-> Android <-> Wine <-> Linux\n' +
          '• Widgets Bridge   : Cross-platform Form & Android AppWidget integration\n' +
          '• Windows .exe/.msi: Auto-Wine + Box64/QEMU (zero manual setup)\n' +
          '• Linux ELF/DEB/RPM: Cross-arch x86/x86_64/arm32/arm64 QEMU\n' +
          '• macOS .dmg/.pkg  : Darling GUI / ARM64 bridge'
        )
          .fontSize(14)
          .lineHeight(22)
          .width('100%')

        Row({ space: 12 }) {
          Button('Select & Install Package')
            .layoutWeight(1)
            .height(44)
            .onClick(() => {
              this.pickPackage();
            })

          Button('Sync Clipboard')
            .height(44)
            .onClick(async () => {
              this.lastReport = await InteropHub.syncSharedClipboard();
            })
        }
        .width('100%')

        Row() {
          Text('Show Google Play manual setup guide')
            .fontSize(14)
            .layoutWeight(1)
          Toggle({ type: ToggleType.Switch, isOn: this.showGooglePlayGuide })
            .onChange((isOn: boolean) => {
              this.showGooglePlayGuide = isOn;
            })
        }
        .width('100%')

        if (this.showGooglePlayGuide) {
          Text(InteropHub.googlePlayGuideText())
            .fontSize(12)
            .lineHeight(18)
            .padding(12)
            .backgroundColor('#232730')
            .fontColor('#D6DEEB')
            .borderRadius(10)
            .width('100%')
        }

        Text(this.lastReport)
          .fontSize(13)
          .fontFamily('monospace')
          .padding(14)
          .backgroundColor('#1C1F26')
          .fontColor('#E8ECF2')
          .borderRadius(12)
          .width('100%')
      }
      .padding(24)
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
  }
}
