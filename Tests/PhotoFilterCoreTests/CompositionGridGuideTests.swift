import CoreImage
import SwiftUI
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CompositionGridGuideTests: XCTestCase {
    private func sampleImage() -> CIImage {
        CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 90, height: 60))
    }

    func testGridStartsHiddenAndToggleUpdatesTitles() {
        let model = PhotoEditorModel(original: sampleImage())

        XCTAssertFalse(model.showsCompositionGrid)
        XCTAssertEqual(model.compositionGridButtonTitle, "삼분할 격자")
        XCTAssertEqual(model.compositionGridStatusText, "삼분할 격자 꺼짐")

        XCTAssertTrue(model.toggleCompositionGrid())
        XCTAssertTrue(model.showsCompositionGrid)
        XCTAssertEqual(model.compositionGridButtonTitle, "✓ 삼분할 격자")
        XCTAssertEqual(model.compositionGridAccessibilityText, "삼분할 격자 가이드 끄기, 지금 켜져 있어요")
        XCTAssertTrue(model.accessibilitySummaryText.contains("삼분할 격자 켜짐"))

        XCTAssertFalse(model.toggleCompositionGrid())
        XCTAssertFalse(model.showsCompositionGrid)
    }

    func testGridVisibilityPersistsAcrossModels() throws {
        let suiteName = "CompositionGridGuideTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let model = PhotoEditorModel(original: sampleImage(), defaults: defaults)
        model.setShowsCompositionGrid(true)

        let restored = PhotoEditorModel(original: sampleImage(), defaults: defaults)
        XCTAssertTrue(restored.showsCompositionGrid)

        let explicit = PhotoEditorModel(original: sampleImage(), showsCompositionGrid: false, defaults: defaults)
        XCTAssertFalse(explicit.showsCompositionGrid)
    }

    func testGuidePathCoversThirdsOfCanvas() {
        let rect = CGRect(x: 0, y: 0, width: 90, height: 60)
        let path = CompositionGridGuide().path(in: rect)

        XCTAssertFalse(path.isEmpty)
        XCTAssertEqual(path.boundingRect.minX, 0, accuracy: 0.001)
        XCTAssertEqual(path.boundingRect.maxX, 90, accuracy: 0.001)
        XCTAssertEqual(path.boundingRect.minY, 0, accuracy: 0.001)
        XCTAssertEqual(path.boundingRect.maxY, 60, accuracy: 0.001)
    }
}
