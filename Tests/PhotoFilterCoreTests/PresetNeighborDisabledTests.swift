import XCTest
import CoreImage
@testable import PhotoFilterCore
@MainActor
final class PresetNeighborDisabledTests: XCTestCase {
    func testNoPreset() {
        let editor = PhotoEditorModel(original: CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1)))
        XCTAssertNil(editor.lastAppliedPreset)
    }
}
