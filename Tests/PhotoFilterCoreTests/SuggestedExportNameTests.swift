import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SuggestedExportNameTests: XCTestCase {
    func testSuggestedExportNameUsesSelectedFilter() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.suggestedExportBaseName, "photo-filter")
        model.applyPreset(.sunset, intensity: 0.5)
        XCTAssertEqual(model.suggestedExportBaseName, "photo-sunset")
        XCTAssertEqual(model.useSuggestedExportBaseName(), "photo-sunset")
        XCTAssertEqual(model.exportBaseName, "photo-sunset")
    }
}
