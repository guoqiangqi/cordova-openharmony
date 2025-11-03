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

import { HashMap } from "@kit.ArkTS";

export class CordovaPreferences {
  private preferences:HashMap<string, string> = new HashMap<string, string>();
  set(name:string, value:string):void {
    this.preferences.set(name,value);
  }
  getString(name:string):string|null {
    if(this.preferences.hasKey(name)) {
      return this.preferences.get(name);
    }
    return null;
  }
  getNumber(name:string):number|null {
    if(this.preferences.hasKey(name)) {
      return Number(this.preferences.get(name));
    }
    return null;
  }
  getBoolean(name:string):boolean|null {
    if(this.preferences.hasKey(name)) {
      if(this.preferences.get(name) == "true") {
        return true;
      }
      return false;
    }
    return null;
  }

  getAll():HashMap<string, string> {
    return this.preferences;
  }
}