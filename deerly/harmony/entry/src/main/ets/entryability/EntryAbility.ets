import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { setPendingOpenRecord } from '../common/Data';

const DOMAIN = 0x0000;
const TAG = 'DeerlyAbility';

function markOpenRecord(want: Want): void {
  try {
    const p = want.parameters as Record<string, Object>;
    if (p && p['openRecord'] !== undefined && String(p['openRecord']) === '1') {
      setPendingOpenRecord(true);
    }
  } catch (err) {
  }
}

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    markOpenRecord(want);
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    markOpenRecord(want);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'loadContent failed: %{public}s', JSON.stringify(err));
        return;
      }
      try {
        const win = windowStage.getMainWindowSync();
        // 上下沉浸：内容全屏铺到状态栏/导航栏后面，透明系统栏，安全区由页面内自己让出。
        win.setWindowLayoutFullScreen(true).catch((err: Error) => {
          hilog.error(DOMAIN, TAG, 'setWindowLayoutFullScreen failed: %{public}s', JSON.stringify(err));
        });
        win.setWindowSystemBarProperties({
          statusBarColor: '#00000000',
          statusBarContentColor: '#FFFFFF',
          navigationBarColor: '#00000000',
          navigationBarContentColor: '#FFFFFF'
        });
      } catch (e) {
        hilog.error(DOMAIN, TAG, 'setWindowSystemBarProperties failed: %{public}s', JSON.stringify(e));
      }
    });
  }
}
