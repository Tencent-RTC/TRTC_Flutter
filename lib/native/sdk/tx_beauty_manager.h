// Copyright (c) 2023 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_COMMON_MANAGER_C_TX_BEAUTY_MANAGER_H_
#define SDK_COMMON_MANAGER_C_TX_BEAUTY_MANAGER_H_

#include <stdint.h>
#include "tx_manager_define.h"

typedef void* tx_beauty_manager;

#ifdef __cplusplus
extern "C" {
#endif

typedef enum {
  tx_beauty_style_smooth = 0,
  tx_beauty_style_nature = 1,
  tx_beauty_style_pitu = 2,
} tx_beauty_style_e;

typedef struct {
  const char* buffer;
  uint32_t length;
  uint32_t width;
  uint32_t height;
} tx_image_buffer_t;

// 1.1
liteav_c_api int tx_beauty_manager_set_beauty_style(tx_beauty_manager instance,
                                                    tx_beauty_style_e style);

// 1.2
liteav_c_api int tx_beauty_manager_set_beauty_level(tx_beauty_manager instance, float beauty_level);

// 1.3
liteav_c_api int tx_beauty_manager_set_whiteness_level(tx_beauty_manager instance,
                                                       float whiteness_level);

// 1.4
liteav_c_api int tx_beauty_manager_set_ruddy_level(tx_beauty_manager instance, float ruddy_level);

// 1.5
liteav_c_api int tx_beauty_manager_set_filter(tx_beauty_manager instance, tx_image_buffer_t* image);

// 1.6
liteav_c_api int tx_beauty_manager_set_filter_strength(tx_beauty_manager instance, float strength);

#ifdef __cplusplus
}
#endif

#endif  // SDK_COMMON_MANAGER_C_TX_BEAUTY_MANAGER_H_
