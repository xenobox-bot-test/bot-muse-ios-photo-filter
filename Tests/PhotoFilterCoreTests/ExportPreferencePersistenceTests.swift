import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportPreferencePersistenceTests: XCTestCase {
    private func editor(defaults: UserDefaults) -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)), defaults: defaults)
    }

    func testExportPreferencesPersistAcrossEditors() {
        let suite = "ExportPreferencePersistenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = editor(defaults: defaults)
        XCTAssertEqual(model.jpegQuality, 0.9)
        XCTAssertEqual(model.exportBaseName, "photo-filter")
        model.setJPEGQuality(0.7)
        model.setExportBaseName("  my-photo  ")
        let restored = editor(defaults: defaults)
        XCTAssertEqual(restored.jpegQuality, 0.7)
        XCTAssertEqual(restored.exportBaseName, "my-photo")
        defaults.removePersistentDomain(forName: suite)
    }

    func testCorruptedExportPreferencesFallBackSafely() {
        let suite = "ExportPreferencePersistenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set("high", forKey: "export-jpeg-quality")
        defaults.set("   ", forKey: "export-base-name")
        let model = editor(defaults: defaults)
        XCTAssertEqual(model.jpegQuality, 0.9)
        XCTAssertEqual(model.exportBaseName, "photo-filter")
        defaults.set(2.5, forKey: "export-jpeg-quality")
        defaults.set(String(repeating: "a", count: 60), forKey: "export-base-name")
        let clamped = editor(defaults: defaults)
        XCTAssertEqual(clamped.jpegQuality, 1)
        XCTAssertEqual(clamped.exportBaseName.count, 40)
        defaults.removePersistentDomain(forName: suite)
    }
}
