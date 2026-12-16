/// The Richmat 6E command frame Saatva's bases speak: `6E 01 side code sum8`.
/// See docs/protocol.md. Every frame this file builds is checked against the
/// tested vectors in Tests/.
public enum Side: UInt8, Sendable, CaseIterable {
    case left = 0x00
    case right = 0x01
}

public enum Frame {
    static let header: [UInt8] = [0x6E, 0x01]

    /// One command frame. The side byte only means something on a split-top
    /// installation; everywhere else it stays `left` (0x00).
    public static func make(code: UInt8, side: Side = .left) -> [UInt8] {
        var bytes = header + [side.rawValue, code]
        bytes.append(sum8(bytes))
        return bytes
    }

    /// The low byte of the sum of every byte before it.
    public static func sum8(_ bytes: [UInt8]) -> UInt8 {
        UInt8(truncatingIfNeeded: bytes.reduce(0) { $0 + Int($1) })
    }
}
