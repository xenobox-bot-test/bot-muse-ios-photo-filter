import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class FullResetTitleTests: XCTestCase {
    func testFullResetButtonShowsCurrentFilter() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.fullResetButtonTitle, "초기화")
        model.applyPreset(.sunset)
        XCTAssertEqual(model.fullResetButtonTitle, "초기화 현재 필터: 노을")
    }
}
