// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Olympium Contributors

import UIAbility from '@ohos.app.ability.UIAbility';
import Want from '@ohos.app.ability.Want';
import AbilityConstant from '@ohos.app.ability.AbilityConstant';
import window from '@ohos.window';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    if (want.uri && want.uri.length > 0) {
      AppStorage.setOrCreate<string>('incomingUri', want.uri);
    }
  }

  onNewWant(want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    if (want.uri && want.uri.length > 0) {
      AppStorage.setOrCreate<string>('incomingUri', want.uri);
    }
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        console.error('Olympium Harmony loadContent failed: %{public}s', JSON.stringify(err));
      }
    });
  }
}
