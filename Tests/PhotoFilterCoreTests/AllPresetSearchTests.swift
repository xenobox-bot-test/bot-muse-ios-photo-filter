import XCTest
@testable import PhotoFilterCore
@MainActor final class AllPresetSearchTests: XCTestCase { func testSearchByDisplayName(){let defaults=UserDefaults(suiteName:"AllPresetSearchTests")!;defaults.removePersistentDomain(forName:"AllPresetSearchTests");for p in FilterPreset.allCases{let m=FavoritePresetModel(defaults:defaults,storageKey:"audit");m.setSearchText(p.displayName);XCTAssertTrue(m.visiblePresets.contains(p),p.displayName)}} }
