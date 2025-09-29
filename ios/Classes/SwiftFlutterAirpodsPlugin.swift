import CoreMotion
import Flutter
import UIKit

struct DeviceMotionDataCodable: Codable {
    let quaternionX: Double
    let quaternionY: Double
    let quaternionZ: Double
    let quaternionW: Double
    let pitch: Double
    let roll: Double
    let yaw: Double
    let gravityX: Double
    let gravityY: Double
    let gravityZ: Double
    let rotationRateX: Double
    let rotationRateY: Double
    let rotationRateZ: Double
    let accelerationX: Double
    let accelerationY: Double
    let accelerationZ: Double
    let magneticFieldX: Double
    let magneticFieldY: Double
    let magneticFieldZ: Double
    let magneticFieldAccuracy: Int32
    let heading: Double

    init(deviceMotion: CMDeviceMotion) {
        quaternionX = deviceMotion.attitude.quaternion.x
        quaternionY = deviceMotion.attitude.quaternion.y
        quaternionZ = deviceMotion.attitude.quaternion.z
        quaternionW = deviceMotion.attitude.quaternion.w
        pitch = deviceMotion.attitude.pitch
        roll = deviceMotion.attitude.roll
        yaw = deviceMotion.attitude.yaw
        gravityX = deviceMotion.gravity.x
        gravityY = deviceMotion.gravity.y
        gravityZ = deviceMotion.gravity.z
        rotationRateX = deviceMotion.rotationRate.x
        rotationRateY = deviceMotion.rotationRate.y
        rotationRateZ = deviceMotion.rotationRate.z
        accelerationX = deviceMotion.userAcceleration.x
        accelerationY = deviceMotion.userAcceleration.y
        accelerationZ = deviceMotion.userAcceleration.z
        magneticFieldX = deviceMotion.magneticField.field.x
        magneticFieldY = deviceMotion.magneticField.field.y
        magneticFieldZ = deviceMotion.magneticField.field.z
        magneticFieldAccuracy = deviceMotion.magneticField.accuracy.rawValue
        heading = deviceMotion.heading
    }
}

enum ConnectionStatus: String {
    case connected = "connected"
    case disconnected = "disconnected"
}

public class SwiftFlutterAirpodsPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let motionEventChannel = FlutterEventChannel(
            name: "flutter_airpods.motion",
            binaryMessenger: registrar.messenger()
        )
        motionEventChannel.setStreamHandler(AirPodsDeviceMotionStreamHandler())
        let statusEventChannel = FlutterEventChannel(
            name: "flutter_airpods.status",
            binaryMessenger: registrar.messenger()
        )
        statusEventChannel.setStreamHandler(
            AirPodsConnectionStatusStreamHandler()
        )
    }
}

class AirPodsDeviceMotionStreamHandler: NSObject, FlutterStreamHandler,
    CMHeadphoneMotionManagerDelegate
{
    let airpods = CMHeadphoneMotionManager()

    override init() {
        super.init()
        airpods.delegate = self
        guard airpods.isDeviceMotionAvailable else {
            return
        }
    }

    func onListen(
        withArguments arguments: Any?,
        eventSink events: @escaping FlutterEventSink
    )
        -> FlutterError?
    {
        airpods.startDeviceMotionUpdates(to: OperationQueue.current!) {
            motion,
            error in
            guard let motion = motion, error == nil else {
                return
            }

            let encoder = JSONEncoder()
            let deviceMotionData = DeviceMotionDataCodable(deviceMotion: motion)

            guard let jsonData = try? encoder.encode(deviceMotionData),
                let jsonString = String(data: jsonData, encoding: .utf8)
            else {
                return
            }

            events(jsonString)
        }

        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        airpods.stopDeviceMotionUpdates()
        return nil
    }
}

class AirPodsConnectionStatusStreamHandler: NSObject, FlutterStreamHandler,
    CMHeadphoneMotionManagerDelegate
{
    let airpods = CMHeadphoneMotionManager()
    private var eventSink: FlutterEventSink?

    override init() {
        super.init()
        airpods.delegate = self
        guard airpods.isDeviceMotionAvailable else {
            return
        }
    }

    func onListen(
        withArguments arguments: Any?,
        eventSink events: @escaping FlutterEventSink
    )
        -> FlutterError?
    {
        self.eventSink = events
        airpods.startConnectionStatusUpdates()
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        airpods.stopConnectionStatusUpdates()
        self.eventSink = nil
        return nil
    }

    public func headphoneMotionManagerDidConnect(
        _ manager: CMHeadphoneMotionManager
    ) {
        eventSink?(ConnectionStatus.connected.rawValue)
    }

    public func headphoneMotionManagerDidDisconnect(
        _ manager: CMHeadphoneMotionManager
    ) {
        eventSink?(ConnectionStatus.disconnected.rawValue)
    }
}
