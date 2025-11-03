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

#ifndef CORDOVA_PREFERENCES_H
#define CORDOVA_PREFERENCES_H

#include "XMLParser.h"

#include <mutex>
#include <string>
#include <map>
using namespace  std;

/**
 * @brief Preferences configuration from config.xml.
 * Only one object is defined on the C++ side.
 */
class CordovaPreferences {
    std::mutex m_mutex;
    map<string,string> m_prefs;
    string m_preferencesBundleExtras;
     /**Copying and assignment are disabled*/
	CordovaPreferences(const CordovaPreferences&);
	CordovaPreferences& operator =(const CordovaPreferences&);
public:
    CordovaPreferences() {
        
    }
    ~CordovaPreferences(){
    }
    void setPreferencesBunlde(string extras);
    void set(const string& name, const string& value);
    map<string, string> &getAll();
    bool getBoolean(string name, bool defaultValue);
    bool contains(string name);
    int getInteger(string name, int defaultValue);
    double getDouble(string name, double defaultValue);
    string getString(string name, string defaultValue);
};
#endif