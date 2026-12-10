// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "dart_api_dl.h"

#include <string.h>

Trtc_Dart_PostCObject_Type TrtcDartPostCObject_DL = NULL;

static void* TrtcFindFunctionPointer(const TrtcDartApiEntry* entries, const char* name) {
  while (entries->name != NULL) {
    if (strcmp(entries->name, name) == 0) {
      return reinterpret_cast<void*>(entries->function);
    }
    entries++;
  }
  return NULL;
}

intptr_t TrtcDartInitializeApiDL(void* data) {
  TrtcDartApi* dart_api_data = reinterpret_cast<TrtcDartApi*>(data);

  if (dart_api_data == NULL) {
    return TRTC_DART_API_DL_ERROR;
  }

  if (dart_api_data->major != TRTC_DART_API_DL_MAJOR_VERSION) {
    return TRTC_DART_API_DL_ERROR;
  }

  const TrtcDartApiEntry* function_pointers = dart_api_data->functions;
  if (function_pointers == NULL) {
    return TRTC_DART_API_DL_ERROR;
  }

  void* post_cobject = TrtcFindFunctionPointer(function_pointers, "Dart_PostCObject");
  if (post_cobject == NULL) {
    return TRTC_DART_API_DL_ERROR;
  }

  TrtcDartPostCObject_DL = reinterpret_cast<Trtc_Dart_PostCObject_Type>(post_cobject);

  return TRTC_DART_API_DL_SUCCESS;
}
