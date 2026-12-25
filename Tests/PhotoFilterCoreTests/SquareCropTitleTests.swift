import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SquareCropTitleTests: XCTestCase {
    func testSquareCropButtonShowsSide() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.squareCropButtonTitle, "정사각 크롭 4×4")
    }
}
