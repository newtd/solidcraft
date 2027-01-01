import { webview } from '@kit.ArkWeb';
import { resourceManager } from '@kit.LocalizationKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DESKTOP_UA =
  'Mozilla/5.0 (X11; Linux aarch64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36';

// 离线包的自造域名：所有请求由 onInterceptRequest 用 rawfile/web 下的文件响应。
// 不能直接用 $rawfile 的原因：resource:// 下 ES module / fetch(wasm) 会被拦截失败。
const LOCAL_ORIGIN = 'https://solidcraft.local/';

@Entry
@Component
struct Index {
  controller: webview.WebviewController = new webview.WebviewController();

  private mimeOf(rel: string): string {
    const p = rel.toLowerCase();
    if (p.endsWith('.html')) return 'text/html';
    if (p.endsWith('.js')) return 'text/javascript';
    if (p.endsWith('.css')) return 'text/css';
    if (p.endsWith('.wasm')) return 'application/wasm';
    if (p.endsWith('.json')) return 'application/json';
    if (p.endsWith('.png')) return 'image/png';
    if (p.endsWith('.svg')) return 'image/svg+xml';
    if (p.endsWith('.otf')) return 'font/otf';
    if (p.endsWith('.ttf')) return 'font/ttf';
    if (p.endsWith('.woff2')) return 'font/woff2';
    if (p.endsWith('.txt') || p.endsWith('.md')) return 'text/plain';
    return 'application/octet-stream';
  }

  private localResponse(url: string): WebResourceResponse | null {
    if (!url.startsWith(LOCAL_ORIGIN)) {
      return null;
    }
    let rel = url.substring(LOCAL_ORIGIN.length);
    const q = rel.indexOf('?');
    if (q >= 0) {
      rel = rel.substring(0, q);
    }
    const h = rel.indexOf('#');
    if (h >= 0) {
      rel = rel.substring(0, h);
    }
    if (rel === '') {
      rel = 'index.html';
    }
    try {
      rel = decodeURIComponent(rel);
    } catch (e) {
      // keep raw
    }
    let data: Uint8Array;
    try {
      data = getContext(this).resourceManager.getRawFileContentSync('web/' + rel);
    } catch (e) {
      hilog.error(0x0000, 'SolidCraft', 'miss %{public}s', rel);
      return null;
    }
    const resp = new WebResourceResponse();
    resp.setResponseData(data.buffer as ArrayBuffer);
    resp.setResponseMimeType(this.mimeOf(rel));
    resp.setResponseEncoding('utf-8');
    resp.setResponseCode(200);
    resp.setReasonMessage('OK');
    return resp;
  }

  build() {
    Column() {
      Web({ src: LOCAL_ORIGIN + 'index.html', controller: this.controller })
        .width('100%')
        .height('100%')
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .fileAccess(true)
        .imageAccess(true)
        .onlineImageAccess(true)
        .databaseAccess(true)
        .mixedMode(MixedMode.All)
        .onInterceptRequest((event) => {
          if (!event) {
            return null;
          }
          return this.localResponse(event.request.getRequestUrl());
        })
        .onControllerAttached(() => {
          try {
            this.controller.setCustomUserAgent(DESKTOP_UA);
          } catch (e) {
            hilog.error(0x0000, 'SolidCraft', 'set UA failed: %{public}s', JSON.stringify(e));
          }
        })
        .onPageEnd((event) => {
          hilog.info(0x0000, 'SolidCraft', 'page end: %{public}s', event.url);
        })
        .onErrorReceive((event) => {
          hilog.error(0x0000, 'SolidCraft', 'load error: %{public}s',
            event.error.getErrorInfo());
        })
    }
    .width('100%')
    .height('100%')
  }
}
