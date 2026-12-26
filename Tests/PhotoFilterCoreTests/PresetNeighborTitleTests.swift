import XCTest
import CoreImage
@testable import PhotoFilterCore
@MainActor
final class PresetNeighborTitleTests: XCTestCase {
    func testTitles() {
        let editor = PhotoEditorModel(original: CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1)))
        XCTAssertEqual(editor.previousPresetTitle, "이전 필터")
        XCTAssertEqual(editor.nextPresetTitle, "다음 필터")
    }
}
