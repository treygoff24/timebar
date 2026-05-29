import XCTest

@testable import Timebar
@testable import TimebarCore

@MainActor
final class TimebarStoreTests: XCTestCase {
    func testCannotRemoveHome() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let store = TimebarStore(persistence: TimeZonePersistence(defaults: defaults))
        store.removeEntry(id: DefaultTimeZones.home.id)
        XCTAssertEqual(store.preferences.entries.first, DefaultTimeZones.home)
    }

    func testAddRejectsHomeEquivalentButAllowsSharedTimezoneCity() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let store = TimebarStore(persistence: TimeZonePersistence(defaults: defaults))
        let home = DefaultTimeZones.home

        // Re-adding the home city (same label + zone) is rejected...
        store.addEntry(
            TimeZoneEntry(
                displayName: home.displayName, subtitle: home.subtitle, timeZoneIdentifier: home.timeZoneIdentifier))
        // ...but a different city that happens to share the home's zone is allowed.
        store.addEntry(
            TimeZoneEntry(
                displayName: "Shared Zone City", subtitle: "Elsewhere", timeZoneIdentifier: home.timeZoneIdentifier))

        XCTAssertEqual(store.preferences.entries.filter { TimeZoneListRules.isHomeEquivalent($0) }.count, 1)
        XCTAssertTrue(store.preferences.entries.contains { $0.displayName == "Shared Zone City" })
    }

    func testMoveKeepsHomeAtIndexZeroAndPersists() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let persistence = TimeZonePersistence(defaults: defaults)
        let store = TimebarStore(persistence: persistence)
        store.moveEntries(from: IndexSet(integer: 0), to: store.preferences.entries.count)
        XCTAssertEqual(store.preferences.entries.first, DefaultTimeZones.home)
        XCTAssertEqual(persistence.load().entries.first, DefaultTimeZones.home)
    }

    func testMoveEntryBoundariesKeepHomePinnedAndPersistOrder() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let persistence = TimeZonePersistence(defaults: defaults)
        let store = TimebarStore(persistence: persistence)

        let firstMovable = store.preferences.entries[1]
        store.moveEntry(id: firstMovable.id, direction: .upward)
        XCTAssertEqual(store.preferences.entries[0], DefaultTimeZones.home)
        XCTAssertEqual(store.preferences.entries[1], firstMovable)

        let secondMovable = store.preferences.entries[2]
        store.moveEntry(id: secondMovable.id, direction: .upward)
        XCTAssertEqual(store.preferences.entries[0], DefaultTimeZones.home)
        XCTAssertEqual(store.preferences.entries[1], secondMovable)

        let last = try XCTUnwrap(store.preferences.entries.last)
        store.moveEntry(id: last.id, direction: .downward)
        XCTAssertEqual(store.preferences.entries.last, last)
        XCTAssertEqual(persistence.load().entries.map(\.id), store.preferences.entries.map(\.id))
    }

    func testClockPreferencePersists() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let persistence = TimeZonePersistence(defaults: defaults)
        let store = TimebarStore(persistence: persistence)
        store.setTwentyFourHourClock(true)
        XCTAssertTrue(persistence.load().usesTwentyFourHourClock)
    }

    func testSelectedInstantLoadsFromPersistenceAndNavigationPersists() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: UUID().uuidString))
        let persistence = TimeZonePersistence(defaults: defaults)
        let savedSelection = Date(timeIntervalSince1970: 1_777_777_777)
        persistence.save(UserPreferences(selectedHomeDate: savedSelection))

        let store = TimebarStore(persistence: persistence, now: Date(timeIntervalSince1970: 1_700_000_000))
        let initialSelection = store.selectedInstant
        store.shiftSelectedHour(by: 1)

        XCTAssertNotEqual(store.selectedInstant, initialSelection)
        XCTAssertEqual(persistence.load().selectedHomeDate, store.selectedInstant)
    }
}
