import XCTest

@testable import TimebarCore

final class TimeZoneCatalogTests: XCTestCase {
    func testSearchFindsSeededAnchorCities() {
        let catalog = TimeZoneCatalog.default
        XCTAssertEqual(catalog.search("san fr").first?.displayName, "San Francisco")
        XCTAssertEqual(catalog.search("lond").first?.displayName, "London")
        XCTAssertEqual(catalog.search("tok").first?.timeZoneIdentifier, "Asia/Tokyo")
    }

    func testSearchCanFindFoundationIdentifierFallback() {
        let catalog = TimeZoneCatalog.default
        let results = catalog.search("Asia/Tokyo")
        XCTAssertTrue(results.contains { $0.timeZoneIdentifier == "Asia/Tokyo" })
    }

    func testSearchCanFindMultiWordFoundationFallbackByCityName() {
        let catalog = TimeZoneCatalog.default

        XCTAssertTrue(
            catalog.search("Buenos Aires").contains {
                $0.displayName == "Buenos Aires"
                    && $0.timeZoneIdentifier == "America/Argentina/Buenos_Aires"
            })
        XCTAssertTrue(
            catalog.search("Los Angeles").contains {
                $0.displayName == "Los Angeles"
                    && $0.timeZoneIdentifier == "America/Los_Angeles"
            })
    }

    func testCatalogDoesNotMarkSearchResultsAsHome() throws {
        let catalog = TimeZoneCatalog.default
        let sanFrancisco = try XCTUnwrap(catalog.search("San Francisco").first)
        XCTAssertFalse(sanFrancisco.isHome)
    }

    func testFallbackExcludesPinnedHomeFromAddableResults() {
        // An empty curated set forces results to come only from the Foundation
        // identifier fallback, which must never surface the pinned home zone.
        let home = DefaultTimeZones.home
        let catalog = TimeZoneCatalog(entries: [])
        let results = catalog.search(home.timeZoneIdentifier)
        XCTAssertFalse(
            results.contains {
                $0.displayName == home.displayName && $0.timeZoneIdentifier == home.timeZoneIdentifier
            })
    }

    func testFallbackFormatsHumanDisplayNameAndRegionSubtitle() throws {
        let catalog = TimeZoneCatalog.default
        let buenosAires = try XCTUnwrap(
            catalog.search("America/Argentina/Buenos_Aires")
                .first { $0.timeZoneIdentifier == "America/Argentina/Buenos_Aires" }
        )

        XCTAssertEqual(buenosAires.displayName, "Buenos Aires")
        XCTAssertEqual(buenosAires.subtitle, "America/Argentina")
    }

    func testSearchSortsCityPrefixBeforeIdentifierFallback() {
        let catalog = TimeZoneCatalog.default
        XCTAssertEqual(catalog.search("new").first?.displayName, "New York")
    }
}
