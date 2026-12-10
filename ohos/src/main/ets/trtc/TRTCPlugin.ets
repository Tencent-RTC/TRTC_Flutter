// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

import {
  MethodCall,
  MethodResult,
} from '@ohos/flutter_ohos';
import { TextureRegistry } from '@ohos/flutter_ohos/src/main/ets/view/TextureRegistry';
import { BasePlugin } from '../BasePlugin';
import { TextureManager } from '../texture/TextureManager';

export class TRTCPlugin extends BasePlugin {
  private static readonly NAMESPACE = 'trtcPlugin';

  private textureManager: TextureManager;

  private snapshotDefaultDirectory: string | null = null;

  constructor(textureRegistry: TextureRegistry) {
    super();
    this.textureManager = new TextureManager(textureRegistry);
  }

  setSnapshotDefaultDirectory(dir: string): void {
    this.snapshotDefaultDirectory = dir;
  }

  getPluginName(): string | null {
    return TRTCPlugin.NAMESPACE;
  }

  onDetachedFromEngine(): void {
    this.textureManager.release();
  }

  handleMethod(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case 'trtcPlugin.createTexture':
        this.createTexture(result);
        break;
      case 'trtcPlugin.setRenderSize':
        this.setRenderSize(call, result);
        break;
      case 'trtcPlugin.destroyTexture':
        this.destroyTexture(call, result);
        break;
      case 'trtcPlugin.handleSnapshotPath': {
        const path: string | null = call.argument('path');
        if (path == null || path.length === 0) {
          result.success(this.snapshotDefaultDirectory);
        } else {
          result.success(path);
        }
        break;
      }
      default:
        result.notImplemented();
        break;
    }
  }

  private createTexture(result: MethodResult): void {
    const entry = this.textureManager.createTexture();
    result.success(new Map<string, number>([
      ['textureId', entry.textureId],
      ['surfaceId', entry.surfaceId],
    ]));
  }

  private setRenderSize(call: MethodCall, result: MethodResult): void {
    const textureId: number | null = call.argument('textureId');
    const width: number | null = call.argument('width');
    const height: number | null = call.argument('height');
    if (typeof textureId !== 'number' || typeof width !== 'number' ||
      typeof height !== 'number') {
      result.error('INVALID_ARGUMENT',
        'setRenderSize requires numeric textureId, width and height', null);
      return;
    }
    if (width <= 0 || height <= 0) {
      result.error('INVALID_ARGUMENT',
        'setRenderSize requires positive width and height', null);
      return;
    }
    this.textureManager.setRenderSize(textureId, width, height);
    result.success(null);
  }

  private destroyTexture(call: MethodCall, result: MethodResult): void {
    const textureId: number | null = call.argument('textureId');
    if (typeof textureId !== 'number') {
      result.error('INVALID_ARGUMENT',
        'destroyTexture requires numeric textureId', null);
      return;
    }
    this.textureManager.destroyTexture(textureId);
    result.success(null);
  }
}
