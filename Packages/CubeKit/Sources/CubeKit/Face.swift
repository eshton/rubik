/// The six faces of the cube.
///
/// A `Face` value doubles as a *color identity*: in the solved state every
/// sticker on the U face is `.U`, every sticker on the R face is `.R`, and so
/// on. The scanner maps physical colors onto these six cases; the renderer maps
/// them back to real colors. The raw value (0…5) is also the absolute facelet
/// index of that face's center sticker's face-block, matching the Kociemba
/// `U R F D L B` ordering used throughout CubeKit.
public enum Face: Int, CaseIterable, Sendable, Hashable {
    case U = 0
    case R = 1
    case F = 2
    case D = 3
    case L = 4
    case B = 5

    /// Single-letter Singmaster label, e.g. `"U"`.
    public var letter: String {
        switch self {
        case .U: return "U"
        case .R: return "R"
        case .F: return "F"
        case .D: return "D"
        case .L: return "L"
        case .B: return "B"
        }
    }

    /// Parse a single-letter face label (case-sensitive uppercase).
    public init?(letter: Character) {
        switch letter {
        case "U": self = .U
        case "R": self = .R
        case "F": self = .F
        case "D": self = .D
        case "L": self = .L
        case "B": self = .B
        default: return nil
        }
    }
}
