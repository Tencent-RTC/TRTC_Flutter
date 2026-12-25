// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

#include "texture_manager.h"

#include <string>
#include <utility>

#include "../../lib/native/common/log.h"

namespace liteav {
namespace trtc {

const FlutterDesktopGpuSurfaceDescriptor* TextureManager::OnCopyGpuSurface(size_t width,
                                                                           size_t height,
                                                                           void* user_data) {
  auto* entry = static_cast<Entry*>(user_data);
  if (entry == nullptr || !entry->provider)
    return nullptr;
  return entry->provider(entry->texture_id, width, height);
}

TextureManager::TextureManager(FlutterDesktopTextureRegistrarRef registrar)
    : registrar_(registrar) {}

TextureManager::~TextureManager() {
  Release();
}

int64_t TextureManager::CreateTexture(TextureSurfaceProvider provider) {
  auto entry = std::make_unique<Entry>();
  entry->provider = std::move(provider);

  FlutterDesktopTextureInfo info = {};
  info.type = kFlutterDesktopGpuSurfaceTexture;
  info.gpu_surface_config.struct_size = sizeof(info.gpu_surface_config);
  info.gpu_surface_config.type = kFlutterDesktopGpuSurfaceTypeDxgiSharedHandle;
  info.gpu_surface_config.callback = &TextureManager::OnCopyGpuSurface;
  info.gpu_surface_config.user_data = entry.get();

  const int64_t texture_id =
      FlutterDesktopTextureRegistrarRegisterExternalTexture(registrar_, &info);
  if (texture_id < 0) {
    TRTCLog("TextureManager", "create texture failed, textureId: " + std::to_string(texture_id),
            log_error);
    return kInvalidTextureId;
  }

  entry->texture_id = texture_id;
  std::lock_guard<std::mutex> lock(mutex_);
  entries_[texture_id] = std::move(entry);
  TRTCLog("TextureManager", "create texture success, textureId: " + std::to_string(texture_id) +
                                ", entryCount: " + std::to_string(entries_.size()));
  return texture_id;
}

std::vector<int64_t> TextureManager::GetTextureIds() const {
  std::lock_guard<std::mutex> lock(mutex_);
  std::vector<int64_t> ids;
  ids.reserve(entries_.size());
  for (const auto& kv : entries_) {
    ids.push_back(kv.first);
  }
  return ids;
}

void TextureManager::DestroyTexture(int64_t texture_id) {
  std::unique_ptr<Entry> entry;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    auto it = entries_.find(texture_id);
    if (it == entries_.end()) {
      TRTCLog("TextureManager",
              "destroy texture ignored, not found, textureId: " + std::to_string(texture_id) +
                  ", entryCount: " + std::to_string(entries_.size()));
      return;
    }
    entry = std::move(it->second);
    entries_.erase(it);
    TRTCLog("TextureManager", "destroy texture, textureId: " + std::to_string(texture_id) +
                                  ", entryCount: " + std::to_string(entries_.size()));
  }
  UnregisterTexture(texture_id, entry.release());
}

void TextureManager::Release() {
  std::unordered_map<int64_t, std::unique_ptr<Entry>> pending;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    pending.swap(entries_);
  }
  TRTCLog("TextureManager", "release textures, entryCount: " + std::to_string(pending.size()));
  for (auto& kv : pending) {
    UnregisterTexture(kv.first, kv.second.release());
  }
}

void TextureManager::UnregisterTexture(int64_t texture_id, Entry* entry) {
  if (registrar_ == nullptr) {
    delete entry;
    return;
  }
  FlutterDesktopTextureRegistrarUnregisterExternalTexture(
      registrar_, texture_id, [](void* user_data) { delete static_cast<Entry*>(user_data); },
      entry);
}

}  // namespace trtc
}  // namespace liteav
