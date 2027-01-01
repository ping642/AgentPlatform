import { webview } from '@kit.ArkWeb';

@Entry
@Component
struct Index {
  controller: webview.WebviewController = new webview.WebviewController();

  build() {
    Column() {
      Web({ src: $rawfile('index.html'), controller: this.controller })
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .fileAccess(true)
        .databaseAccess(true)
        .mixedMode(MixedContentMode.AlwaysAllow)
        .onlineImageAccess(true)
        .zoomAccess(false)
        .width('100%')
        .height('100%')
        .backgroundColor('#f4f7fc')
        .onControllerAttached(() => {
          // 加标识 UA，前端 isShell 识别鸿蒙壳，跳过 SW 注册并要求手动填服务器地址
          try {
            const ua = this.controller.getUserAgent();
            this.controller.setCustomUserAgent(ua + ' AgentPlatformHarmony/1.0.4');
          } catch (e) {
            // 忽略 UA 设置失败
          }
        })
        .onConsole((event) => {
          console.info('ArkWeb console: ' + (event ? event.message : ''));
          return true;
        })
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
