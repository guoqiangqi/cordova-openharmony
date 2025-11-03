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

#ifndef MYAPPLICATION_FILESYSTEM_H
#define MYAPPLICATION_FILESYSTEM_H
#include <string>
using namespace  std;

class CFilesystem {
public:
    struct Filesystem {
        string m_strRootUri;
        string m_strName;
        void* resourceApi;
        void* preferences;
    };
private:
    static vector<Filesystem> s_vecFilesystems;
public:
    static void initFileSystem();
    static string getNativeUrl(const string & strFilePath);
    static vector<Filesystem> getFileSystem();
};

#endif //MYAPPLICATION_FILESYSTEM_H
