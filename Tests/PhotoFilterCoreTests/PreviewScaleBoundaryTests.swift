import CoreGraphics
import XCTest
@testable import PhotoFilterCore

final class PreviewScaleBoundaryTests: XCTestCase {
    func testNonFiniteExtentDoesNotScale() {
        let policy = ImageMemoryPolicy(maxPreviewDimension: 100)
        XCTAssertEqual(policy.previewScale(for: CGRect(x: 0, y: 0, width: CGFloat.nan, height: 50)), 1)
        XCTAssertEqual(policy.previewScale(for: CGRect(x: 0, y: 0, width: CGFloat.infinity, height: 50)), 1)
    }

    func testNegativeSizeExtentIsStandardized() {
        let policy = ImageMemoryPolicy(maxPreviewDimension: 100)
        XCTAssertEqual(policy.previewScale(for: CGRect(x: 200, y: 100, width: -200, height: -100)), 0.5, accuracy: 0.001)
    }

    func testSmallExtentDoesNotUpscale() {
        XCTAssertEqual(ImageMemoryPolicy(maxPreviewDimension: 100).previewScale(for: CGRect(x: 0, y: 0, width: 50, height: 25)), 1)
    }
}
