import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AspectCropTitleTests: XCTestCase {
    func testAspectCropButtonMarksCurrentRatio() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 16, height: 9)))
        XCTAssertEqual(model.aspectCropButtonTitle(width: 16, height: 9), "16:9 크롭")
        model.cropToAspectRatio(width: 16, height: 9)
        XCTAssertEqual(model.aspectCropButtonTitle(width: 16, height: 9), "✓ 16:9 크롭")
        XCTAssertEqual(model.aspectCropButtonTitle(width: 4, height: 3), "4:3 크롭")
    }
}
