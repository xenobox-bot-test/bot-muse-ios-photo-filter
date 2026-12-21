import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RotationDegreeLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRotationDegreeText() {
        XCTAssertEqual(makeModel().rotationDegreeText, "0°")
    }

    func testRotationDegreeTextAfterRotate() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.rotationDegreeText, "90°")
    }

    func testRotationDegreeTextWrapsAfterFourRotations() {
        let model = makeModel()
        for _ in 0..<4 { model.rotate() }
        XCTAssertEqual(model.rotationDegreeText, "0°")
    }
}
