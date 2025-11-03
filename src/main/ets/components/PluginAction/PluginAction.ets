/*
 * Copyright (c) 2025 Huawei Device, Inc. Ltd. and <马弓手>.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import { CordovaInterface } from '../CordovaInterface';
import { CallbackContext, CordovaPlugin, PluginEntry } from '../CordovaPlugin';
import { CordovaWebView } from '../CordovaWebView';
import { cordovaInterfaceGlobe, cordovaPlugsGlobe,
  cordovaWebIdToWebviewGlobe,
  cordovaWebTagToObjectGlobe,
  cordovaWebViewGlobe,
  NativeAttribute} from '../PluginGlobal';
import { HashMap } from '@kit.ArkTS';
import cordova from 'libcordova.so';
import { CordovaPreferences } from '../CordovaPreferences';

interface IPluginEntry {
  serviceName:string;
  className:string;
  onload:boolean;
}

export function InitArkTsPlugins(webId:string, webTag:string, cordovaPreferences:CordovaPreferences, cordovaInterface:CordovaInterface, cordovaWebView:CordovaWebView, cordovaPlugs: Array<PluginEntry>): void {
  if(!cordovaPlugsGlobe.hasKey(webTag)) {
    let strPluginEntry: string = cordova.GetPluginEntry();
    let pluginEntryArray: Array<IPluginEntry> = JSON.parse(strPluginEntry) as Array<IPluginEntry>;
    let pluginNames: Array<string> = new Array<string>();
    if (cordovaPlugs != null && cordovaPlugs != undefined) {
      for (let pluginEntry of cordovaPlugs) {
        pluginNames.push(pluginEntry.pluginName);
        let plugin: CordovaPlugin = pluginEntry.pluginObject;
        plugin!.privateInitialize(webId, pluginEntry.pluginName, cordovaPreferences, cordovaInterface, cordovaWebView, cordovaPlugsGlobe,
          cordovaWebViewGlobe, cordovaInterfaceGlobe, cordovaWebIdToWebviewGlobe);
        let i = 0;
        for (; i < pluginEntryArray.length; i++) {
          if (pluginEntryArray[i].serviceName == pluginEntry.pluginName) {
            break;
          }
        }

        if (i >= pluginEntryArray.length) {
          console.warn("Warn:" + pluginEntry.pluginName + " is not configured in the config.xml");
        }
        if (cordovaPlugsGlobe.hasKey(webTag)) {
          let mapPlug: HashMap<string, CordovaPlugin> = cordovaPlugsGlobe.get(webTag);
          mapPlug.set(pluginEntry.pluginName, plugin);
          cordovaPlugsGlobe.set(webTag, mapPlug);
        } else {
          let mapPlug: HashMap<string, CordovaPlugin> = new HashMap<string, CordovaPlugin>();
          mapPlug.set(pluginEntry.pluginName, plugin);
          cordovaPlugsGlobe.set(webTag, mapPlug);
        }
      }
    }
    cordova.SetPluginEntry(webTag, JSON.stringify(pluginNames));
  }

  cordovaWebViewGlobe.set(webId, cordovaWebView);
  cordovaInterfaceGlobe.set(webId, cordovaInterface);
  cordovaWebIdToWebviewGlobe.set(webId, webTag);
}

export function ExecServicePlugin(pageIndex:NativeAttribute):void {
  if(pageIndex.pageIndex.indexOf("/service") != 0) {
    return;
  }

  let pageArgs:string[] = pageIndex.pageIndex.substring(1).split("/");
  let webTag:string = pageArgs[1];
  let actionName:string = pageArgs[2];
  let callbackId:string = pageArgs[3];
  let jsonArgs:ESObject = JSON.parse(pageIndex.pageArgs);
  let callbackContext = new CallbackContext(webTag, pageIndex.pageObject, callbackId);

  //执行所有插件
  if(webTag == "*") {
    //消息通知所有ArkTs侧插件
    if(actionName == "onMessage") {
      cordovaPlugsGlobe.forEach((mapPlug,key)=>{
        mapPlug?.forEach((cordovaPlugin, key)=>{
          cordovaPlugin?.onMessage(jsonArgs?.["id"], jsonArgs?.["data"]);
        });
      });
    }
    if(actionName == "onPause") {
      cordovaPlugsGlobe.forEach((mapPlug,key)=>{
        mapPlug?.forEach((cordovaPlugin, key)=>{
          cordovaPlugin?.onPause(Boolean(pageIndex.pageValue));
        });
      });
    }
    if(actionName == "onResume") {
      cordovaPlugsGlobe.forEach((mapPlug,key)=>{
        mapPlug?.forEach((cordovaPlugin, key)=>{
          cordovaPlugin?.onResume(Boolean(pageIndex.pageValue));
        });
      });
    }
    return;
  }

  if(cordovaPlugsGlobe.hasKey(webTag)) {
    let mapPlug:HashMap<string, CordovaPlugin> = cordovaPlugsGlobe.get(webTag);
    if(actionName == "onStart") {
      mapPlug?.forEach((cordovaPlugin, key)=>{
        cordovaPlugin?.onStart();
      });
      return;
    }
    if(actionName == "onPageStart") {
      mapPlug?.forEach((cordovaPlugin, key)=>{
        cordovaPlugin?.onPageStart();
      });
      return;
    }
    if(actionName == "onPageEnd") {
      mapPlug?.forEach((cordovaPlugin, key)=>{
        cordovaPlugin?.onPageEnd();
      });
      return;
    }
    if(mapPlug.hasKey(pageIndex.pageObject)) {
      let plugin:CordovaPlugin = mapPlug.get(pageIndex.pageObject);
      plugin!.execute(actionName, jsonArgs, callbackContext);
    }
  }
}

export function NotifyArkTsPluginDestroy(webTag:string) {
  if(cordovaPlugsGlobe.hasKey(webTag)) {
    let mapPlug:HashMap<string, CordovaPlugin> = cordovaPlugsGlobe.get(webTag);
    mapPlug?.forEach((cordovaPlugin, key)=>{
      cordovaPlugin?.onDestroy();
    });
  }
}

export function removeWebAndPlugins(webId:string) {
  if(cordovaWebViewGlobe.hasKey(webId)) {
    cordovaWebViewGlobe.remove(webId);
  }
  if(cordovaInterfaceGlobe.hasKey(webId)) {
    cordovaInterfaceGlobe.remove(webId);
  }

  let webTag:string = "";
  if(cordovaWebIdToWebviewGlobe.hasKey(webId)) {
    webTag = cordovaWebIdToWebviewGlobe.get(webId);
    cordovaWebIdToWebviewGlobe.remove(webId);
  }

  if(webTag != "") {
    if(cordovaWebTagToObjectGlobe.hasKey(webTag)) {
      cordovaWebTagToObjectGlobe.remove(webTag);
    }

    if(cordovaPlugsGlobe.hasKey(webTag)) {
      cordovaPlugsGlobe.remove(webTag);
    }
  }
}
