package com.deerly.app;

import android.app.Activity;
import android.content.ComponentName;
import android.content.ContentValues;
import android.content.Context;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.content.Intent;
import android.graphics.Color;
import android.media.MediaScannerConnection;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Environment;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.os.VibratorManager;
import android.provider.MediaStore;
import android.util.Base64;
import android.view.View;
import android.view.Window;
import android.view.WindowInsets;
import android.view.WindowManager;
import android.webkit.JavascriptInterface;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Toast;

import java.io.File;
import java.io.FileOutputStream;
import java.io.OutputStream;

public class MainActivity extends Activity {

    private static final String BG = "#000000";
    private static final int REQ_FILE = 1001;
    private static final String[] SKIN_IDS = {"moss", "aurora", "tangyuan", "neon"};
    private static final String[] SKIN_ALIASES = {".LauncherMoss", ".LauncherAurora", ".LauncherTangyuan", ".LauncherNeon"};
    private String activeSkin = "";

    private WebView web;
    private GuardClient guard;
    private ValueCallback<Uri[]> filePathCallback;
    private String pendingWebSite;
    private long pendingWebAt;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        // 每次都让 Web 首次渲染时重新校验一次（组件开关持久化在系统里，进程重启不会丢）。
        activeSkin = "";
        applyImmersiveBars();

        web = new WebView(this);
        web.setBackgroundColor(Color.parseColor(BG));

        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(true);
        s.setAllowContentAccess(true);
        s.setAllowFileAccessFromFileURLs(false);
        s.setAllowUniversalAccessFromFileURLs(false);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setTextZoom(100);
        s.setSupportZoom(false);
        s.setBuiltInZoomControls(false);
        s.setDisplayZoomControls(false);
        s.setCacheMode(WebSettings.LOAD_NO_CACHE);
        s.setGeolocationEnabled(false);
        if (Build.VERSION.SDK_INT >= 26) {
            s.setSafeBrowsingEnabled(false);
        }

        web.setOverScrollMode(View.OVER_SCROLL_NEVER);
        web.setVerticalScrollBarEnabled(false);
        web.setHorizontalScrollBarEnabled(false);
        guard = new GuardClient(this);
        web.setWebViewClient(guard);
        web.setWebChromeClient(new PickChrome(this));
        web.addJavascriptInterface(new Bridge(this), "DeerBridge");

