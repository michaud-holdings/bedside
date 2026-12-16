/// Every button the bases have. Codes are from docs/protocol.md.
public enum Command: String, Sendable, CaseIterable {
    // Adjustable Base and Adjustable Base Plus
    case headUp, headDown, feetUp, feetDown
    case flat, zeroGravity, antiSnore
    case memory1Save, memory1Recall, memory2Save, memory2Recall
    // Adjustable Base Plus only
    case tv
    case massageHeadUp, massageHeadDown, massageFootUp, massageFootDown
    case massageToggle, massageMode, massageTimer10, massageTimer20
    case lightToggle

    public var code: UInt8 {
        switch self {
        case .headUp: 0x24
        case .headDown: 0x25
        case .feetUp: 0x26
        case .feetDown: 0x27
        case .flat: 0x31
        case .zeroGravity: 0x45
        case .antiSnore: 0x46
        case .memory1Save: 0x2B
        case .memory2Save: 0x2C
        case .memory1Recall: 0x2E
        case .memory2Recall: 0x2F
        case .tv: 0x58
        case .massageHeadUp: 0x4C
        case .massageHeadDown: 0x4D
        case .massageFootUp: 0x4E
        case .massageFootDown: 0x4F
        case .massageToggle: 0x5D
        case .massageMode: 0x48
        case .massageTimer10: 0x5F
        case .massageTimer20: 0x63
        case .lightToggle: 0x3C
        }
    }

    /// Motors move only while their frame keeps arriving: the app must
    /// repeat it every `Timing.motorRepeatMilliseconds` while the button is
    /// held. They are written without a response.
    public var isMotor: Bool { (0x24...0x27).contains(code) }

    /// On a split-top base these go to one side (or both, as two frames);
    /// everything else is shared.
    public var isPerHead: Bool { [0x24, 0x25, 0x4C, 0x4D].contains(code) }

    /// Only the Adjustable Base Plus has these.
    public var needsPlus: Bool {
        switch self {
        case .tv, .massageHeadUp, .massageHeadDown, .massageFootUp,
             .massageFootDown, .massageToggle, .massageMode,
             .massageTimer10, .massageTimer20, .lightToggle:
            true
        default:
            false
        }
    }

    /// Motor frames go without a response; everything else with one.
    public var writeWithResponse: Bool { !isMotor }
}

public enum Timing {
    public static let motorRepeatMilliseconds = 100
}
