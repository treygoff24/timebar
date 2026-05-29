import XCTest

@testable import TimebarCore

final class TimeConversionEngineTests: XCTestCase {
    func testMay2026ChicagoTenAMAlignment() throws {
        let chicago = try XCTUnwrap(TimeZone(identifier: "America/Chicago"))
        let calendar = Calendar.gregorian(timeZone: chicago)
        let homeDate = try XCTUnwrap(
            calendar.date(
                from: DateComponents(
                    timeZone: chicago,
                    year: 2_026,
                    month: 5,
                    day: 28,
                    hour: 10
                )))

        let engine = TimeConversionEngine(homeTimeZone: chicago)
        let slot = engine.slot(containing: homeDate)

        XCTAssertEqual(slot.hour(in: try XCTUnwrap(TimeZone(identifier: "America/Chicago"))), 10)
        XCTAssertEqual(slot.hour(in: try XCTUnwrap(TimeZone(identifier: "America/Los_Angeles"))), 8)
        XCTAssertEqual(slot.hour(in: try XCTUnwrap(TimeZone(identifier: "America/New_York"))), 11)
        XCTAssertEqual(slot.hour(in: try XCTUnwrap(TimeZone(identifier: "Europe/London"))), 16)
        // Regina (Saskatchewan) stays on CST year-round — a non-DST zone, unlike Denver below.
        XCTAssertEqual(slot.hour(in: try XCTUnwrap(TimeZone(identifier: "America/Regina"))), 9)
        XCTAssertEqual(slot.hour(in: try XCTUnwrap(TimeZone(identifier: "America/Denver"))), 9)
    }

    func testHomeDayStartsAtMidnightInChicago() throws {
        let chicago = try XCTUnwrap(TimeZone(identifier: "America/Chicago"))
        let engine = TimeConversionEngine(homeTimeZone: chicago)
        let calendar = Calendar.gregorian(timeZone: chicago)
        let selected = try XCTUnwrap(
            calendar.date(
                from: DateComponents(
                    timeZone: chicago,
                    year: 2_026,
                    month: 5,
                    day: 28,
                    hour: 10
                )))

        let slots = engine.slots(forHomeDateContaining: selected, hourCount: 24)
        XCTAssertEqual(slots.count, 24)
        XCTAssertEqual(slots.first?.hour(in: chicago), 0)
        XCTAssertEqual(slots.last?.hour(in: chicago), 23)
    }

    func testSpringForwardDayDoesNotCrashOrDuplicateAbsoluteInstants() throws {
        let newYork = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let engine = TimeConversionEngine(homeTimeZone: newYork)
        let calendar = Calendar.gregorian(timeZone: newYork)
        let selected = try XCTUnwrap(
            calendar.date(
                from: DateComponents(
                    timeZone: newYork,
                    year: 2_026,
                    month: 3,
                    day: 8,
                    hour: 12
                )))

        let slots = engine.slots(forHomeDateContaining: selected, hourCount: 24)
        let instants = slots.map(\.instant)
        XCTAssertEqual(Set(instants).count, instants.count)
        XCTAssertEqual(instants.sorted(), instants)
    }

    func testSpringForwardLabelsSkipMissingLocalHour() throws {
        let newYork = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let engine = TimeConversionEngine(homeTimeZone: newYork)
        let calendar = Calendar.gregorian(timeZone: newYork)
        let selected = try XCTUnwrap(
            calendar.date(
                from: DateComponents(
                    timeZone: newYork,
                    year: 2_026,
                    month: 3,
                    day: 8,
                    hour: 12
                )))

        let visibleHours = engine.slots(forHomeDateContaining: selected, hourCount: 5)
            .map { $0.hour(in: newYork) }
        XCTAssertEqual(visibleHours, [0, 1, 3, 4, 5])
    }

    func testFallBackLabelsRepeatAmbiguousLocalHour() throws {
        let newYork = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let engine = TimeConversionEngine(homeTimeZone: newYork)
        let calendar = Calendar.gregorian(timeZone: newYork)
        let selected = try XCTUnwrap(
            calendar.date(
                from: DateComponents(
                    timeZone: newYork,
                    year: 2_026,
                    month: 11,
                    day: 1,
                    hour: 12
                )))

        let visibleHours = engine.slots(forHomeDateContaining: selected, hourCount: 5)
            .map { $0.hour(in: newYork) }
        XCTAssertEqual(visibleHours, [0, 1, 1, 2, 3])
    }

    func testCurrentHomeHourRoundsDownInHomeTimezone() throws {
        let chicago = try XCTUnwrap(TimeZone(identifier: "America/Chicago"))
        let engine = TimeConversionEngine(homeTimeZone: chicago)
        let calendar = Calendar.gregorian(timeZone: chicago)
        let now = try XCTUnwrap(
            calendar.date(
                from: DateComponents(
                    timeZone: chicago,
                    year: 2_026,
                    month: 5,
                    day: 28,
                    hour: 10,
                    minute: 47
                )))

        let rounded = engine.currentHomeHour(now: now)
        XCTAssertEqual(calendar.component(.hour, from: rounded), 10)
        XCTAssertEqual(calendar.component(.minute, from: rounded), 0)
    }

    func testNegativeHourCountReturnsNoSlots() throws {
        let chicago = try XCTUnwrap(TimeZone(identifier: "America/Chicago"))
        let engine = TimeConversionEngine(homeTimeZone: chicago)
        XCTAssertEqual(engine.slots(forHomeDateContaining: Date(), hourCount: -1), [])
    }
}
