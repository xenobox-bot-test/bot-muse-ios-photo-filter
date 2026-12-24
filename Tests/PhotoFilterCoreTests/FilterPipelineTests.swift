import CoreImage
import XCTest
@testable import PhotoFilterCore

final class FilterPipelineTests: XCTestCase {
    func testSettingsClampToSupportedRanges() {
        let settings = FilterSettings(exposure: 9, contrast: 0, saturation: 9)
        XCTAssertEqual(settings.exposure, 2)
        XCTAssertEqual(settings.contrast, 0.5)
        XCTAssertEqual(settings.saturation, 2)
    }

    func testMonoPresetRemovesSaturation() {
        XCTAssertEqual(FilterPreset.mono.settings.saturation, 0)
        XCTAssertEqual(FilterPreset.original.settings, .identity)
    }

    func testPipelinePreservesExtent() {
        let image = CIImage(color: CIColor(red: 0.5, green: 0.25, blue: 0.75))
            .cropped(to: CGRect(x: 0, y: 0, width: 16, height: 12))
        let output = FilterPipeline().apply(.vivid, to: image)
        XCTAssertEqual(output.extent, image.extent)
    }

    func testPipelineRendersCGImage() {
        let image = CIImage(color: CIColor(red: 1, green: 0, blue: 0))
            .cropped(to: CGRect(x: 0, y: 0, width: 4, height: 4))
        let output = FilterPipeline().apply(.mono, to: image)
        let rendered = CIContext().createCGImage(output, from: output.extent)
        XCTAssertEqual(rendered?.width, 4)
        XCTAssertEqual(rendered?.height, 4)
    }
}

final class StarPresetTests: XCTestCase {
    func testStarPreset() {
        XCTAssertEqual(FilterPreset.star.displayName, "별")
        XCTAssertEqual(FilterPreset.star.settings.exposure, -0.12, accuracy: 0.001)
        XCTAssertEqual(FilterPreset.star.settings.contrast, 1.22, accuracy: 0.001)
        XCTAssertEqual(FilterPreset.star.settings.saturation, 1.12, accuracy: 0.001)
    }
}

final class MoonPresetTests: XCTestCase {
    func testMoonPreset() {
        XCTAssertEqual(FilterPreset.moon.displayName, "달")
        XCTAssertEqual(FilterPreset.moon.settings.exposure, -0.08, accuracy: 0.001)
        XCTAssertEqual(FilterPreset.moon.settings.contrast, 1.14, accuracy: 0.001)
        XCTAssertEqual(FilterPreset.moon.settings.saturation, 0.92, accuracy: 0.001)
    }
}

final class SunPresetTests: XCTestCase {
    func testSunPreset() {
        XCTAssertEqual(FilterPreset.sun.displayName, "태양")
        XCTAssertEqual(FilterPreset.sun.settings.exposure, 0.18, accuracy: 0.001)
        XCTAssertEqual(FilterPreset.sun.settings.contrast, 1.12, accuracy: 0.001)
        XCTAssertEqual(FilterPreset.sun.settings.saturation, 1.28, accuracy: 0.001)
    }
}
