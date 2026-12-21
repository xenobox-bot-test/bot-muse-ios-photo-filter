import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class MegapixelLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 2000, height: 1000)))
    }

    func testDefaultMegapixelText() {
        XCTAssertEqual(makeModel().megapixelText, "2.00MP")
    }

    func testMegapixelTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.megapixelText, "1.00MP")
    }

    func testMegapixelTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.megapixelText, "2.00MP")
    }
}
