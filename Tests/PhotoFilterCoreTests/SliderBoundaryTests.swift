import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SliderBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testUpdateReportsSettings() {
        XCTAssertEqual(editor().updateSettings { $0.exposure = 1 }.exposure, 1)
    }

    func testUpdateReportsClamp() {
        XCTAssertEqual(editor().updateSettings { $0.contrast = 9 }.contrast, 1.5)
    }

    func testUpdateKeepsOtherSettings() {
        let settings = editor().updateSettings { $0.saturation = 0 }
        XCTAssertEqual(settings.exposure, 0)
        XCTAssertEqual(settings.contrast, 1)
    }
}
