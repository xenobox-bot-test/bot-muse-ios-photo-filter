import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SettingsMutationBoundaryTests: XCTestCase {
    private func model() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testUpdateSettingsClampsValues() {
        let model = model()
        model.updateSettings { $0.exposure = 10; $0.contrast = 0; $0.saturation = 10 }
        XCTAssertEqual(model.settings, FilterSettings(exposure: 2, contrast: 0.5, saturation: 2))
    }

    func testUpdateSettingsReplacesNaN() {
        let model = model()
        model.updateSettings { $0.exposure = .nan; $0.contrast = .nan; $0.saturation = .nan }
        XCTAssertEqual(model.settings, .identity)
    }

    func testUpdateSettingsClearsExport() {
        let model = model()
        XCTAssertTrue(model.exportToFile(format: .png))
        model.updateSettings { $0.exposure = 0.5 }
        XCTAssertNil(model.exportedPhoto)
    }
}
