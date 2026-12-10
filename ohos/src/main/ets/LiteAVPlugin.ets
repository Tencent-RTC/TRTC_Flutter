// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

import {
  AbilityAware,
  AbilityPluginBinding,
  FlutterPlugin,
  FlutterPluginBinding,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
} from '@ohos/flutter_ohos';
import { getTRTCShareInstance } from '@tencentcloud/liteavsdk_professional';
import { BasePlugin } from './BasePlugin';
import { TRTCPlugin } from './trtc/TRTCPlugin';

export default class LiteAVPlugin implements FlutterPlugin, MethodCallHandler, AbilityAware {

  private static readonly MAIN_METHOD_CHANNEL_NAME = 'trtc_flutter_sdk/main_method_channel';

  private static readonly NAMESPACE_SEPARATOR = '.';

  private subPlugins: Map<string, BasePlugin> = new Map();
  private mainMethodChannel: MethodChannel | null = null;

  getUniqueClassName(): string {
    return 'LiteAVPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.detachAndCleanup();

    const messenger = binding.getBinaryMessenger();
    this.mainMethodChannel = new MethodChannel(messenger, LiteAVPlugin.MAIN_METHOD_CHANNEL_NAME);

    this.registerSubPlugin(new TRTCPlugin(binding.getTextureRegistry()));

    for (const subPlugin of this.subPlugins.values()) {
      subPlugin.onAttachedToEngine(messenger);
    }

    this.mainMethodChannel.setMethodCallHandler(this);
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    this.detachAndCleanup();
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    const context = binding.getAbility().context;
    getTRTCShareInstance(context);

    const trtcPlugin = this.subPlugins.get('trtcPlugin');
    if (trtcPlugin instanceof TRTCPlugin) {
      trtcPlugin.setSnapshotDefaultDirectory(context.cacheDir);
    }
  }

  onDetachedFromAbility(): void {
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    const method = call.method;
    const sep = method.indexOf(LiteAVPlugin.NAMESPACE_SEPARATOR);
    if (sep > 0) {
      const subPlugin = this.subPlugins.get(method.substring(0, sep));
      if (subPlugin != null) {
        subPlugin.handleMethod(call, result);
        return;
      }
    }
    result.notImplemented();
  }

  private registerSubPlugin(subPlugin: BasePlugin): void {
    const pluginName = subPlugin.getPluginName();
    if (pluginName != null) {
      this.subPlugins.set(pluginName, subPlugin);
    }
  }

  private detachAndCleanup(): void {
    this.mainMethodChannel?.setMethodCallHandler(null);
    this.mainMethodChannel = null;
    for (const subPlugin of this.subPlugins.values()) {
      subPlugin.onDetachedFromEngine();
    }
    this.subPlugins.clear();
  }
}
