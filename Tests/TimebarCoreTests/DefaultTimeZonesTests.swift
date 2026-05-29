import XCTest

@testable import TimebarCore

final class DefaultTimeZonesTests: XCTestCase {
    func testSeededRowsAreGlobalAnchors() {
        let seeded = DefaultTimeZones.entries.dropFirst().map(\.displayName)
        XCTAssertEqual(seeded, ["San Francisco", "New York", "London", "Tokyo"])
    }

    func testHomeDefaultsToCurrentSystemTimeZone() throws {
        let home = try XCTUnwrap(DefaultTimeZones.entries.first)
        XCTAssertEqual(home.timeZoneIdentifier, TimeZone.current.identifier)
        XCTAssertEqual(home.id, DefaultTimeZones.homeID)
        XCTAssertTrue(home.isHome)
        XCTAssertFalse(home.isRemovable)
    }

    func testMakeHomeDerivesCityNameFromIdentifier() throws {
        let chicago = try XCTUnwrap(TimeZone(identifier: "America/Chicago"))
        let home = DefaultTimeZones.makeHome(for: chicago)
        XCTAssertEqual(home.displayName, "Chicago")
        XCTAssertEqual(home.timeZoneIdentifier, "America/Chicago")
        XCTAssertEqual(home.id, DefaultTimeZones.homeID)
        XCTAssertTrue(home.isHome)
    }

    func testAllDefaultIdentifiersResolveInFoundation() {
        for entry in DefaultTimeZones.entries {
            XCTAssertNotNil(TimeZone(identifier: entry.timeZoneIdentifier), entry.timeZoneIdentifier)
        }
    }
}
