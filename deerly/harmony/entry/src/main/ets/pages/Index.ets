/*
 * 鹿了吗 · HarmonyOS 版
 * 整个应用只有一屏：本地 rawfile 里的网页前端 + 暴露给页面的 window.DeerBridge 桥。
 * 桥的方法名、签名与 Android 端 MainActivity.Bridge 保持一致，
 * 所以 deerly/web 下的同一套 index.html / style.css / app.js 可以直接跑在两端。
 */
import { webview } from '@kit.ArkWeb';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { UIContext } from '@kit.ArkUI';
import { util } from '@kit.ArkTS';
import { fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { vibrator } from '@kit.SensorServiceKit';

const DOMAIN = 0x0000;
const TAG = 'DeerlyIndex';

/** 与 Android 端一致的 JS 接口：window.DeerBridge.{vibrate, toast, saveImage} */
class DeerBridge {
  private ctx: common.UIAbilityContext | undefined = undefined;
  private ui: UIContext | undefined = undefined;
  private controller: webview.WebviewController | undefined = undefined;

  /** 页面创建时注入 Ability 上下文与 UIContext（系统 toast 需要） */
  init(ctx: common.UIAbilityContext, ui: UIContext): void {
    this.ctx = ctx;
    this.ui = ui;
  }

  attach(controller: webview.WebviewController): void {
    this.controller = controller;
  }

  /** 轻震动：时长夹在 5–120ms（与 Android 端一致），失败静默 */
  vibrate(ms: number): void {
    try {
      const dur: number = Math.max(5, Math.min(Number(ms) || 20, 120));
      vibrator.startVibration({ type: 'time', duration: dur }, { usage: 'touch' }).catch((err: BusinessError) => {
        hilog.warn(DOMAIN, TAG, 'vibrate failed: %{public}s', JSON.stringify(err));
      });
    } catch (err) {
      hilog.warn(DOMAIN, TAG, 'vibrate failed: %{public}s', JSON.stringify(err));
    }
  }

  /** 系统 toast（页面自己有应用内 toast，这里保留与 Android 同名的接口） */
  toast(msg: string): void {
    this.fallbackToast(String(msg));
  }

  /**
   * 保存登机牌 PNG 到系统相册。
   * 与 Android 端的同步方法一样立刻返回一句提示；真正的写入是异步的，
   * 完成后通过页面里的 window.__deerToast 再提示一次（页面不在时退回系统 toast）。
   */
  saveImage(b64: string, name: string): string {
    this.saveImageAsync(b64, name).catch(() => {
      // saveImageAsync 内部已处理异常并提示，这里只兜底，避免未捕获的 Promise
    });
    return '正在保存登机牌…';
  }

  private async saveImageAsync(b64: string, name: string): Promise<void> {
    const ctx = this.ctx;
    if (!ctx) {
      return;
    }
    let tmpPath = '';
    try {
      const helper = new util.Base64Helper();
      const bytes: Uint8Array = helper.decodeSync(String(b64));
      if (!bytes || bytes.byteLength === 0) {
        this.notify('保存失败：图片数据为空');
        return;
      }
      // 文件名只保留安全字符；缺省或没有 .png 后缀时补齐
      let fileName: string = String(name || '').replace(/[^A-Za-z0-9._-]/g, '');
      if (fileName === '') {
        fileName = 'deerly-' + Date.now() + '.png';
      }
      if (!/\.png$/i.test(fileName)) {
        fileName += '.png';
      }
      // 1) 先写到应用缓存目录（沙箱内，无需任何权限）
      const dir: string = ctx.cacheDir + '/pass';
      if (!fs.accessSync(dir)) {
        fs.mkdirSync(dir, true);
      }
      tmpPath = dir + '/' + fileName;
      const out: fs.File = fs.openSync(tmpPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
      try {
        fs.writeSync(out.fd, bytes.buffer as ArrayBuffer);
      } finally {
        fs.closeSync(out);
      }

      // 2) 弹系统确认框（不需要申请相册写权限），用户同意后返回可写入的相册 URI
      const photo: photoAccessHelper.PhotoAccessHelper = photoAccessHelper.getPhotoAccessHelper(ctx);
      const title: string = fileName.replace(/\.png$/i, '');
      const config: photoAccessHelper.PhotoCreationConfig = {
        title: title,
        fileNameExtension: 'png',
        photoType: photoAccessHelper.PhotoType.IMAGE
      };
      const uris: Array<string> = await photo.showAssetsCreationDialog([fileUri.getUriFromPath(tmpPath)], [config]);
      if (!uris || uris.length === 0) {
        this.notify('已取消保存');
        return;
      }

      // 3) 写入相册
      const dest: fs.File = fs.openSync(uris[0], fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
      try {
        fs.writeSync(dest.fd, bytes.buffer as ArrayBuffer);
      } finally {
        fs.closeSync(dest);
      }
      this.notify('已保存到相册');
    } catch (err) {
      const e = err as BusinessError;
      hilog.error(DOMAIN, TAG, 'saveImage failed: %{public}s', JSON.stringify(err));
      const detail: string = e && e.message ? e.message : '未知错误';
      this.notify('保存失败：' + detail);
    } finally {
      if (tmpPath !== '') {
        try {
          fs.unlinkSync(tmpPath);
        } catch (err) {
          // 临时文件清理失败不影响保存结果
        }
      }
    }
  }

  /** 把结果送回页面里的 toast；页面不在时退回系统 toast */
  private notify(msg: string): void {
    const js: string = '(function(){if(window.__deerToast){window.__deerToast(' + JSON.stringify(msg) +
      ');return "ok";}return "";})()';
    const controller = this.controller;
    if (controller) {
      try {
        controller.runJavaScript(js).then((res: string) => {
          if (!res) {
            this.fallbackToast(msg);
          }
        }).catch((err: BusinessError) => {
          this.fallbackToast(msg);
        });
        return;
      } catch (err) {
        hilog.warn(DOMAIN, TAG, 'notify via page failed: %{public}s', JSON.stringify(err));
      }
    }
    this.fallbackToast(msg);
  }

  private fallbackToast(msg: string): void {
    const ui = this.ui;
    if (!ui) {
      return;
    }
    try {
      ui.getPromptAction().showToast({ message: msg, duration: 2000 });
    } catch (err) {
      hilog.warn(DOMAIN, TAG, 'fallbackToast failed: %{public}s', JSON.stringify(err));
    }
  }
}

@Entry
@Component
struct Index {
  private controller: webview.WebviewController = new webview.WebviewController();
  private bridge: DeerBridge = new DeerBridge();
  private ctx: common.UIAbilityContext | undefined = undefined;
  /** 防止返回键连按触发多次退出 */
  private backing: boolean = false;

  aboutToAppear(): void {
    const ui: UIContext = this.getUIContext();
    const host: common.Context | undefined = ui.getHostContext();
    if (host) {
      this.ctx = host as common.UIAbilityContext;
      this.bridge.init(this.ctx, ui);
    }
  }

  /**
   * 返回键先交给页面：先关弹层，其次回到首页 tab，都没处理才退出。
   * 页面逻辑与 Android 端共用同一个 window.__onBack()。
   */
  onBackPress(): boolean {
    this.handleBack();
    return true;
  }

  private handleBack(): void {
    if (this.backing) {
      return;
    }
    this.backing = true;
    const js: string =
      "(function(){try{return (window.__onBack&&window.__onBack())||'exit'}catch(e){return 'exit'}})()";
    try {
      this.controller.runJavaScript(js).then((res: string) => {
        this.backing = false;
        if (!res || res.indexOf('exit') >= 0) {
          this.exitApp();
        }
      }).catch((err: BusinessError) => {
        hilog.warn(DOMAIN, TAG, 'back js failed: %{public}s', JSON.stringify(err));
        this.backing = false;
        this.exitApp();
      });
    } catch (err) {
      hilog.warn(DOMAIN, TAG, 'back failed: %{public}s', JSON.stringify(err));
      this.backing = false;
      this.exitApp();
    }
  }

  private exitApp(): void {
    try {
      const ctx = this.ctx;
      if (ctx) {
        ctx.terminateSelf();
      }
    } catch (err) {
      hilog.warn(DOMAIN, TAG, 'terminateSelf failed: %{public}s', JSON.stringify(err));
    }
  }

  build() {
    Stack() {
      Web({ src: $rawfile('index.html'), controller: this.controller })
        .width('100%')
        .height('100%')
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .databaseAccess(false)
        .fileAccess(true)
        .imageAccess(true)
        .zoomAccess(false)
        .darkMode(WebDarkMode.Off)
        .forceDarkAccess(false)
        .multiWindowAccess(false)
        .overScrollMode(OverScrollMode.NEVER)
        .javaScriptProxy({
          object: this.bridge,
          name: 'DeerBridge',
          methodList: ['vibrate', 'toast', 'saveImage'],
          controller: this.controller
        })
        .onControllerAttached(() => {
          this.bridge.attach(this.controller);
        })
        .onRenderExited((event: OnRenderExitedEvent) => {
          // 渲染进程被系统回收后自动重载，恢复页面
          hilog.warn(DOMAIN, TAG, 'render exited: %{public}s', JSON.stringify(event));
          try {
            this.controller.refresh();
          } catch (err) {
            hilog.warn(DOMAIN, TAG, 'refresh failed: %{public}s', JSON.stringify(err));
          }
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#000000')
  }
}
