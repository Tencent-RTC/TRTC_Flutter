
// Copyright (c) 2023 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_C_TX_COPYRIGHTED_MEDIA_H_
#define SDK_TRTC_C_TX_COPYRIGHTED_MEDIA_H_

#include <stdint.h>

#include "trtc_cloud_type.h"

#ifdef __cplusplus
extern "C" {
#endif

typedef void* tx_copyrighted_media;
typedef void* tx_copyrighted_media_observer;

typedef void (*on_preload_start_handler)(tx_copyrighted_media instance,
                                         const char* music_id,
                                         const char* bitrate_definition);

typedef void (*on_preload_progress_handler)(tx_copyrighted_media instance,
                                            const char* music_id,
                                            const char* bitrate_definition,
                                            float progress);

typedef void (*on_preload_complete_handler)(tx_copyrighted_media instance,
                                            const char* music_id,
                                            const char* bitrate_definition,
                                            int error_code,
                                            const char* msg);

trtc_c_api tx_copyrighted_media create_copyrighted_media();

trtc_c_api void destroy_copyrighted_media(tx_copyrighted_media copyrighted_media);

trtc_c_api int tx_copyrighted_media_set_copyrighted_license(tx_copyrighted_media instance,
                                                            const char* key,
                                                            const char* license_url);

trtc_c_api int tx_copyrighted_media_gen_music_url(tx_copyrighted_media instance,
                                                  const char* music_id,
                                                  int bgm_type,
                                                  const char* bitrate_definition,
                                                  char* out,
                                                  int out_size);

trtc_c_api int tx_copyrighted_media_preload_music(tx_copyrighted_media instance,
                                                  const char* music_id,
                                                  const char* bitrate_definition,
                                                  const char* play_token);

trtc_c_api int tx_copyrighted_media_cancel_preload_music(tx_copyrighted_media instance,
                                                         const char* music_id,
                                                         const char* bitrate_definition);

trtc_c_api int tx_copyrighted_media_is_music_preload(tx_copyrighted_media instance,
                                                     const char* music_id,
                                                     const char* bitrate_definition);

trtc_c_api int tx_copyrighted_media_clear_music_cache(tx_copyrighted_media instance);

trtc_c_api int tx_copyrighted_media_set_music_cache_max_count(tx_copyrighted_media instance,
                                                              int max_count);

trtc_c_api tx_copyrighted_media_observer
tx_copyrighted_media_create_music_preload_observer(tx_copyrighted_media instance,
                                                   on_preload_start_handler on_start_handler,
                                                   on_preload_progress_handler on_progress_handler,
                                                   on_preload_complete_handler on_complete_handler);

trtc_c_api void tx_copyrighted_media_destroy_music_preload_observer(
    tx_copyrighted_media_observer observer);

trtc_c_api int tx_copyrighted_media_set_music_preload_observer(
    tx_copyrighted_media instance,
    tx_copyrighted_media_observer observer);

#ifdef __cplusplus
}
#endif

#endif  // SDK_TRTC_C_TX_COPYRIGHTED_MEDIA_H_