        setContentView(web);
        applyWindowInsets(web);
        web.loadUrl("file:///android_asset/index.html");
    }

    // 沉浸式（decorFitsSystemWindows=false）下系统不会自动缩小窗口：
    // 顶部按状态栏高度留白、底部取导航条与输入法的较大值，让 Web 的 100dvh / 弹层始终在系统栏与键盘之上。
    private void applyWindowInsets(final WebView view) {
        view.setOnApplyWindowInsetsListener((v, insets) -> {
            int top;
            int bottom;
            if (Build.VERSION.SDK_INT >= 30) {
                top = insets.getInsets(WindowInsets.Type.systemBars()).top;
                bottom = Math.max(insets.getInsets(WindowInsets.Type.systemBars()).bottom,
                        insets.getInsets(WindowInsets.Type.ime()).bottom);
            } else {
                int nav = insets.getStableInsetBottom();
                top = insets.getSystemWindowInsetTop();
                int ime = Math.max(0, insets.getSystemWindowInsetBottom() - nav);
                bottom = Math.max(nav, ime);
            }
            if (v.getPaddingTop() != top || v.getPaddingBottom() != bottom) {
                v.setPadding(0, top, 0, bottom);
            }
            return insets;
        });
        view.requestApplyInsets();
    }

    private void applyImmersiveBars() {
        Window w = getWindow();
        w.addFlags(WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS);
        w.clearFlags(WindowManager.LayoutParams.FLAG_TRANSLUCENT_STATUS
                | WindowManager.LayoutParams.FLAG_TRANSLUCENT_NAVIGATION);
        w.setStatusBarColor(Color.TRANSPARENT);
        w.setNavigationBarColor(Color.TRANSPARENT);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            w.setDecorFitsSystemWindows(false);
        } else {
            View decor = w.getDecorView();
            decor.setSystemUiVisibility(
                    View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                            | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                            | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
        }
    }

    // 按当前涂装切换桌面图标（activity-alias + enabled state），切换主题时由 Web 侧立即调用。
    void setSkinIcon(String raw) {
        String skin = "moss";
        if (raw != null) {
            String v = raw.trim().toLowerCase();
            for (String id : SKIN_IDS) {
                if (id.equals(v)) {
                    skin = id;
                    break;
                }
            }
        }
        if (skin.equals(activeSkin)) {
            return;
        }
        int target = 0;
        for (int i = 0; i < SKIN_IDS.length; i++) {
            if (SKIN_IDS[i].equals(skin)) {
                target = i;
                break;
            }
        }
        PackageManager pm = getPackageManager();
        // 先启用目标别名再停用其余，避免桌面上出现短暂“没有入口”的空档。
        setAliasEnabled(pm, target, true);
        for (int i = 0; i < SKIN_IDS.length; i++) {
            if (i != target) {
                setAliasEnabled(pm, i, false);
            }
        }
        activeSkin = skin;
        try {
            getSharedPreferences("deerly", MODE_PRIVATE).edit().putString("skin", skin).apply();
        } catch (Exception ignored) {
        }
    }

    private void setAliasEnabled(PackageManager pm, int index, boolean enable) {
        ComponentName cn = new ComponentName(getPackageName(), getPackageName() + SKIN_ALIASES[index]);
        try {
            int cur = pm.getComponentEnabledSetting(cn);
            // 未显式设置过时取 Manifest 默认值：苔藓号默认启用，其余默认停用。
            boolean isOn = cur == PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                    || (cur == PackageManager.COMPONENT_ENABLED_STATE_DEFAULT && index == 0);
            if (isOn == enable) {
                return;
            }
            pm.setComponentEnabledSetting(cn,
                    enable ? PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                            : PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                    PackageManager.DONT_KILL_APP);
        } catch (Exception ignored) {
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode == REQ_FILE) {
            if (filePathCallback != null) {
                Uri[] result = null;
                if (resultCode == RESULT_OK && data != null) {
                    result = WebChromeClient.FileChooserParams.parseResult(resultCode, data);
                }
                filePathCallback.onReceiveValue(result);
                filePathCallback = null;
            }
            return;
        }
        super.onActivityResult(requestCode, resultCode, data);
    }

    @Override
    protected void onResume() {
        super.onResume();
        final String site = pendingWebSite;
        final long at = pendingWebAt;
        if (site != null && at > 0 && web != null) {
            pendingWebSite = null;
            pendingWebAt = 0;
            long ms = Math.max(0, System.currentTimeMillis() - at);
            String js = "(function(){try{if(window.__deerlyReturnFromWeb)window.__deerlyReturnFromWeb("
                    + jsStr(site) + "," + ms + ");}catch(e){}})()";
            web.evaluateJavascript(js, null);
        }
    }

    void noteExternalWeb(String url) {
        try {
            Uri u = Uri.parse(url);
            String host = u.getHost();
            pendingWebSite = host == null ? "" : host;
            pendingWebAt = System.currentTimeMillis();
        } catch (Exception ignored) {
        }
    }

    private static String jsStr(String s) {
        if (s == null) {
            return "''";
        }
        return "'" + s.replace("\\", "\\\\").replace("'", "\\'").replace("\n", "").replace("\r", "") + "'";
    }

    @Override
    public void onBackPressed() {
        if (guard != null && guard.inAppWeb && web.canGoBack()) {
            web.goBack();
            return;
        }
        web.evaluateJavascript(
            "(function(){try{return (window.__onBack&&window.__onBack())||'exit'}catch(e){return 'exit'}})()",
            value -> {
                if (value != null && value.contains("exit")) {
                    finish();
                }
            });
    }

    @Override
    protected void onDestroy() {
        if (web != null) {
            web.removeJavascriptInterface("DeerBridge");
        }
        super.onDestroy();
    }

    void showToast(final String msg) {
        runOnUiThread(() -> Toast.makeText(MainActivity.this, msg, Toast.LENGTH_SHORT).show());
    }

    boolean openFileChooser(ValueCallback<Uri[]> callback, WebChromeClient.FileChooserParams params) {
        if (filePathCallback != null) {
            filePathCallback.onReceiveValue(null);
        }
        filePathCallback = callback;
        try {
            Intent intent = params.createIntent();
            intent.addCategory(Intent.CATEGORY_OPENABLE);
            startActivityForResult(intent, REQ_FILE);
            return true;
        } catch (Exception e) {
            filePathCallback = null;
            return false;
        }
    }

    private static class PickChrome extends WebChromeClient {
        private final MainActivity act;

        PickChrome(MainActivity act) {
            this.act = act;
        }

        @Override
        public boolean onShowFileChooser(WebView view, ValueCallback<Uri[]> callback, FileChooserParams params) {
            return act.openFileChooser(callback, params);
        }
    }

    private static class GuardClient extends WebViewClient {
        private final MainActivity act;
        boolean inAppWeb = false;

        GuardClient(MainActivity act) {
            this.act = act;
        }

        @Override
        public boolean shouldOverrideUrlLoading(WebView view, String url) {
            if (url != null && (url.startsWith("https://") || url.startsWith("http://"))) {
                if (inAppWeb) {
                    return false;
                }
                try {
                    Intent intent = new Intent(Intent.ACTION_VIEW, Uri.parse(url));
                    intent.addCategory(Intent.CATEGORY_BROWSABLE);
                    view.getContext().startActivity(intent);
                    act.noteExternalWeb(url);
                    return true;
                } catch (Exception ignored) {
                    // 设备没有可用浏览器时，退回应用内 WebView 打开，避免出现「打不开」。
                    inAppWeb = true;
                    view.loadUrl(url);
                    return true;
                }
            }
            return !(url != null && url.startsWith("file:///android_asset/"));
        }

        @Override
        public void onPageFinished(WebView view, String url) {
            super.onPageFinished(view, url);
            if (url != null && url.startsWith("file:///android_asset/")) {
                inAppWeb = false;
            }
        }
    }

    private static class Bridge {

        private final MainActivity act;

        Bridge(MainActivity act) {
            this.act = act;
        }

        @JavascriptInterface
        public void vibrate(int ms) {
            try {
                int dur = Math.max(5, Math.min(ms, 120));
                Vibrator vb;
                if (Build.VERSION.SDK_INT >= 31) {
                    VibratorManager vm = (VibratorManager) act.getSystemService(Context.VIBRATOR_MANAGER_SERVICE);
                    vb = vm != null ? vm.getDefaultVibrator() : null;
                } else {
                    vb = (Vibrator) act.getSystemService(Context.VIBRATOR_SERVICE);
                }
                if (vb == null || !vb.hasVibrator()) return;
                if (Build.VERSION.SDK_INT >= 26) {
                    vb.vibrate(VibrationEffect.createOneShot(dur, VibrationEffect.DEFAULT_AMPLITUDE));
                } else {
                    vb.vibrate(dur);
                }
            } catch (Exception ignored) {
            }
        }

        @JavascriptInterface
        public void toast(String msg) {
            act.showToast(msg);
        }

        @JavascriptInterface
        public void setSkin(String skin) {
            act.runOnUiThread(() -> act.setSkinIcon(skin));
        }

        @JavascriptInterface
        public String saveImage(String b64, String name) {
            try {
                byte[] data = Base64.decode(b64, Base64.DEFAULT);
                if (Build.VERSION.SDK_INT >= 29) {
                    ContentValues cv = new ContentValues();
                    cv.put(MediaStore.Images.Media.DISPLAY_NAME, name);
                    cv.put(MediaStore.Images.Media.MIME_TYPE, "image/png");
                    cv.put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/Deerly");
                    cv.put(MediaStore.Images.Media.IS_PENDING, 1);
                    Uri uri = act.getContentResolver().insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, cv);
                    if (uri == null) {
                        act.showToast("保存失败：无法写入相册");
                        return "保存失败：无法写入相册";
                    }
                    OutputStream os = act.getContentResolver().openOutputStream(uri);
                    if (os == null) {
                        act.showToast("保存失败：无法写入相册");
                        return "保存失败：无法写入相册";
                    }
                    os.write(data);
                    os.flush();
                    os.close();
                    cv.clear();
                    cv.put(MediaStore.Images.Media.IS_PENDING, 0);
                    act.getContentResolver().update(uri, cv, null, null);
                    act.showToast("已保存到相册 · Pictures/Deerly");
                    return "已保存到相册 · Pictures/Deerly";
                } else {
                    File dir = new File(act.getExternalFilesDir(Environment.DIRECTORY_PICTURES), "Deerly");
                    if (!dir.exists() && !dir.mkdirs()) {
                        act.showToast("保存失败：无法创建目录");
                        return "保存失败：无法创建目录";
                    }
                    File f = new File(dir, name);
                    FileOutputStream fos = new FileOutputStream(f);
                    fos.write(data);
                    fos.flush();
                    fos.close();
                    MediaScannerConnection.scanFile(act, new String[]{f.getAbsolutePath()}, new String[]{"image/png"}, null);
                    act.showToast("已保存到 " + f.getAbsolutePath());
                    return "已保存到 " + f.getAbsolutePath();
                }
            } catch (Exception e) {
                act.showToast("保存失败：" + e.getMessage());
                return "保存失败：" + e.getMessage();
            }
        }
    }
}
