import XCTest
@testable import PhotoFilterCore

final class CorruptedPresetHistoryTests: XCTestCase {
    func testUnknownPresetInEditStateDecodesSafely() throws {
        let json = #"{"settings":{"exposure":0,"contrast":1,"saturation":1},"quarterTurns":0,"presetRawValue":"unknown-filter","presetIntensity":9}"#
        let state = try JSONDecoder().decode(EditState.self, from: Data(json.utf8))
        XCTAssertEqual(state.presetRawValue, "unknown-filter")
        XCTAssertEqual(state.presetIntensity, 1)
        XCTAssertNil(state.presetRawValue.flatMap(FilterPreset.init(rawValue:)))
    }

    func testEditStateRoundTripsPreset() throws {
        let state = EditState(settings: FilterPreset.vivid.settings.scaled(by: 0.5), presetRawValue: FilterPreset.vivid.rawValue, presetIntensity: 0.5)
        let decoded = try JSONDecoder().decode(EditState.self, from: JSONEncoder().encode(state))
        XCTAssertEqual(decoded, state)
    }
}
