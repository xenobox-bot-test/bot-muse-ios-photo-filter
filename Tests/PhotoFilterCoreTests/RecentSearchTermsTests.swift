import XCTest
@testable import PhotoFilterCore

@MainActor
final class RecentSearchTermsTests: XCTestCase {
    func testRecordDeduplicatesCapsAndPersists() {
        let defaults = UserDefaults(suiteName: "RecentSearchTermsTests.record")!
        defaults.removePersistentDomain(forName: "RecentSearchTermsTests.record")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "recent-search")
        for term in ["warm", "mono", "WARM", "tree", "sea", "sky", "sun"] {
            model.setSearchText(term)
            model.recordCurrentSearchTerm()
        }
        XCTAssertEqual(model.recentSearchTerms, ["sun", "sky", "sea", "tree", "WARM"])
        XCTAssertEqual(FavoritePresetModel(defaults: defaults, storageKey: "recent-search").recentSearchTerms, model.recentSearchTerms)
        XCTAssertEqual(model.recentSearchTermButtonTitle("sun"), "✓ sun")
        XCTAssertEqual(model.clearRecentSearchTerms(), 5)
        XCTAssertTrue(FavoritePresetModel(defaults: defaults, storageKey: "recent-search").recentSearchTerms.isEmpty)
    }

    func testCorruptedStoredTermsAreSanitized() {
        let defaults = UserDefaults(suiteName: "RecentSearchTermsTests.corrupted")!
        defaults.removePersistentDomain(forName: "RecentSearchTermsTests.corrupted")
        defaults.set(["  warm ", "", "WARM", "mono", "tree", "sea", "sky", "sun"], forKey: "recent-search-recent-search-terms")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "recent-search")
        XCTAssertEqual(model.recentSearchTerms, ["warm", "mono", "tree", "sea", "sky"])
        model.setSearchText("   ")
        XCTAssertEqual(model.recordCurrentSearchTerm(), model.recentSearchTerms)
    }
}
