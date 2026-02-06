import SwiftUI

/// Renders the trackpad surface with finger contacts
struct TouchVisualizationView: View {
    @ObservedObject var manager: MultitouchManager

    // Trackpad aspect ratio (~1.5:1 on modern MacBooks)
    private let trackpadAspect: CGFloat = 1.5

    var body: some View {
        VStack(spacing: 12) {
            // Finger count display
            HStack(spacing: 20) {
                ForEach(1...5, id: \.self) { n in
                    fingerIndicator(n)
                }
            }
            .padding(.top, 8)

            // Trackpad surface
            GeometryReader { geo in
                let padWidth = min(geo.size.width - 20, (geo.size.height - 20) * trackpadAspect)
                let padHeight = padWidth / trackpadAspect

                ZStack {
                    // Trackpad background
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.black.opacity(0.85))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                        )

                    // Touch points
                    ForEach(manager.currentFrame.touches) { touch in
                        touchBlob(touch: touch, padWidth: padWidth, padHeight: padHeight)
                    }
                }
                .frame(width: padWidth, height: padHeight)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // Stats + debug
            VStack(spacing: 4) {
                HStack {
                    Text("Fingers: \(manager.currentFrame.fingerCount)")
                        .font(.system(.body, design: .monospaced))
                    Spacer()
                    if let first = manager.currentFrame.touches.first {
                        Text(String(format: "Size: %.3f  Axes: %.2f/%.2f", first.size, first.majorAxis, first.minorAxis))
                            .font(.system(.caption, design: .monospaced))
                    }
                }
                // Show raw state values for each finger
                HStack {
                    Text("States: " + manager.currentFrame.touches.map { "[\($0.id):\($0.stateRaw)]" }.joined(separator: " "))
                        .font(.system(.caption2, design: .monospaced))
                    Spacer()
                }
            }
            .foregroundColor(.secondary)
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }

    private func fingerIndicator(_ n: Int) -> some View {
        let active = manager.currentFrame.fingerCount >= n
        return ZStack {
            Circle()
                .fill(active ? Color.cyan : Color.gray.opacity(0.3))
                .frame(width: 32, height: 32)
            Text("\(n)")
                .font(.system(.caption, design: .monospaced).bold())
                .foregroundColor(active ? .black : .gray)
        }
        .animation(.easeOut(duration: 0.1), value: active)
    }

    private func touchBlob(touch: TouchPoint, padWidth: CGFloat, padHeight: CGFloat) -> some View {
        // Map normalized coords to view coords
        // Touch x: 0-1 left to right, y: 0-1 bottom to top
        let cx = CGFloat(touch.x) * padWidth
        let cy = (1.0 - CGFloat(touch.y)) * padHeight  // flip Y

        // Size based on contact area — scaled down
        let baseSize: CGFloat = 10
        let majorSize = max(baseSize, CGFloat(touch.majorAxis) * 30)
        let minorSize = max(baseSize, CGFloat(touch.minorAxis) * 30)

        // Color intensity from size/pressure
        let pressure = CGFloat(min(max(touch.size, 0), 1))
        let color = Color(
            hue: 0.52 - Double(pressure) * 0.15,  // cyan → teal shift with pressure
            saturation: 0.8,
            brightness: 0.5 + Double(pressure) * 0.5
        )

        return Ellipse()
            .fill(color.opacity(0.7))
            .overlay(
                Ellipse()
                    .stroke(Color.cyan.opacity(0.9), lineWidth: 1.5)
            )
            .frame(width: majorSize, height: minorSize)
            .position(x: cx, y: cy)
            .shadow(color: .cyan.opacity(0.4), radius: 8)
    }
}
