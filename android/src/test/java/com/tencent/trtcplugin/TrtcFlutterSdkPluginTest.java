// Copyright (c) 2024 Tencent. All rights reserved.
// Author: felixyyan

package com.tencent.trtcplugin;

import org.junit.jupiter.api.Test;
import org.mockito.Mockito;

import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

public class TrtcFlutterSdkPluginTest {
    @Test
    public void onMethodCall_getPlatformVersion_returnsExpectedValue() {
        LiteAVPlugin plugin = new LiteAVPlugin();

        MethodCall call = new MethodCall("getPlatformVersion", null);
        MethodChannel.Result mockResult = Mockito.mock(MethodChannel.Result.class);
        plugin.onMethodCall(call, mockResult);

        Mockito.verify(mockResult).success("Android " + android.os.Build.VERSION.RELEASE);
    }
}
