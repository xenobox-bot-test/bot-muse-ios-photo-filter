import Foundation
import XCTest
@testable import PhotoFilterCore

final class LegacyPersistenceMigrationTests: XCTestCase {
    func testLegacyPresetWithoutIDAndPartialSettingsDecodesWithDefaults() throws {
        let json = Data(#"[{"name":"  따뜻함  ","settings":{"exposure":0.25}}]"#.utf8)
        let presets = try JSONDecoder().decode([CustomPreset].self, from: json)
        XCTAssertEqual(presets.count, 1)
        XCTAssertEqual(presets[0].name, "따뜻함")
        XCTAssertEqual(presets[0].settings, FilterSettings(exposure: 0.25, contrast: 1, saturation: 1))
    }

    func testLegacyPhotoWithoutIDAndTagsDecodesWithDefaults() throws {
        let json = Data(#"[{"title":"바다","album":"여행"}]"#.utf8)
        let photos = try JSONDecoder().decode([PhotoItem].self, from: json)
        XCTAssertEqual(photos.count, 1)
        XCTAssertEqual(photos[0].title, "바다")
        XCTAssertEqual(photos[0].album, "여행")
        XCTAssertEqual(photos[0].tags, [])
    }

    func testDecodedPhotoTagsAreNormalized() throws {
        let json = Data(#"[{"title":"바다","album":"여행","tags":["Sea","sea","Beach"]}]"#.utf8)
        let photos = try JSONDecoder().decode([PhotoItem].self, from: json)
        XCTAssertEqual(photos[0].tags, ["beach", "sea"])
    }
}
