/// The five ways a Saatva base can be installed. The person chooses; the app
/// never guesses from the Bluetooth advertisement, because a retail model
/// name does not identify a protocol.
public enum Installation: String, Sendable, CaseIterable {
    case baseStandard
    case baseSplit          // two receivers, one per side
    case plusStandard
    case plusSplit          // two receivers, one per side
    case plusSplitTop       // one receiver drives both heads

    public var isPlus: Bool {
        switch self {
        case .plusStandard, .plusSplit, .plusSplitTop: true
        case .baseStandard, .baseSplit: false
        }
    }

    /// Two receivers means two Bluetooth devices, one per side.
    public var receiverCount: Int {
        switch self {
        case .baseSplit, .plusSplit: 2
        default: 1
        }
    }

    public var isSplitTop: Bool { self == .plusSplitTop }

    public func supports(_ command: Command) -> Bool {
        isPlus || !command.needsPlus
    }

    /// The frames to write for one press of `command`.
    ///
    /// `side` matters only on a split-top base, and only for head commands:
    /// `nil` means both heads, sent as two separate frames (never an invented
    /// combined code). Everything else is one frame with side 0x00. On a
    /// two-receiver installation the side is chosen by WHICH device you
    /// write to, not by a byte, so it stays 0x00 there too.
    ///
    /// Returns nothing for a command this base does not have.
    public func frames(for command: Command, side: Side? = nil) -> [[UInt8]] {
        guard supports(command) else { return [] }
        if isSplitTop && command.isPerHead {
            let sides: [Side] = side.map { [$0] } ?? [.left, .right]
            return sides.map { Frame.make(code: command.code, side: $0) }
        }
        return [Frame.make(code: command.code)]
    }
}

/// Where to write. Both are advertised, so the bed is found by service.
public enum Gatt {
    public static let service = "0000FEE9-0000-1000-8000-00805F9B34FB"
    public static let writeCharacteristic = "D44BC439-ABFD-45A2-B575-925416129600"
}
