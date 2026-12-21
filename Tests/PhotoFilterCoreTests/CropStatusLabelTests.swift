import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CropStatusLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultCropStatusText() {
        XCTAssertEqual(makeModel().cropStatusText, "크롭 없음")
    }

    func testCropStatusTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.cropStatusText, "크롭 적용")
    }

    func testCropStatusTextAfterClearCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.1)
        model.clearCrop()
        XCTAssertEqual(model.cropStatusText, "크롭 없음")
    }
}
