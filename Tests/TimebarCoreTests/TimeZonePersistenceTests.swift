import XCTest

@testable import TimebarCore

final class TimeZonePersistenceTests: XCTestCase {
    func testMissingPreferencesLoadDefaults() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let persistence = TimeZonePersistence(defaults: defaults)
        let loaded = persistence.load()
        XCTAssertEqual(loaded.entries.map(\.displayName), DefaultTimeZones.entries.map(\.displayName))
    }

    func testSaveAndLoadRoundTrip() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let persistence = TimeZonePersistence(defaults: defaults)
        var prefs = UserPreferences()
        prefs.usesTwentyFourHourClock = true
        prefs.selectedHomeDate = Date(timeIntervalSince1970: 1_777_777_777)
        prefs.entries.append(
            TimeZoneEntry(
                displayName: "Tokyo",
                subtitle: "Japan",
                timeZoneIdentifier: "Asia/Tokyo"
            ))

        persistence.save(prefs)
        let loaded = persistence.load()
        XCTAssertTrue(loaded.usesTwentyFourHourClock)
        XCTAssertEqual(loaded.selectedHomeDate, prefs.selectedHomeDate)
        XCTAssertTrue(loaded.entries.contains { $0.displayName == "Tokyo" })
    }

    func testLoadRepairsMissingHomeRow() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let persistence = TimeZonePersistence(defaults: defaults)
        persistence.save(
            UserPreferences(entries: [
                TimeZoneEntry(displayName: "Tokyo", subtitle: "Japan", timeZoneIdentifier: "Asia/Tokyo")
            ]))

        let loaded = persistence.load()
        XCTAssertEqual(loaded.entries.first, DefaultTimeZones.home)
        XCTAssertEqual(loaded.entries.first?.isHome, true)
    }

    func testLoadRepairsDuplicateHomeRows() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let persistence = TimeZonePersistence(defaults: defaults)
        let home = DefaultTimeZones.home
        persistence.save(
            UserPreferences(entries: [
                home,
                TimeZoneEntry(displayName: "Tokyo", subtitle: "Japan", timeZoneIdentifier: "Asia/Tokyo"),
                TimeZoneEntry(  // a second home-equivalent row by tuple, with a fresh id
                    displayName: home.displayName, subtitle: home.subtitle,
                    timeZoneIdentifier: home.timeZoneIdentifier),
            ]))

        let loaded = persistence.load()
        XCTAssertEqual(loaded.entries.first, DefaultTimeZones.home)
        XCTAssertEqual(loaded.entries.filter { TimeZoneListRules.isHomeEquivalent($0) }.count, 1)
    }

    func testCorruptPreferencesLoadDefaults() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        defaults.set(Data("not json".utf8), forKey: TimeZonePersistence.userPreferencesKey)

        let loaded = TimeZonePersistence(defaults: defaults).load()
        XCTAssertEqual(loaded.entries, DefaultTimeZones.entries)
        XCTAssertFalse(loaded.usesTwentyFourHourClock)
    }
}
