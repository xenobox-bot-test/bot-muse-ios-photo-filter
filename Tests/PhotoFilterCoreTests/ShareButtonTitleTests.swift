import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShareButtonTitleTests: XCTestCase {
    func testShareButtonShowsCurrentFilter() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.sunset, intensity: 0.5)
        XCTAssertEqual(model.shareButtonTitle, "설정 공유 현재 필터: 노을 50%")
    }
}
