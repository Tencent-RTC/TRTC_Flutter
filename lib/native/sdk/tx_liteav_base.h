// Copyright (c) 2026 Tencent. All rights reserved.
// Author: makbaktan

#ifndef SDK_TRTC_C_TX_LITEAV_BASE_H_
#define SDK_TRTC_C_TX_LITEAV_BASE_H_

#include <stdint.h>

#include "trtc_cloud_type.h"

#ifdef __cplusplus
extern "C" {
#endif

typedef void (*tx_liteav_base_callback_on_update_network_time_handler)(int err_code,
                                                                       const char* err_msg,
                                                                       const void* user_data);

trtc_c_api int tx_liteav_base_update_network_time(void);

trtc_c_api int64_t tx_liteav_base_get_network_timestamp(void);

trtc_c_api void tx_liteav_base_set_on_update_network_time_handler(
    tx_liteav_base_callback_on_update_network_time_handler on_update_network_time,
    const void* user_data);

#ifdef __cplusplus
}
#endif

#endif  // SDK_TRTC_C_TX_LITEAV_BASE_H_
