import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ReapplyClearsExportStateTests: XCTestCase {
    func testIntensityChangeClearsStaleExportAndError() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 1)
        XCTAssertTrue(model.exportToFile(format: .png))
        XCTAssertNotNil(model.exportedPhoto)
        XCTAssertTrue(model.reapplyLastPreset(intensity: 0.5))
        XCTAssertNil(model.exportedPhoto)
        XCTAssertFalse(model.exportToFile(format: .png, directory: URL(string: "https://example.com")!))
        XCTAssertTrue(model.hasExportError)
        XCTAssertTrue(model.reapplyLastPreset(intensity: 0.25))
        XCTAssertFalse(model.hasExportError)
    }
}
