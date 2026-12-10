// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

import { BinaryMessenger, MethodCall, MethodResult } from '@ohos/flutter_ohos';

export abstract class BasePlugin {

  onAttachedToEngine(messenger: BinaryMessenger): void {
  }

  onDetachedFromEngine(): void {
  }

  abstract handleMethod(call: MethodCall, result: MethodResult): void;

  getPluginName(): string | null {
    return null;
  }
}
