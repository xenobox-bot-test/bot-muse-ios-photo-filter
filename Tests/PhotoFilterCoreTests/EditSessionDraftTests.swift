import XCTest
@testable import PhotoFilterCore

@MainActor
final class EditSessionDraftTests: XCTestCase {
    private func makeStore() -> EditSessionDraftStore {
        EditSessionDraftStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("edit-drafts.json"))
    }

    func testSaveUpsertsSamePhotoAndPreservesIdentity() throws {
        let store = makeStore()
        let model = EditSessionDraftModel(store: store)
        let firstDate = Date(timeIntervalSince1970: 1_000)
        let secondDate = Date(timeIntervalSince1970: 2_000)
        XCTAssertTrue(model.saveDraft(
            photoTitle: " 바다 ",
            album: " 여행 ",
            state: EditState(settings: FilterSettings(exposure: 0.5)),
            note: " 밝게 ",
            updatedAt: firstDate
        ))
        let first = try XCTUnwrap(model.drafts.first)
        XCTAssertTrue(model.saveDraft(
            photoTitle: "바다",
            album: "여행",
            state: EditState(settings: FilterSettings(saturation: 1.4), quarterTurns: 1, presetRawValue: "vivid", presetIntensity: 0.8),
            updatedAt: secondDate
        ))
        XCTAssertEqual(model.drafts.count, 1)
        XCTAssertEqual(model.drafts.first?.id, first.id)
        XCTAssertEqual(model.drafts.first?.createdAt, firstDate)
        XCTAssertEqual(model.drafts.first?.updatedAt, secondDate)
        XCTAssertEqual(model.drafts.first?.state.quarterTurns, 1)
        XCTAssertTrue(model.drafts.first?.hasChanges == true)
        XCTAssertEqual(model.draft(photoTitle: "바다", album: "여행")?.id, first.id)
        let reloaded = EditSessionDraftModel(store: store)
        XCTAssertEqual(reloaded.drafts.first?.state.presetRawValue, "vivid")
        XCTAssertNil(reloaded.errorMessage)
    }

    func testValidationLimitAndDiscard() {
        let model = EditSessionDraftModel(store: makeStore(), maxDraftCount: 1)
        XCTAssertFalse(model.saveDraft(photoTitle: " ", album: "여행", state: EditState()))
        XCTAssertTrue(model.saveDraft(photoTitle: "바다", album: "여행", state: EditState()))
        XCTAssertFalse(model.saveDraft(photoTitle: "산", album: "여행", state: EditState()))
        XCTAssertTrue(model.saveDraft(photoTitle: "바다", album: "여행", state: EditState(settings: FilterSettings(contrast: 1.2))))
        XCTAssertEqual(model.changedCount, 1)
        XCTAssertTrue(model.discard(photoTitle: "바다", album: "여행"))
        XCTAssertTrue(model.drafts.isEmpty)
        XCTAssertFalse(model.discard(photoTitle: "바다", album: "여행"))
    }

    func testPruneRemovesOnlyOldDrafts() {
        let model = EditSessionDraftModel(store: makeStore())
        let now = Date(timeIntervalSince1970: 10_000_000)
        XCTAssertTrue(model.saveDraft(photoTitle: "오래된 사진", album: "여행", state: EditState(), updatedAt: now.addingTimeInterval(-40 * 86_400)))
        XCTAssertTrue(model.saveDraft(photoTitle: "최근 사진", album: "여행", state: EditState(), updatedAt: now.addingTimeInterval(-2 * 86_400)))
        XCTAssertEqual(model.prune(olderThanDays: 30, now: now), 1)
        XCTAssertEqual(model.drafts.map(\.photoTitle), ["최근 사진"])
        XCTAssertEqual(model.prune(olderThanDays: 30, now: now), 0)
        XCTAssertEqual(model.discardAll(), 1)
        XCTAssertTrue(model.drafts.isEmpty)
    }

    func testCorruptStoreAndLegacyDecoding() throws {
        let store = makeStore()
        try FileManager.default.createDirectory(at: store.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: store.fileURL)
        let model = EditSessionDraftModel(store: store)
        XCTAssertTrue(model.drafts.isEmpty)
        XCTAssertNotNil(model.errorMessage)
        XCTAssertFalse(model.reload())
        let json = #"[{"photoTitle":"바다","album":"여행"}]"#
        let drafts = try JSONDecoder().decode([EditSessionDraft].self, from: Data(json.utf8))
        XCTAssertEqual(drafts.first?.state, EditState())
        XCTAssertNil(drafts.first?.note)
        XCTAssertFalse(drafts.first?.hasChanges == true)
    }
}
