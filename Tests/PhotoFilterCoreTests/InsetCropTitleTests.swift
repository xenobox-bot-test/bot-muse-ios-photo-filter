import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class InsetCropTitleTests: XCTestCase {
    func testInsetCropButtonShowsResultSize() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 10, height: 5)))
        XCTAssertEqual(model.insetCropButtonTitle, "여백 크롭 8×4")
    }
}
