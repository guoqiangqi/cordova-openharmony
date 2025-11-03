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

import { BuilderNode, FrameNode, NodeController, window } from '@kit.ArkUI';
import { MainPage } from '../MainPage';
import { cordovaWebTagToObjectGlobe, NativeAttribute } from '../PluginGlobal';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';

//创建一个启动屏结点
class SplashParameters{
  context?:Context;
  splashImgPath?:string;
  isFullScreen?:boolean;
  isShowProgress?:boolean;
  progressColor?:string;

}

@Builder
function buildSplashScreen(data:SplashParameters) {
  Column() {
    Stack(){
      Image(data.context!.resourceManager.getDrawableDescriptorByName(data.splashImgPath))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
      if(data.isShowProgress) {
        Progress({ value: 0, total: 100, type: ProgressType.Ring })
          .width(60).color(data.progressColor)
          .style({ strokeWidth: 5, status: ProgressStatus.LOADING })
      }
    }
  }.width("100%").height("100%")
}

export class SplashScreenNodeController extends NodeController {
  private rootNode: BuilderNode<SplashParameters[]> | null = null;
  private root: FrameNode | null = null;
  private context?:Context;
  private splashImgPath?:string;
  private isFullScreen?:boolean;
  private isShowProgress?:boolean;
  private progressColor?:string;
  constructor(context:Context, splashImgPath:string, isFullScreen:boolean, isShowProgress:boolean, progressColor:string) {
    super();
    this.context = context;
    this.splashImgPath = splashImgPath;
    this.isFullScreen = isFullScreen;
    this.isShowProgress = isShowProgress;
    this.progressColor = progressColor;
  }

  makeNode(uiContext: UIContext): FrameNode | null {
    if (this.rootNode != null) {
      const parent = this.rootNode.getFrameNode()?.getParent();
      if (parent) {
        console.info(JSON.stringify(parent.getInspectorInfo()));
        parent.removeChild(this.rootNode.getFrameNode());
        this.root = null;
      }
      this.root = new FrameNode(uiContext);
      this.root.appendChild(this.rootNode.getFrameNode());
      return this.root;
    }
    return null;
  }

  initNode(uiContext:UIContext) {
    if(this.rootNode != null) {
      return;
    }
    this.rootNode = new BuilderNode(uiContext);
    this.rootNode.build(wrapBuilder<SplashParameters[]>(buildSplashScreen), {context:this.context, splashImgPath:this.splashImgPath, isFullScreen:this.isFullScreen, isShowProgress:this.isShowProgress, progressColor:this.progressColor});
  }
}

export function ClearSplashFullScreen(isFullScreen:boolean, properties?:window.SystemBarProperties) {
  let context = getContext() as common.UIAbilityContext;
  let windowStage = context.windowStage;
  let windowClass: window.Window | undefined = undefined;
  windowStage.getMainWindow((err: BusinessError, data) => {
    const errCode: number = err.code;
    if (errCode) {
      console.error(`Failed to obtain the main window. Cause code: ${err.code}, message: ${err.message}`);
      return;
    }
    windowClass = data;
    try {
      if(properties) {
        windowClass.setWindowSystemBarProperties(properties);
      }
      if(!isFullScreen) {
        windowClass.setWindowLayoutFullScreen(false);
      } else {
        windowClass.setWindowLayoutFullScreen(true);
      }
    } catch (exception) {
      console.error(`Failed to set the window layout to full-screen mode. Cause code: ${exception.code}, message: ${exception.message}`);
    }
  });
}

export function SetSplashScreenFullScreen() {
  let context = getContext() as common.UIAbilityContext;
  let windowStage = context.windowStage;
  let windowClass: window.Window | undefined = undefined;
  windowStage.getMainWindow((err: BusinessError, data) => {
    const errCode: number = err.code;
    if (errCode) {
      console.error(`Failed to obtain the main window. Cause code: ${err.code}, message: ${err.message}`);
      return;
    }
    windowClass = data;
    try {
      windowClass.setWindowLayoutFullScreen(true);
    } catch (exception) {
      console.error(`Failed to set the window layout to full-screen mode. Cause code: ${exception.code}, message: ${exception.message}`);
    }
  });
}

export function ShowSplashScreen(pageIndex:NativeAttribute) {
  if(!cordovaWebTagToObjectGlobe.hasKey(pageIndex.pageWebTag)) {
    return;
  }
  let mainPage = cordovaWebTagToObjectGlobe.get(pageIndex.pageWebTag) as MainPage;
  if(pageIndex.pageValue == 1) {
    try {
      getContext(mainPage).resourceManager.getDrawableDescriptorByName(mainPage.SplashResourcePortrait);
      getContext(mainPage).resourceManager.getDrawableDescriptorByName(mainPage.SplashResourceLandscape);
      mainPage.isSplashScreen = true;
    } catch (e) {
      mainPage.isSplashScreen = false;
      console.error("splash图片资源不存在，闪屏启动失败");
    }
  }
  if(pageIndex.pageValue == 0) {
    mainPage.isSplashScreen = false;
  }
}
