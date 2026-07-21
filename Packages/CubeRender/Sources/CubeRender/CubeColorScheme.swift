import CubeKit

/// A platform-neutral RGB triple (each channel 0…1), so the color scheme can be
/// unit-tested without importing UIKit/AppKit. Bridged to a `UIColor`/`NSColor`
/// in the SceneKit layer.
public struct RGBColor: Equatable, Sendable {
    public let red: Double
    public let green: Double
    public let blue: Double

    public init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }
}

/// Maps each `Face` (color identity) to a display color.
public struct CubeColorScheme: Sendable {
    public var colors: [Face: RGBColor]

    public init(colors: [Face: RGBColor]) {
        self.colors = colors
    }

    /// Color for a face, falling back to black if unmapped.
    public func color(for face: Face) -> RGBColor {
        colors[face] ?? RGBColor(red: 0, green: 0, blue: 0)
    }

    /// The standard Western scheme: white top, yellow bottom, green front,
    /// blue back, red right, orange left. This is the MVP default (white cross).
    public static let western = CubeColorScheme(colors: [
        .U: RGBColor(red: 0.95, green: 0.95, blue: 0.95),  // white
        .D: RGBColor(red: 1.00, green: 0.84, blue: 0.00),  // yellow
        .F: RGBColor(red: 0.00, green: 0.61, blue: 0.28),  // green
        .B: RGBColor(red: 0.00, green: 0.27, blue: 0.68),  // blue
        .R: RGBColor(red: 0.72, green: 0.07, blue: 0.20),  // red
        .L: RGBColor(red: 1.00, green: 0.35, blue: 0.00),  // orange
    ])
}
