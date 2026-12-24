import XCTest
@testable import PhotoFilterCore

final class LibraryAccessibilitySummaryTests: XCTestCase {
    func testPresetAccessibilitySummaryText() {
        let preset = CustomPreset(name: "따뜻함", settings: FilterSettings(exposure: 0.2, contrast: 1.1, saturation: 1.3))
        XCTAssertEqual(preset.accessibilitySummaryText, "프리셋 따뜻함, 노출 0.2, 대비 1.1, 채도 1.3")
    }

    func testPhotoAccessibilitySummaryTextWithTags() {
        let photo = PhotoItem(title: "바다", album: "여행", tags: ["Sea", "beach"])
        XCTAssertEqual(photo.accessibilitySummaryText, "사진 바다, 앨범 여행, 태그 beach, sea")
    }

    func testPhotoAccessibilitySummaryTextWithoutTags() {
        let photo = PhotoItem(title: "산", album: "여행")
        XCTAssertEqual(photo.accessibilitySummaryText, "사진 산, 앨범 여행, 태그 없음")
    }
}
