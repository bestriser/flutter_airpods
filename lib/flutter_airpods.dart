import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_airpods/models/connection_status.dart';
import 'package:flutter_airpods/models/device_motion_data.dart';

/// API for accessing information about the currently connected airpods.
class FlutterAirpods {
  /// The getAirPodsDeviceMotionUpdates method allows to receive updates on the motion data of the currently connected airpods.
  static Stream<DeviceMotionData> get getAirPodsDeviceMotionUpdates {
    /// The data gets sent over the event channel.
    /// Every incoming event gets read as a JSON and then
    /// is mapped as [DeviceMotionData].
    const motionChannel = EventChannel("flutter_airpods.motion");
    return motionChannel.receiveBroadcastStream().map((event) {
      final json = jsonDecode(event);

      /// Creates a [DeviceMotionData] from a JSON.
      final deviceMotionData = DeviceMotionData.fromJson(json);

      /// Returns transformed [DeviceMotionData]
      return deviceMotionData;
    });
  }

  /// The getAirPodsConnectionStatusUpdates method allows to receive updates on the connection status of the currently connected airpods.
  static Stream<ConnectionStatus> get getAirPodsConnectionStatusUpdates {
    /// The data gets sent over the event channel.
    /// Every incoming event gets read as a String of [ConnectionStatus].
    const statusChannel = EventChannel("flutter_airpods.status");
    return statusChannel.receiveBroadcastStream().map((event) {
      return ConnectionStatus.fromName(event);
    });
  }
}
