/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 * Description: MMKV for Cangjie API
 * Author: xwx1230846
 * Create: 2023-04-12
 * Notes: 2023-04-12 Create
 */

#include "MMKVPredef.h"
#include "MMBuffer.h"
#include "MMKV.h"
#include "MMKVLog.h"
#include "MemoryFile.h"
#include <cstdint>
#include <string>

#ifdef __cplusplus
extern "C" {
#endif

using namespace std;
using namespace mmkv;

typedef struct {
    size_t len;
    void *data;
}byteArray;

typedef struct {
    size_t size;
    union data_t {
        byteArray *byteArrayData;
        const char *charArrayData;
    }data[1];
}DataList;

typedef void (*LogHandler4Cj)(MMKVLogLevel level, const char *file, int line, const char *function, const char *message);
typedef MMKVRecoverStrategic (*ErrorHandler4Cj)(const char *mmapID);
typedef void (*ContentChangeHandler4Cj)(const char *mmapID);

typedef struct {
    LogHandler4Cj logHandler;
    ErrorHandler4Cj onMMKVCRCCheckFail;
    ErrorHandler4Cj onMMKVFileLengthError;
    ContentChangeHandler4Cj onMMKVContentChange;
}MMKVHandler;

static MMKVHandler gCallbackHandler;

int64_t getSizeofSize_t()
{
    return sizeof(size_t);
}

static void mmkvLog(MMKVLogLevel level, const char *file, int line, const char *function, MMKVLog_t message) {
    if (gCallbackHandler.logHandler) {
        gCallbackHandler.logHandler(level, file, line, function, message.c_str());
    }
}

void initializeMMKV_c(char *rootDir, int logLevel, MMKVHandler handler)
{
    string strRootDir(rootDir);
    gCallbackHandler = handler;
    if (gCallbackHandler.logHandler) {
        MMKV::initializeMMKV(strRootDir, (MMKVLogLevel)logLevel, mmkvLog);
    } else {
        MMKV::initializeMMKV(strRootDir, (MMKVLogLevel)logLevel, nullptr);
    }
}

MMKV *defaultMMKV_c(MMKVMode mode, char *cryptKey)
{
    MMKV *kv = nullptr;

    if (cryptKey != NULL) {
        if (strlen(cryptKey) > 0) {
            string strCryptKey(cryptKey);
            kv = MMKV::defaultMMKV(mode, &strCryptKey);
        }
    }

    if (!kv) {
        kv = MMKV::defaultMMKV((MMKVMode) mode, nullptr);
    }

    return kv;
}

MMKV *mmkvWithID_c(char *mmapID, MMKVMode mode, char *cryptKey, char *rootPath)
{
    MMKV *kv = nullptr;
    if (!mmapID) {
        return kv;
    }

    string strMmapID(mmapID);

    if (cryptKey && strlen(cryptKey) > 0) {
        string strCryptKey(cryptKey);
        if (rootPath) {
            string strRootPath(rootPath);
            kv = MMKV::mmkvWithID(strMmapID, (MMKVMode)mode, &strCryptKey, &strRootPath);
        } else {
            kv = MMKV::mmkvWithID(strMmapID, (MMKVMode)mode, &strCryptKey, nullptr);
        }
    } else {
        if (rootPath) {
            string strRootPath(rootPath);
            kv = MMKV::mmkvWithID(strMmapID, (MMKVMode)mode, nullptr, &strRootPath);
        } else {
            kv = MMKV::mmkvWithID(strMmapID, (MMKVMode)mode, nullptr, nullptr);
        }
    }

    return kv;
}

bool setBool_c(MMKV *kv, char *key, bool value)
{
    if (kv && key) {
        string str_key(key);
        return kv->set(value, str_key);
    }
    return false;
}


bool setInt32_t_c(MMKV *mmkv, char* key, int32_t value)
{
    if (mmkv && key) {
        string str_key(key);
        return mmkv->set(value, str_key);
    }
    return false;
}

bool setUint32_t_c(MMKV *mmkv, char* key, uint32_t value)
{
    if (mmkv && key) {
        string str_key(key);
        return mmkv->set(value, str_key);
    }
    return false;
}

bool setInt64_t_c(MMKV *mmkv, char* key, int64_t value)
{
    if (mmkv && key) {
        string str_key(key);
        return mmkv->set(value, str_key);
    }
    return false;
}

bool setUint64_t_c(MMKV *mmkv, char* key, uint64_t value)
{
    if (mmkv && key) {
        string str_key(key);
        return mmkv->set(value, str_key);
    }
    return false;
}

bool setFloat_c(MMKV *mmkv, char* key, float value)
{
    if (mmkv && key) {
        string str_key(key);
        return mmkv->set(value, str_key);
    }
    return false;
}

bool setDouble_c(MMKV *mmkv, char* key, double value)
{
    if (mmkv && key) {
        string str_key(key);
        return mmkv->set(value, str_key);
    }
    return false;
}

bool setString_c(MMKV *mmkv, char* key, char* value)
{
    if (mmkv && key) {
        string str_key(key);
        string str_value(value);
        return mmkv->set(str_value, str_key);
    }
    return false;
}

bool setBytes_c(MMKV *kv, char *key, byteArray *value)
{
    if (kv && key) {
        if (value) {
            MMBuffer buffer(0);
            buffer = MMBuffer(value->data, value->len);
            return kv->set(buffer, key);
        } else {
            kv->removeValueForKey(key);
            return true;
        }
    }

    return false;
}

bool setStringSet_c(MMKV *kv, char *key, DataList *value)
{
    vector<string> keys;

    if (kv && key) {
        if (value) {
            if (value->size > 0) {
                keys.reserve(value->size);
                for (size_t i = 0; i < value->size; i++) {
                    string str(value->data[i].charArrayData);
                    keys.push_back(str);
                }
            }
            return kv->set(keys, key);
        } else {
            kv->removeValueForKey(key);
            return true;
        }
    }

    return false;
}

bool getBool_c(MMKV *kv, char *key, bool defaultValue)
{
    if (kv && key) {
        string str_key(key);
        return kv->getBool(str_key, defaultValue);
    }
    return defaultValue;
}

int32_t getInt32_c(MMKV *mmkv, char *key, int32_t defaultValue)
{
    if (mmkv && key) {
        string str_key(key);
        return mmkv->getInt32(str_key, defaultValue);
    }
    return defaultValue;
}

uint32_t getUInt32_c(MMKV *mmkv, char *key, uint32_t defaultValue)
{
    if (mmkv && key) {
        string str_key(key);
        return mmkv->getUInt32(str_key, defaultValue);
    }
    return defaultValue;
}

int64_t getInt64_c(MMKV *mmkv, char *key, int64_t defaultValue)
{
    if (mmkv && key) {
        string str_key(key);
        return mmkv->getInt64(str_key, defaultValue);
    }
    return defaultValue;
}

uint64_t getUInt64_c(MMKV *mmkv, char *key, uint64_t defaultValue)
{
    if (mmkv && key) {
        string str_key(key);
        return mmkv->getInt64(str_key, defaultValue);
    }
    return defaultValue;
}

float getFloat_c(MMKV *mmkv, char *key, float defaultValue)
{
    if (mmkv && key) {
        string str_key(key);
        return mmkv->getFloat(str_key, defaultValue);
    }
    return defaultValue;
}

double getDouble_c(MMKV *mmkv, char *key, double defaultValue)
{
    if (mmkv && key) {
        string str_key(key);
        return mmkv->getDouble(str_key, defaultValue);
    }
    return defaultValue;
}

char* getString_c(MMKV *mmkv, char *key, char* defaultValue)
{
    if (mmkv && key) {
        string str_key(key);
        string str_value;
        
        if (mmkv->getString(str_key, str_value)) {
            char* value = (char*)malloc(str_value.length()+1);
            if (value != NULL) {
                memcpy(value, str_value.c_str(), str_value.length());
                return value;
            }
        }
    }
    return defaultValue;
}

byteArray *getBytes_c(MMKV *kv, char *key)
{
    if (kv && key) {
        string strKey(key);
        MMBuffer value = kv->getBytes(strKey);
        byteArray *array = (byteArray *)malloc(sizeof(byteArray));
        if (value.length() > 0) {
            array->data = malloc(value.length());
            memcpy(array->data, value.getPtr(), value.length());
            array->len = value.length();
            return array;
        }
    }
    return NULL;
}

static DataList *vector2array(const vector<string> &arr)
{
    DataList *array;
    size_t size;

    if (arr.size() == 0) {
        size = 2;
    } else {
        size = arr.size() + 1;
    }

    array = (DataList *)malloc(size * getSizeofSize_t());
    array->size = arr.size();
    for (size_t i = 0; i < arr.size(); i++) {
        array->data[i].charArrayData = arr[i].c_str();
    }

    return array;
}

DataList *getStringSet_c(MMKV *kv, char *key)
{
    if (kv && key) {
        string strKey(key);
        vector<string> value;
        bool hasValue = kv->getVector(strKey, value);
        if (hasValue) {
            return vector2array(value);
        }
    }

    return NULL;
}

#ifdef __cplusplus
}
#endif