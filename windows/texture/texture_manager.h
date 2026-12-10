// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#ifndef SDK_TRTC_FLUTTER_WINDOWS_TEXTURE_TEXTURE_MANAGER_H_
#define SDK_TRTC_FLUTTER_WINDOWS_TEXTURE_TEXTURE_MANAGER_H_

#include <flutter_texture_registrar.h>

#include <cstdint>
#include <functional>
#include <memory>
#include <mutex>
#include <unordered_map>
#include <vector>

namespace liteav {
namespace trtc {

constexpr int64_t kInvalidTextureId = -1;

using TextureSurfaceProvider = std::function<
    const FlutterDesktopGpuSurfaceDescriptor*(int64_t texture_id, size_t width, size_t height)>;

class TextureManager {
 public:
  explicit TextureManager(FlutterDesktopTextureRegistrarRef registrar);
  ~TextureManager();

  TextureManager(const TextureManager&) = delete;
  TextureManager& operator=(const TextureManager&) = delete;

  int64_t CreateTexture(TextureSurfaceProvider provider);
  std::vector<int64_t> GetTextureIds() const;
  void DestroyTexture(int64_t texture_id);
  void Release();

 private:
  struct Entry {
    int64_t texture_id = kInvalidTextureId;
    TextureSurfaceProvider provider;
  };

  static const FlutterDesktopGpuSurfaceDescriptor* OnCopyGpuSurface(size_t width,
                                                                    size_t height,
                                                                    void* user_data);

  // 发起异步 unregister；entry 的所有权随之移交，由引擎的完成回调负责
  // delete，保证 raster 线程不再触碰后才释放（P0-4）。
  void UnregisterTexture(int64_t texture_id, Entry* entry);

  FlutterDesktopTextureRegistrarRef registrar_ = nullptr;
  mutable std::mutex mutex_;
  std::unordered_map<int64_t, std::unique_ptr<Entry>> entries_;
};

}  // namespace trtc
}  // namespace liteav

#endif  // SDK_TRTC_FLUTTER_WINDOWS_TEXTURE_TEXTURE_MANAGER_H_
