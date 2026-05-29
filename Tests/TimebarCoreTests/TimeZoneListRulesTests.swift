import XCTest

@testable import TimebarCore

final class TimeZoneListRulesTests: XCTestCase {
    func testRejectsCanonicalHomeDuplicateByTupleEvenWithFreshId() {
        let home = DefaultTimeZones.home
        let duplicate = TimeZoneEntry(
            displayName: home.displayName,
            subtitle: "Any subtitle",
            timeZoneIdentifier: home.timeZoneIdentifier
        )
        XCTAssertTrue(TimeZoneListRules.isHomeEquivalent(duplicate))
        XCTAssertFalse(TimeZoneListRules.canAdd(duplicate, to: DefaultTimeZones.entries))
    }

    func testRejectsHomeDuplicateByID() {
        let duplicate = TimeZoneEntry(
            displayName: "Different Label",
            subtitle: "Different Subtitle",
            timeZoneIdentifier: "Asia/Tokyo",
            id: DefaultTimeZones.home.id
        )
        XCTAssertTrue(TimeZoneListRules.isHomeEquivalent(duplicate))
        XCTAssertFalse(TimeZoneListRules.canAdd(duplicate, to: DefaultTimeZones.entries))
    }

    func testRejectsAnyEntryMarkedHome() {
        let duplicate = TimeZoneEntry(
            displayName: "Chicago",
            subtitle: "United States, Illinois",
            timeZoneIdentifier: "America/Chicago",
            isHome: true
        )
        XCTAssertTrue(TimeZoneListRules.isHomeEquivalent(duplicate))
        XCTAssertFalse(TimeZoneListRules.canAdd(duplicate, to: DefaultTimeZones.entries))
    }

    func testAllowsSameTimezoneWhenCityLabelDiffers() {
        // Same zone as the pinned home, but a clearly different label — allowed,
        // because it is not home-equivalent (different display name, fresh id).
        let sibling = TimeZoneEntry(
            displayName: "Sibling City",
            subtitle: "Elsewhere",
            timeZoneIdentifier: DefaultTimeZones.home.timeZoneIdentifier
        )
        XCTAssertTrue(TimeZoneListRules.canAdd(sibling, to: DefaultTimeZones.entries))
    }

    func testRejectsDuplicateIDs() {
        let duplicate = TimeZoneEntry(
            displayName: "Different City",
            subtitle: "Different Place",
            timeZoneIdentifier: "Asia/Tokyo",
            id: DefaultTimeZones.entries[1].id
        )
        XCTAssertFalse(TimeZoneListRules.canAdd(duplicate, to: DefaultTimeZones.entries))
    }

    func testNormalizeKeepsHomeFirstAndRemovesExtraHomeRows() {
        let home = DefaultTimeZones.home
        let rows = [
            TimeZoneEntry(displayName: "Lagos", subtitle: "Nigeria", timeZoneIdentifier: "Africa/Lagos"),
            home,
            TimeZoneEntry(  // a second home-equivalent row by tuple, with a fresh id
                displayName: home.displayName, subtitle: home.subtitle, timeZoneIdentifier: home.timeZoneIdentifier),
        ]
        let normalized = TimeZoneListRules.normalized(rows)
        XCTAssertEqual(normalized.first, home)
        XCTAssertEqual(normalized.filter { TimeZoneListRules.isHomeEquivalent($0) }.count, 1)
        XCTAssertTrue(normalized.contains { $0.displayName == "Lagos" })
    }
}
