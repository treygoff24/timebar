import XCTest

@testable import TimebarCore

final class TimeFormattingTests: XCTestCase {
    func testTwelveHourStringForChicagoTenAM() throws {
        let chicago = try XCTUnwrap(TimeZone(identifier: "America/Chicago"))
        let calendar = Calendar.gregorian(timeZone: chicago)
        let date = try XCTUnwrap(
            calendar.date(
                from: DateComponents(
                    timeZone: chicago,
                    year: 2_026,
                    month: 5,
                    day: 28,
                    hour: 10
                )))

        XCTAssertEqual(
            TimeFormatting.timeString(for: date, in: chicago, usesTwentyFourHourClock: false),
            "10:00am"
        )
    }

    func testTwentyFourHourStringForChicagoTenAM() throws {
        let chicago = try XCTUnwrap(TimeZone(identifier: "America/Chicago"))
        let calendar = Calendar.gregorian(timeZone: chicago)
        let date = try XCTUnwrap(
            calendar.date(
                from: DateComponents(
                    timeZone: chicago,
                    year: 2_026,
                    month: 5,
                    day: 28,
                    hour: 10
                )))

        XCTAssertEqual(
            TimeFormatting.timeString(for: date, in: chicago, usesTwentyFourHourClock: true),
            "10:00"
        )
    }

    func testDateStringUsesRequestedTimezone() throws {
        let london = try XCTUnwrap(TimeZone(identifier: "Europe/London"))
        let calendar = Calendar.gregorian(timeZone: london)
        let date = try XCTUnwrap(
            calendar.date(
                from: DateComponents(
                    timeZone: london,
                    year: 2_026,
                    month: 5,
                    day: 28,
                    hour: 16
                )))

        XCTAssertEqual(TimeFormatting.dateString(for: date, in: london), "Thu, May 28")
    }

    func testLondonAbbreviationIsNonEmpty() throws {
        let london = try XCTUnwrap(TimeZone(identifier: "Europe/London"))
        let calendar = Calendar.gregorian(timeZone: london)
        let date = try XCTUnwrap(
            calendar.date(
                from: DateComponents(
                    timeZone: london,
                    year: 2_026,
                    month: 5,
                    day: 28,
                    hour: 16
                )))

        XCTAssertFalse(TimeFormatting.abbreviation(for: date, in: london).isEmpty)
    }
}
