import XCTest
@testable import PhotoFilterCore

@MainActor
final class PrepReviewPhotoStoryTests: XCTestCase {
    func testPublishedStoryCannotBeEditedUntilUnpublished() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("stories.json")
        let model = PhotoStoryModel(store: PhotoStoryStore(fileURL: url))
        let first = PhotoItem(title: "첫 장면", album: "여행")
        let second = PhotoItem(title: "둘째 장면", album: "여행")
        let library = PhotoLibrary(photos: [first, second])
        XCTAssertTrue(model.add(title: "여름 여행"))
        let draftID = model.drafts[0].id
        XCTAssertTrue(model.appendPhoto(first.id, to: draftID))
        XCTAssertTrue(model.appendPhoto(second.id, to: draftID))
        XCTAssertTrue(model.setPublished(draftID, published: true, in: library))
        XCTAssertFalse(model.movePhoto(in: draftID, from: 1, to: 0))
        XCTAssertEqual(model.errorMessage, "공개한 이야기는 먼저 비공개로 바꿔 주세요")
        XCTAssertTrue(model.setPublished(draftID, published: false, in: library))
        XCTAssertTrue(model.movePhoto(in: draftID, from: 1, to: 0))
    }

    func testStoredPublishedEmptyStoryLoadsAsDraft() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("stories.json")
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let draft = PhotoStoryDraft(title: "빈 이야기", isPublished: true)
        try JSONEncoder().encode([draft]).write(to: url)
        let model = PhotoStoryModel(store: PhotoStoryStore(fileURL: url))
        XCTAssertFalse(model.drafts[0].isPublished)
    }
}
