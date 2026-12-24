import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ApplyCurrentBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testCurrentOriginalPreset() {
        XCTAssertEqual(editor().currentPreset, .original)
    }

    func testCurrentMonoPreset() {
        let editor = editor()
        editor.applyPreset(.mono)
        XCTAssertEqual(editor.currentPreset, .mono)
    }

    func testCurrentCustomSettings() {
        let editor = editor()
        editor.updateSettings { $0.exposure = 1 }
        XCTAssertNil(editor.currentPreset)
    }
}
