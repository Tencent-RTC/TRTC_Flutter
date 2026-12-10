// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef LIB_NATIVE_DART_API_DL_DART_API_DL_H
#define LIB_NATIVE_DART_API_DL_DART_API_DL_H

#include <inttypes.h>
#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
#define TRTC_DART_EXTERN_C extern "C"
#else
#define TRTC_DART_EXTERN_C
#endif

#ifndef TRTC_FFI_EXPORT
#ifdef _WIN32
#include <windows.h>
#define TRTC_FFI_EXPORT TRTC_DART_EXTERN_C __declspec(dllexport)
#elif __APPLE__
#include <TargetConditionals.h>
#define TRTC_FFI_EXPORT \
  TRTC_DART_EXTERN_C __attribute__((visibility("default"))) __attribute__((used))
#elif __ANDROID__ || __linux__
#define TRTC_FFI_EXPORT TRTC_DART_EXTERN_C __attribute__((visibility("default")))
#else
#define TRTC_FFI_EXPORT TRTC_DART_EXTERN_C
#endif
#endif

#define TRTC_DART_API_DL_MAJOR_VERSION 2

#define TRTC_DART_API_DL_SUCCESS 0
#define TRTC_DART_API_DL_ERROR (-1)

typedef struct {
  const char* name;
  void (*function)(void);
} TrtcDartApiEntry;

typedef struct {
  const int major;
  const int minor;
  const TrtcDartApiEntry* const functions;
} TrtcDartApi;

typedef int64_t Trtc_Dart_Port;

typedef void (*Trtc_Dart_HandleFinalizer)(void* isolate_callback_data, void* peer);

typedef enum {
  Trtc_Dart_CObject_kNull = 0,
  Trtc_Dart_CObject_kBool,
  Trtc_Dart_CObject_kInt32,
  Trtc_Dart_CObject_kInt64,
  Trtc_Dart_CObject_kDouble,
  Trtc_Dart_CObject_kString,
  Trtc_Dart_CObject_kArray,
  Trtc_Dart_CObject_kTypedData,
  Trtc_Dart_CObject_kExternalTypedData,
  Trtc_Dart_CObject_kSendPort,
  Trtc_Dart_CObject_kCapability,
  Trtc_Dart_CObject_kNativePointer,
  Trtc_Dart_CObject_kUnsupported,
  Trtc_Dart_CObject_kUnmodifiableExternalTypedData,
  Trtc_Dart_CObject_kNumberOfTypes
} Trtc_Dart_CObject_Type;

// Mirrors Dart_TypedData_Type (dart_api.h); only the leading values are used.
typedef enum {
  Trtc_Dart_TypedData_kByteData = 0,
  Trtc_Dart_TypedData_kInt8,
  Trtc_Dart_TypedData_kUint8,
  Trtc_Dart_TypedData_kUint8Clamped,
  Trtc_Dart_TypedData_kInt16,
  Trtc_Dart_TypedData_kUint16,
  Trtc_Dart_TypedData_kInt32,
  Trtc_Dart_TypedData_kUint32,
  Trtc_Dart_TypedData_kInt64,
  Trtc_Dart_TypedData_kUint64,
  Trtc_Dart_TypedData_kFloat32,
  Trtc_Dart_TypedData_kFloat64,
  Trtc_Dart_TypedData_kInt32x4,
  Trtc_Dart_TypedData_kFloat32x4,
  Trtc_Dart_TypedData_kFloat64x2,
  Trtc_Dart_TypedData_kInvalid
} Trtc_Dart_TypedData_Type;

typedef struct _Trtc_Dart_CObject {
  Trtc_Dart_CObject_Type type;
  union {
    bool as_bool;
    int32_t as_int32;
    int64_t as_int64;
    double as_double;
    const char* as_string;
    struct {
      Trtc_Dart_Port id;
      Trtc_Dart_Port origin_id;
    } as_send_port;

    struct {
      int64_t id;
    } as_capability;
    struct {
      intptr_t length;
      struct _Trtc_Dart_CObject** values;
    } as_array;
    struct {
      Trtc_Dart_TypedData_Type type;
      intptr_t length;
      const uint8_t* values;
    } as_typed_data;
    struct {
      Trtc_Dart_TypedData_Type type;
      intptr_t length;
      uint8_t* data;
      void* peer;
      Trtc_Dart_HandleFinalizer callback;
    } as_external_typed_data;
    struct {
      intptr_t ptr;
      intptr_t size;
      Trtc_Dart_HandleFinalizer callback;
    } as_native_pointer;
  } value;
} Trtc_Dart_CObject;

TRTC_DART_EXTERN_C intptr_t TrtcDartInitializeApiDL(void* data);

typedef bool (*Trtc_Dart_PostCObject_Type)(Trtc_Dart_Port, Trtc_Dart_CObject*);
extern Trtc_Dart_PostCObject_Type TrtcDartPostCObject_DL;

#endif  // LIB_NATIVE_DART_API_DL_DART_API_DL_H
