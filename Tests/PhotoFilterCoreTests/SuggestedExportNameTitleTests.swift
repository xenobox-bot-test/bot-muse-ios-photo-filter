import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SuggestedExportNameTitleTests: XCTestCase {
    func testButtonShowsSuggestedName() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.sunset)
        XCTAssertEqual(model.suggestedExportNameButtonTitle, "필터 이름으로 photo-sunset")
    }
}
