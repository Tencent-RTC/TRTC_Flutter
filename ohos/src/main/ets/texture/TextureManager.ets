// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

import { TextureRegistry } from '@ohos/flutter_ohos/src/main/ets/view/TextureRegistry';

export interface TextureEntry {
  textureId: number;
  surfaceId: number;
}

export class TextureManager {
  private static readonly DEFAULT_BACKGROUND_COLOR = 0xFF000000;

  private textureRegistry: TextureRegistry;
  private entries: Map<number, TextureEntry> = new Map();

  constructor(textureRegistry: TextureRegistry) {
    this.textureRegistry = textureRegistry;
  }

  createTexture(): TextureEntry {
    const textureId: number = this.textureRegistry.getTextureId();
    const surfaceId: number =
      this.textureRegistry.registerTexture(textureId).getSurfaceId();
    this.textureRegistry.setTextureBackGroundColor(
      textureId, TextureManager.DEFAULT_BACKGROUND_COLOR);
    const entry: TextureEntry = { textureId: textureId, surfaceId: surfaceId };
    this.entries.set(textureId, entry);
    return entry;
  }

  getEntry(textureId: number): TextureEntry | undefined {
    return this.entries.get(textureId);
  }

  getTextureIds(): number[] {
    const ids: number[] = [];
    for (const id of this.entries.keys()) {
      ids.push(id);
    }
    return ids;
  }

  setRenderSize(textureId: number, width: number, height: number): void {
    this.textureRegistry.setTextureBufferSize(textureId, width, height);
  }

  destroyTexture(textureId: number): void {
    if (this.entries.delete(textureId)) {
      this.textureRegistry.unregisterTexture(textureId);
    }
  }

  release(): void {
    for (const textureId of this.entries.keys()) {
      this.textureRegistry.unregisterTexture(textureId);
    }
    this.entries.clear();
  }
}
