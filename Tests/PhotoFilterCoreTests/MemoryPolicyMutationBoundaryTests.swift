import CoreGraphics
import XCTest
@testable import PhotoFilterCore

final class MemoryPolicyMutationBoundaryTests: XCTestCase {
    func testPreviewDimensionMutationIsSanitized() {
        var policy = ImageMemoryPolicy()
        policy.maxPreviewDimension = .nan
        XCTAssertEqual(policy.maxPreviewDimension, 2048)
        policy.maxPreviewDimension = 0
        XCTAssertEqual(policy.maxPreviewDimension, 1)
    }

    func testTileDimensionMutationIsSanitized() {
        var policy = ImageMemoryPolicy()
        policy.tileDimension = .infinity
        XCTAssertEqual(policy.tileDimension, 1024)
        policy.tileDimension = -10
        XCTAssertEqual(policy.tileDimension, 1)
    }

    func testMutatedPolicyStillTiles() {
        var policy = ImageMemoryPolicy()
        policy.tileDimension = .nan
        XCTAssertEqual(policy.tileRects(for: CGRect(x: 0, y: 0, width: 100, height: 50)).count, 1)
    }
}
