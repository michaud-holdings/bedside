import XCTest
@testable import BedsideKit

/// The literals the open-source project tests its Saatva support with
/// (tests/saatva_vectors.py in kristofferR/ha-adjustable-bed). If any of
/// these fail, the app would send the bed a wrong byte.
final class VectorTests: XCTestCase {
    private func hex(_ bytes: [UInt8]) -> String {
        bytes.map { String(format: "%02x", $0) }.joined()
    }

    private let left: [(Command, String)] = [
        (.headUp, "6e01002493"),
        (.headDown, "6e01002594"),
        (.feetUp, "6e01002695"),
        (.feetDown, "6e01002796"),
        (.flat, "6e010031a0"),
        (.zeroGravity, "6e010045b4"),
        (.antiSnore, "6e010046b5"),
        (.tv, "6e010058c7"),
        (.memory1Save, "6e01002b9a"),
        (.memory2Save, "6e01002c9b"),
        (.memory1Recall, "6e01002e9d"),
        (.memory2Recall, "6e01002f9e"),
        (.massageHeadUp, "6e01004cbb"),
        (.massageHeadDown, "6e01004dbc"),
        (.massageFootUp, "6e01004ebd"),
        (.massageFootDown, "6e01004fbe"),
        (.massageToggle, "6e01005dcc"),
        (.massageMode, "6e010048b7"),
        (.massageTimer10, "6e01005fce"),
        (.massageTimer20, "6e010063d2"),
        (.lightToggle, "6e01003cab"),
    ]

    private let right: [(Command, String)] = [
        (.headUp, "6e01012494"),
        (.headDown, "6e01012595"),
        (.massageHeadUp, "6e01014cbc"),
        (.massageHeadDown, "6e01014dbd"),
    ]

    func testEveryCommandIsCovered() {
        XCTAssertEqual(Set(left.map(\.0)), Set(Command.allCases))
    }

    func testLeftFrames() {
        for (command, expected) in left {
            XCTAssertEqual(hex(Frame.make(code: command.code)), expected, "\(command)")
        }
    }

    func testRightFrames() {
        for (command, expected) in right {
            XCTAssertEqual(hex(Frame.make(code: command.code, side: .right)), expected, "\(command)")
        }
    }
}

final class InstallationTests: XCTestCase {
    private func hex(_ frames: [[UInt8]]) -> [String] {
        frames.map { $0.map { String(format: "%02x", $0) }.joined() }
    }

    func testPlainBaseHasNoPlusButtons() {
        for install in [Installation.baseStandard, .baseSplit] {
            for command in Command.allCases where command.needsPlus {
                XCTAssertTrue(install.frames(for: command).isEmpty, "\(install) \(command)")
            }
        }
    }

    func testSplitTopSendsHeadToBothSidesAsTwoFrames() {
        XCTAssertEqual(hex(Installation.plusSplitTop.frames(for: .headUp)),
                       ["6e01002493", "6e01012494"])
        XCTAssertEqual(hex(Installation.plusSplitTop.frames(for: .headUp, side: .right)),
                       ["6e01012494"])
    }

    func testSplitTopSharesTheFeet() {
        XCTAssertEqual(hex(Installation.plusSplitTop.frames(for: .feetUp, side: .right)),
                       ["6e01002695"])
    }

    func testTwoReceiverInstallsNeverUseTheSideByte() {
        XCTAssertEqual(hex(Installation.plusSplit.frames(for: .headUp, side: .right)),
                       ["6e01002493"])
        XCTAssertEqual(Installation.plusSplit.receiverCount, 2)
    }

    func testMotorsAreHeldAndWrittenWithoutResponse() {
        for command in Command.allCases {
            XCTAssertEqual(command.isMotor,
                           [.headUp, .headDown, .feetUp, .feetDown].contains(command))
            XCTAssertEqual(command.writeWithResponse, !command.isMotor)
        }
        XCTAssertEqual(Timing.motorRepeatMilliseconds, 100)
    }
}
