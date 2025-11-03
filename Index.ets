import cordova from "libcordova.so"
import { ArkTsAttribute } from './src/main/ets/components/PluginGlobal';
import { UIAbility, Want } from "@kit.AbilityKit";

export { MainPageCycle } from './src/main/ets/components/MainPage'
export { MainPageOnBackPress } from './src/main/ets/components/MainPage'
export { MainPage } from './src/main/ets/components/MainPage'

export { CordovaPlugin, CordovaInterface,CallbackContext,CordovaWebView,PluginEntry,MessageStatus, PluginResult } from './src/main/ets/components/CordovaPlugin'

export function RegisterCustomSchemes(customSchemes:string) {
  cordova.RegisterCustomSchemes(customSchemes);
}

/**
 * @brief 页面显示事件，通过cordova的多有webview，鸿蒙系统限制只能在mainPage的父组件中调用
 */
export function pageShowEvent() {
  let result: ArkTsAttribute = {content:"resume", result:[]};
  cordova.onArkTsResult(JSON.stringify(result), "CoreHarmony", "");
}

/**
 * @brief 页面进入后台，通过cordova的多有webview，鸿蒙系统限制只能在mainPage的父组件中调用
 */
export function pageHideEvent() {
  let result: ArkTsAttribute = {content:"pendingPause", result:[]};
  cordova.onArkTsResult(JSON.stringify(result), "CoreHarmony", "");
}

/**
 * @brief 点击返回，通过cordova的多有webview，鸿蒙系统限制只能在mainPage的父组件中调用
 */
export function pageBackPress() {
  let result: ArkTsAttribute = {content:"overrideBackbutton", result:[]};
  cordova.onArkTsResult(JSON.stringify(result), "CoreHarmony", "");
}

export function postMessage(id:string, value:string) {
  let result: ArkTsAttribute = {content:"postMessage", result:[id, value]};
  cordova.onArkTsResult(JSON.stringify(result), "CoreHarmony", "");
}


export function SetResourceReplace(webTag:string, src:string, obj:string) {
  cordova.SetResourceReplace(webTag, src, obj);
}

export function SetCordovaProtocolUrl(url:string) {
  cordova.SetCordovaProtocolUrl(url);//多个url以”，“分隔，例如：baidu.com,bing.com
}

export function pagePushNotify(data:Record<string, Object>|undefined) {
  if(data) {
    if (data["ohos.aafwk.param.callerBundleName"] == "com.huawei.hms.pushservice") {
      let result: ArkTsAttribute = { content: "receiveMessage", result: ["notification", JSON.stringify(data)] };
      cordova.onArkTsResult(JSON.stringify(result), "HuaweiPushPlugin", "");
    }
  }
}

export function PluginRegisterHandle(ability:UIAbility, want:Want, module:string, functionName:string, args:string) {
  let m:string = "./src/main/ets/components/"+module;
  import(m).then((ns:ESObject) => {
    ns[functionName](ability, want, args);
  });
}