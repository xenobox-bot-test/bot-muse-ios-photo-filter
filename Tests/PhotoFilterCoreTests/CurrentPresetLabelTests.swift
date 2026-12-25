import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CurrentPresetLabelTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testOriginalPresetLabel() {
        XCTAssertEqual(editor().currentPresetText, "현재 필터: 원본")
    }

    func testAppliedPresetLabel() {
        let editor = editor()
        editor.applyPreset(.sunset)
        XCTAssertEqual(editor.currentPresetText, "현재 필터: 노을")
    }

    func testManualAdjustmentLabel() {
        let editor = editor()
        editor.applyPreset(.sunset)
        editor.updateSettings { $0.exposure = 0.5 }
        XCTAssertEqual(editor.currentPresetText, "현재 필터: 직접 조정")
    }

    func testResetRestoresOriginalLabel() {
        let editor = editor()
        editor.applyPreset(.mono)
        XCTAssertEqual(editor.currentPresetText, "현재 필터: 흑백")
        XCTAssertTrue(editor.resetSettings())
        XCTAssertEqual(editor.currentPresetText, "현재 필터: 원본")
    }
}
