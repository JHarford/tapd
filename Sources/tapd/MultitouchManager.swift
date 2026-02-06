import Foundation
import CMultitouch

/// Represents a single finger contact on the trackpad
struct TouchPoint: Identifiable {
    let id: Int32           // finger identifier
    var x: Float            // normalized 0-1
    var y: Float            // normalized 0-1
    var majorAxis: Float    // contact ellipse major
    var minorAxis: Float    // contact ellipse minor
    var size: Float         // pressure/size proxy
    var stateRaw: Int32     // raw state value for debug
}

/// Snapshot of all touches in a single frame
struct TouchFrame {
    var touches: [TouchPoint]
    var fingerCount: Int
    var timestamp: Double
}

/// Manages the connection to MultitouchSupport.framework and publishes touch data
final class MultitouchManager: ObservableObject {
    static let shared = MultitouchManager()

    @Published var currentFrame = TouchFrame(touches: [], fingerCount: 0, timestamp: 0)

    private var devices: [MTDeviceRef] = []
    private var running = false
    private var debugCounter = 0

    private init() {}

    func start() {
        guard !running else { return }
        running = true

        _sharedManager = self

        guard let unmanagedArray = MTDeviceCreateList() else {
            print("No multitouch devices found")
            return
        }
        let cfArray = unmanagedArray.takeRetainedValue()

        let count = CFArrayGetCount(cfArray)
        guard count > 0 else {
            print("No multitouch devices found")
            return
        }

        for i in 0..<count {
            if let ptr = CFArrayGetValueAtIndex(cfArray, i) {
                let device = OpaquePointer(ptr)
                devices.append(device)
            }
        }

        print("Found \(devices.count) multitouch device(s)")
        print("MTTouch struct size: \(MemoryLayout<MTTouch>.size) bytes, stride: \(MemoryLayout<MTTouch>.stride)")

        for device in devices {
            MTRegisterContactFrameCallback(device, touchCallback)
            MTDeviceStart(device, 0)
        }
    }

    func stop() {
        guard running else { return }
        running = false

        for device in devices {
            MTUnregisterContactFrameCallback(device, touchCallback)
            MTDeviceStop(device)
        }
        devices.removeAll()
        _sharedManager = nil
    }

    fileprivate func handleTouches(_ data: UnsafeMutablePointer<MTTouch>, count: Int, timestamp: Double) {
        var points: [TouchPoint] = []

        // Debug: print raw data periodically
        debugCounter += 1
        let shouldLog = (debugCounter % 30 == 0)

        if shouldLog {
            print("--- Frame: \(count) finger(s) reported by callback ---")
        }

        for i in 0..<count {
            let touch = data[i]

            if shouldLog {
                print("  finger[\(i)] id=\(touch.identifier) state=\(touch.state.rawValue) "
                    + "pos=(\(touch.normalized_x), \(touch.normalized_y)) "
                    + "axes=(\(touch.major_axis), \(touch.minor_axis)) "
                    + "size=\(touch.size)")
            }

            points.append(TouchPoint(
                id: touch.identifier,
                x: touch.normalized_x,
                y: touch.normalized_y,
                majorAxis: touch.major_axis,
                minorAxis: touch.minor_axis,
                size: touch.size,
                stateRaw: Int32(touch.state.rawValue)
            ))
        }

        // Don't filter by state — show everything the callback gives us
        let frame = TouchFrame(
            touches: points,
            fingerCount: points.count,
            timestamp: timestamp
        )

        DispatchQueue.main.async { [weak self] in
            self?.currentFrame = frame
        }
    }
}

// Global reference for C callback
private var _sharedManager: MultitouchManager?

// C callback
private let touchCallback: MTContactCallbackFunction = { device, data, nFingers, timestamp, frame in
    guard let data = data, nFingers > 0 else {
        DispatchQueue.main.async {
            _sharedManager?.currentFrame = TouchFrame(touches: [], fingerCount: 0, timestamp: timestamp)
        }
        return
    }
    _sharedManager?.handleTouches(data, count: Int(nFingers), timestamp: timestamp)
}
