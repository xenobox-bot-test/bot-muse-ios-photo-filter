import CoreImage
import Foundation
import SwiftUI

@MainActor
public final class PhotoEditorModel: ObservableObject {
    @Published public private(set) var settings: FilterSettings {
        didSet { clearExport() }
    }
    @Published public private(set) var comparisonFraction: Double
    @Published public private(set) var showsCompositionGrid: Bool
    @Published public private(set) var quarterTurns: Int {
        didSet { clearExport() }
    }
    @Published public private(set) var cropRect: CGRect? {
        didSet { clearExport() }
    }
    @Published public private(set) var jpegQuality: Double = 0.9
    @Published public private(set) var exportBaseName = "photo-filter"
    @Published public private(set) var lastExportFormatName: String?
    @Published public private(set) var exportedPhoto: ExportedPhoto?
    public var hasExportedPhoto: Bool { exportedPhoto != nil }
    public var hasExportError: Bool { exportErrorMessage != nil }
    public var clearExportErrorButtonTitle: String { exportErrorMessage == nil ? "내보내기 오류 지우기" : "내보내기 오류 지우기 \(exportErrorMessage!)" }
    public var exportErrorClearAccessibilityText: String {
        exportErrorMessage.map { "내보내기 오류 지우기, \($0)" } ?? "내보내기 오류 지우기, 오류 없음"
    }
    @Published public private(set) var exportErrorMessage: String?
    public let original: CIImage
    private var history: EditHistory
    private let exporter = ImageExporter()
    private let context = CIContext()
    private let defaults: UserDefaults?

    public init(original: CIImage, settings: FilterSettings = .identity, comparisonFraction: Double? = nil, showsCompositionGrid: Bool? = nil, defaults: UserDefaults? = nil) {
        self.original = original
        self.settings = settings
        let storedComparison = defaults?.object(forKey: "comparison-fraction") as? Double
        self.comparisonFraction = Self.clamped(comparisonFraction ?? storedComparison ?? 0.5, fallback: 0.5, range: 0...1)
        self.showsCompositionGrid = showsCompositionGrid ?? defaults?.bool(forKey: "composition-grid-visible") ?? false
        self.quarterTurns = 0
        self.cropRect = nil
        self.history = EditHistory(current: EditState(settings: settings))
        self.defaults = defaults
        if let storedQuality = defaults?.object(forKey: "export-jpeg-quality") as? Double {
            jpegQuality = Self.clamped(storedQuality, fallback: 0.9, range: 0.1...1)
        }
        if let storedName = defaults?.string(forKey: "export-base-name") {
            let trimmed = storedName.trimmingCharacters(in: .whitespacesAndNewlines)
            exportBaseName = trimmed.isEmpty ? "photo-filter" : String(trimmed.prefix(40))
        }
        if let storedFormat = defaults?.string(forKey: "export-last-format"), storedFormat == "PNG" || storedFormat == "JPEG" {
            lastExportFormatName = storedFormat
        }
    }

    private static func clamped(_ value: Double, fallback: Double, range: ClosedRange<Double>) -> Double {
        guard !value.isNaN else { return fallback }
        return min(max(value, range.lowerBound), range.upperBound)
    }

    public var canUndo: Bool { history.canUndo }
    public var undoButtonTitle: String { undoCount == 0 ? "실행 취소" : "실행 취소 \(undoCount)개" }
    public var redoButtonTitle: String { redoCount == 0 ? "다시 실행" : "다시 실행 \(redoCount)개" }
    public var undoCount: Int { history.undoCount }
    public var redoCount: Int { history.redoCount }
    public var canRedo: Bool { history.canRedo }

    public var edited: CIImage {
        exporter.transformed(original, state: currentState)
    }

    public var accessibilitySummaryText: String {
        AccessibilityText.bounded("편집 중인 사진, \(editedDimensionText), 비교 \(comparisonPercentText), \(compositionGridStatusText), \(settingsSummaryText), \(cropStatusText)")
    }

    public var comparisonPercent: Int { Int((comparisonFraction * 100).rounded()) }
    public var comparisonPercentText: String {
        "\(Int((comparisonFraction * 100).rounded()))%"
    }

    public var fullResetButtonTitle: String { hasEdits ? "초기화 \(currentPresetText)" : "초기화" }
    public var settingsResetButtonTitle: String { settings.isIdentity ? "슬라이더 초기화" : "슬라이더 초기화 \(settingsSummaryText)" }
    public var comparisonToggleButtonTitle: String { "비교 전환 \(comparisonPercentText)" }
    public var comparisonAccessibilityText: String {
        "원본 비교, \(comparisonPercentText)"
    }

    public var rotationDegreeText: String {
        "\(quarterTurns * 90)°"
    }

    public var rotateRightButtonTitle: String { quarterTurns == 0 ? "오른쪽 회전" : "오른쪽 회전 \(rotationDegreeText)" }
    public var rotateLeftButtonTitle: String { quarterTurns == 0 ? "왼쪽 회전" : "왼쪽 회전 \(rotationDegreeText)" }
    public var rotationAccessibilityText: String {
        "회전, \(rotationDegreeText)"
    }

    public var historyStatusText: String {
        switch (canUndo, canRedo) {
        case (false, false): return "편집 기록 없음"
        case (true, false): return "되돌리기 가능"
        case (false, true): return "다시 실행 가능"
        case (true, true): return "되돌리기와 다시 실행 가능"
        }
    }

    public var historyAccessibilityText: String {
        "편집 기록, \(historyStatusText)"
    }

    public var exportedShareAccessibilityText: String { AccessibilityText.bounded(exportedPhoto.map { "내보낸 사진 공유, \($0.formatName), \($0.byteCount) bytes" } ?? "내보낸 사진 공유") }
    public var shareButtonTitle: String { "설정 공유 \(currentPresetText)" }
    public var shareText: String { "\(currentPresetText), \(settingsSummaryText)" }
    public var shareAccessibilityText: String { AccessibilityText.bounded("설정 공유, \(shareText)") }
    public var settingsSummaryText: String {
        "노출 \(Self.settingsValueText(settings.exposure)) · 대비 \(Self.settingsValueText(settings.contrast)) · 채도 \(Self.settingsValueText(settings.saturation))"
    }

    private static func settingsValueText(_ value: Double) -> String {
        let formatted = String(format: "%.1f", value)
        return formatted == "-0.0" ? "0.0" : formatted
    }

    public var settingsResetAccessibilityText: String {
        settings.isIdentity ? "슬라이더 초기화, 이미 기본값이에요" : "슬라이더 초기화, 지금은 \(settingsSummaryText)"
    }

    public var resetAccessibilityText: String {
        hasEdits ? "초기화, 편집 내용이 있어요" : "초기화, 이미 기본 상태예요"
    }

    public var settingsSummaryAccessibilityText: String {
        AccessibilityText.bounded("편집 설정, \(settingsSummaryText)")
    }

    public var insetCropButtonTitle: String {
        let width = Int((original.extent.width * 0.8).rounded())
        let height = Int((original.extent.height * 0.8).rounded())
        let mark = cropRect == original.extent.insetBy(dx: original.extent.width * 0.1, dy: original.extent.height * 0.1) ? "✓ " : ""
        return "\(mark)여백 크롭 \(width)×\(height)"
    }
    public func aspectCropButtonTitle(width: Int, height: Int) -> String {
        let ratio = Double(width) / Double(height)
        let selected = cropRect.map { abs($0.width / $0.height - ratio) < 0.01 } ?? false
        return selected ? "✓ \(width):\(height) 크롭" : "\(width):\(height) 크롭"
    }
    public var squareCropButtonTitle: String {
        let side = Int(min(original.extent.width, original.extent.height).rounded())
        let selected = cropRect.map { abs($0.width - $0.height) < 0.5 && Int($0.width.rounded()) == side } ?? false
        return selected ? "✓ 정사각 크롭 \(side)×\(side)" : "정사각 크롭 \(side)×\(side)"
    }
    public var clearCropButtonTitle: String {
        guard let cropRect else { return "크롭 해제" }
        return "크롭 해제 \(Int(cropRect.width.rounded()))×\(Int(cropRect.height.rounded()))"
    }
    public var cropStatusText: String {
        cropRect == nil ? "크롭 없음" : "크롭 적용"
    }

    public var cropAccessibilityText: String {
        "크롭 상태, \(cropStatusText)"
    }

    public var sideRatioText: String {
        let extent = edited.extent
        let shorter = min(extent.width, extent.height)
        let ratio = shorter > 0 ? max(extent.width, extent.height) / shorter : 0
        return "긴 변 대 짧은 변 \(String(format: "%.2f", ratio)):1"
    }

    public var sideRatioAccessibilityText: String {
        "사진 변 비율, \(sideRatioText)"
    }

    public var reciprocalSideRatioText: String {
        let extent = edited.extent
        let longer = max(extent.width, extent.height)
        let ratio = longer > 0 ? min(extent.width, extent.height) / longer : 0
        return "짧은 변 대 긴 변 \(String(format: "%.2f", ratio)):1"
    }

    public var reciprocalSideRatioAccessibilityText: String {
        "사진 역변 비율, \(reciprocalSideRatioText)"
    }

    public var diagonalRatioText: String {
        let extent = edited.extent
        let longer = max(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let ratio = longer > 0 ? diagonal / longer : 0
        return "대각선 대 긴 변 \(String(format: "%.2f", ratio)):1"
    }

    public var diagonalRatioAccessibilityText: String {
        "사진 대각선 비율, \(diagonalRatioText)"
    }

    public var diagonalShorterRatioText: String {
        let extent = edited.extent
        let shorter = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let ratio = shorter > 0 ? diagonal / shorter : 0
        return "대각선 대 짧은 변 \(String(format: "%.2f", ratio)):1"
    }

    public var diagonalShorterRatioAccessibilityText: String {
        "사진 대각선 짧은 변 비율, \(diagonalShorterRatioText)"
    }

    public var perimeterDiagonalRatioText: String {
        let extent = edited.extent
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let ratio = diagonal > 0 ? (extent.width + extent.height) * 2 / diagonal : 0
        return "둘레 대 대각선 \(String(format: "%.2f", ratio)):1"
    }

    public var perimeterDiagonalRatioAccessibilityText: String {
        "사진 둘레 대각선 비율, \(perimeterDiagonalRatioText)"
    }

    public var areaPerimeterRatioText: String {
        let extent = edited.extent
        let perimeter = (extent.width + extent.height) * 2
        let ratio = perimeter > 0 ? extent.width * extent.height / perimeter : 0
        return "넓이 대 둘레 \(String(format: "%.2f", ratio)):1"
    }

    public var areaPerimeterRatioAccessibilityText: String {
        "사진 넓이 둘레 비율, \(areaPerimeterRatioText)"
    }

    public var areaDiagonalRatioText: String {
        let extent = edited.extent
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let ratio = diagonal > 0 ? extent.width * extent.height / diagonal : 0
        return "넓이 대 대각선 \(String(format: "%.2f", ratio)):1"
    }

    public var areaDiagonalRatioAccessibilityText: String {
        "사진 넓이 대각선 비율, \(areaDiagonalRatioText)"
    }

    public var longSidePerimeterRatioText: String {
        let extent = edited.extent
        let perimeter = (extent.width + extent.height) * 2
        let ratio = perimeter > 0 ? max(extent.width, extent.height) / perimeter : 0
        return "긴 변 대 둘레 \(String(format: "%.2f", ratio)):1"
    }

    public var longSidePerimeterRatioAccessibilityText: String {
        "사진 긴 변 둘레 비율, \(longSidePerimeterRatioText)"
    }

    public var shorterSidePerimeterRatioText: String {
        let extent = edited.extent
        let perimeter = (extent.width + extent.height) * 2
        let ratio = perimeter > 0 ? min(extent.width, extent.height) / perimeter : 0
        return "짧은 변 대 둘레 \(String(format: "%.2f", ratio)):1"
    }

    public var shorterSidePerimeterRatioAccessibilityText: String {
        "사진 짧은 변 둘레 비율, \(shorterSidePerimeterRatioText)"
    }

    public var diagonalRatioDifferenceText: String {
        let extent = edited.extent
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let difference = diagonal > 0 ? (max(extent.width, extent.height) - min(extent.width, extent.height)) / diagonal : 0
        return "대각선 비율 차이 \(String(format: "%.2f", difference))"
    }

    public var diagonalRatioDifferenceAccessibilityText: String {
        "사진 대각선 비율 차이, \(diagonalRatioDifferenceText)"
    }

    public var perimeterRatioDifferenceText: String {
        let extent = edited.extent
        let perimeter = (extent.width + extent.height) * 2
        let difference = perimeter > 0 ? (max(extent.width, extent.height) - min(extent.width, extent.height)) / perimeter : 0
        return "둘레 비율 차이 \(String(format: "%.2f", difference))"
    }

    public var perimeterRatioDifferenceAccessibilityText: String {
        "사진 둘레 비율 차이, \(perimeterRatioDifferenceText)"
    }

    public var diagonalPerimeterRatioSumText: String {
        let extent = edited.extent
        let sideSum = extent.width + extent.height
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let sum = diagonal > 0 && sideSum > 0 ? sideSum / diagonal + sideSum / (sideSum * 2) : 0
        return "대각선 둘레 비율 합 \(String(format: "%.2f", sum))"
    }

    public var diagonalPerimeterRatioSumAccessibilityText: String {
        "사진 대각선 둘레 비율 합, \(diagonalPerimeterRatioSumText)"
    }

    public var diagonalPerimeterRatioAverageText: String {
        let extent = edited.extent
        let sideSum = extent.width + extent.height
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let average = diagonal > 0 && sideSum > 0 ? (sideSum / diagonal + 0.5) / 2 : 0
        return "대각선 둘레 비율 평균 \(String(format: "%.2f", average))"
    }

    public var diagonalPerimeterRatioAverageAccessibilityText: String {
        "사진 대각선 둘레 비율 평균, \(diagonalPerimeterRatioAverageText)"
    }

    public var longSideRatioSumText: String {
        let extent = edited.extent
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sum = shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? longSide / shorterSide + longSide / diagonal + longSide / perimeter
            : 0
        return "긴 변 비율 합 \(String(format: "%.2f", sum))"
    }

    public var longSideRatioSumAccessibilityText: String {
        "사진 긴 변 비율 합, \(longSideRatioSumText)"
    }

    public var longSideRatioAverageText: String {
        let extent = edited.extent
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let average = shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
            : 0
        return "긴 변 비율 평균 \(String(format: "%.2f", average))"
    }

    public var shorterSideRatioSumText: String {
        let extent = edited.extent
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sum = longSide > 0 && diagonal > 0 && perimeter > 0
            ? shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter
            : 0
        return "짧은 변 비율 합 \(String(format: "%.2f", sum))"
    }

    public var shorterSideRatioSumAccessibilityText: String {
        "사진 짧은 변 비율 합, \(shorterSideRatioSumText)"
    }

    public var shorterSideRatioAverageText: String {
        let extent = edited.extent
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let average = longSide > 0 && diagonal > 0 && perimeter > 0
            ? (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
            : 0
        return "짧은 변 비율 평균 \(String(format: "%.2f", average))"
    }

    public var diagonalRatioSumText: String {
        let extent = edited.extent
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sum = longSide > 0 && shorterSide > 0 && perimeter > 0
            ? diagonal / longSide + diagonal / shorterSide + diagonal / perimeter
            : 0
        return "대각선 비율 합 \(String(format: "%.2f", sum))"
    }

    public var diagonalRatioSumAccessibilityText: String {
        "사진 대각선 비율 합, \(diagonalRatioSumText)"
    }

    public var diagonalRatioAverageText: String {
        let extent = edited.extent
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let average = longSide > 0 && shorterSide > 0 && perimeter > 0
            ? (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
            : 0
        return "대각선 비율 평균 \(String(format: "%.2f", average))"
    }

    public var perimeterRatioSumText: String {
        let extent = edited.extent
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sum = longSide > 0 && shorterSide > 0 && diagonal > 0
            ? perimeter / longSide + perimeter / shorterSide + perimeter / diagonal
            : 0
        return "둘레 비율 합 \(String(format: "%.2f", sum))"
    }

    public var perimeterRatioSumAccessibilityText: String {
        "사진 둘레 비율 합, \(perimeterRatioSumText)"
    }

    public var perimeterRatioAverageText: String {
        let extent = edited.extent
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let average = longSide > 0 && shorterSide > 0 && diagonal > 0
            ? (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
            : 0
        return "둘레 비율 평균 \(String(format: "%.2f", average))"
    }

    public var areaRatioSumText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sum = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? area / longSide + area / shorterSide + area / diagonal + area / perimeter
            : 0
        return "넓이 비율 합 \(String(format: "%.2f", sum))"
    }

    public var areaRatioSumAccessibilityText: String {
        "사진 넓이 비율 합, \(areaRatioSumText)"
    }

    public var areaRatioAverageText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let average = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        return "넓이 비율 평균 \(String(format: "%.2f", average))"
    }

    public var ratioSumTotalText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let total = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? longSide / shorterSide + longSide / diagonal + longSide / perimeter
                + shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter
                + diagonal / longSide + diagonal / shorterSide + diagonal / perimeter
                + perimeter / longSide + perimeter / shorterSide + perimeter / diagonal
                + area / longSide + area / shorterSide + area / diagonal + area / perimeter
            : 0
        return "비율 합 총합 \(String(format: "%.2f", total))"
    }

    public var ratioSumTotalAccessibilityText: String {
        "사진 비율 합 총합, \(ratioSumTotalText)"
    }

    public var ratioAverageTotalText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let total = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        return "비율 평균 총합 \(String(format: "%.2f", total))"
    }

    public var ratioAverageTotalAccessibilityText: String {
        "사진 비율 평균 총합, \(ratioAverageTotalText)"
    }

    public var ratioTotalAverageText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let average = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? ((longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
                + (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4) / 2
            : 0
        return "비율 총합 평균 \(String(format: "%.2f", average))"
    }

    public var ratioTotalAverageAccessibilityText: String {
        "사진 비율 총합 평균, \(ratioTotalAverageText)"
    }

    public var ratioTotalDifferenceAccessibilityText: String {
        "사진 비율 총합 차이, \(ratioTotalDifferenceText)"
    }

    public var ratioTotalDifferenceText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let difference = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? ((longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter))
                - ((longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4)
            : 0
        return "비율 총합 차이 \(String(format: "%.2f", difference))"
    }

    public var ratioTotalRangeAccessibilityText: String {
        "사진 비율 총합 범위, \(ratioTotalRangeText)"
    }

    public var ratioTotalRangeText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        return "비율 총합 범위 \(String(format: "%.2f", min(sumTotal, averageTotal)))-\(String(format: "%.2f", max(sumTotal, averageTotal)))"
    }

    public var ratioTotalMidpointAccessibilityText: String {
        "사진 비율 총합 중간값, \(ratioTotalMidpointText)"
    }

    public var ratioTotalMidpointText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        return "비율 총합 중간값 \(String(format: "%.2f", (sumTotal + averageTotal) / 2))"
    }

    public var ratioTotalHalfRangeAccessibilityText: String {
        "사진 비율 총합 반범위, \(ratioTotalHalfRangeText)"
    }

    public var ratioTotalHalfRangeText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        return "비율 총합 반범위 \(String(format: "%.2f", abs(sumTotal - averageTotal) / 2))"
    }

    public var ratioTotalRelativeRangeAccessibilityText: String {
        "사진 비율 총합 상대 범위, \(ratioTotalRelativeRangeText)"
    }

    public var ratioTotalRelativeRangeText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let midpoint = (sumTotal + averageTotal) / 2
        return "비율 총합 상대 범위 \(String(format: "%.1f", midpoint > 0 ? abs(sumTotal - averageTotal) / midpoint * 100 : 0))%"
    }

    public var ratioTotalVariationAccessibilityText: String {
        "사진 비율 총합 변동 계수, \(ratioTotalVariationText)"
    }

    public var ratioTotalVariationText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let midpoint = (sumTotal + averageTotal) / 2
        return "비율 총합 변동 계수 \(String(format: "%.1f", midpoint > 0 ? abs(sumTotal - averageTotal) / 2 / midpoint * 100 : 0))%"
    }

    public var ratioTotalDeviationAccessibilityText: String {
        "사진 비율 총합 표준편차, \(ratioTotalDeviationText)"
    }

    public var ratioTotalDeviationText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let midpoint = (sumTotal + averageTotal) / 2
        let variance = ((sumTotal - midpoint) * (sumTotal - midpoint) + (averageTotal - midpoint) * (averageTotal - midpoint)) / 2
        return "비율 총합 표준편차 \(String(format: "%.2f", variance.squareRoot()))"
    }

    public var ratioTotalVarianceAccessibilityText: String {
        "사진 비율 총합 분산, \(ratioTotalVarianceText)"
    }

    public var ratioTotalVarianceText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let midpoint = (sumTotal + averageTotal) / 2
        let variance = ((sumTotal - midpoint) * (sumTotal - midpoint) + (averageTotal - midpoint) * (averageTotal - midpoint)) / 2
        return "비율 총합 분산 \(String(format: "%.2f", variance))"
    }

    public var ratioTotalAbsoluteDeviationAccessibilityText: String {
        "사진 비율 총합 평균 절대 편차, \(ratioTotalAbsoluteDeviationText)"
    }

    public var ratioTotalAbsoluteDeviationText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let midpoint = (sumTotal + averageTotal) / 2
        let deviation = (abs(sumTotal - midpoint) + abs(averageTotal - midpoint)) / 2
        return "비율 총합 평균 절대 편차 \(String(format: "%.2f", deviation))"
    }

    public var ratioTotalSquareSumAccessibilityText: String {
        "사진 비율 총합 제곱합, \(ratioTotalSquareSumText)"
    }

    public var ratioTotalSquareSumText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        return "비율 총합 제곱합 \(String(format: "%.2f", sumTotal * sumTotal + averageTotal * averageTotal))"
    }

    public var ratioTotalRootSquareSumAccessibilityText: String {
        "사진 비율 총합 제곱근 제곱합, \(ratioTotalRootSquareSumText)"
    }

    public var ratioTotalRootSquareSumText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        return "비율 총합 제곱근 제곱합 \(String(format: "%.2f", (sumTotal * sumTotal + averageTotal * averageTotal).squareRoot()))"
    }

    public var ratioTotalProductAccessibilityText: String {
        "사진 비율 총합 곱, \(ratioTotalProductText)"
    }

    public var ratioTotalProductText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        return "비율 총합 곱 \(String(format: "%.2f", sumTotal * averageTotal))"
    }

    public var ratioTotalGeometricMeanAccessibilityText: String {
        "사진 비율 총합 기하 평균, \(ratioTotalGeometricMeanText)"
    }

    public var ratioTotalGeometricMeanText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        return "비율 총합 기하 평균 \(String(format: "%.2f", (sumTotal * averageTotal).squareRoot()))"
    }

    public var ratioTotalHarmonicMeanAccessibilityText: String {
        "사진 비율 총합 조화 평균, \(ratioTotalHarmonicMeanText)"
    }

    public var ratioTotalHarmonicMeanText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        return "비율 총합 조화 평균 \(String(format: "%.2f", harmonicMean))"
    }

    public var ratioTotalQuadraticMeanAccessibilityText: String {
        "사진 비율 총합 이차 평균, \(ratioTotalQuadraticMeanText)"
    }

    public var ratioTotalQuadraticMeanText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        return "비율 총합 이차 평균 \(String(format: "%.2f", ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()))"
    }

    public var ratioTotalArithmeticGeometricGapText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let gap = (sumTotal + averageTotal) / 2 - (sumTotal * averageTotal).squareRoot()
        return "비율 총합 산술 기하 차이 \(String(format: "%.2f", gap))"
    }

    public var ratioTotalGeometricHarmonicGapText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let geometricMean = (sumTotal * averageTotal).squareRoot()
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        return "비율 총합 기하 조화 차이 \(String(format: "%.2f", geometricMean - harmonicMean))"
    }

    public var ratioTotalQuadraticArithmeticGapText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        let arithmeticMean = (sumTotal + averageTotal) / 2
        return "비율 총합 이차 산술 차이 \(String(format: "%.2f", quadraticMean - arithmeticMean))"
    }

    public var ratioTotalQuadraticGeometricGapText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        let geometricMean = (sumTotal * averageTotal).squareRoot()
        return "비율 총합 이차 기하 차이 \(String(format: "%.2f", quadraticMean - geometricMean))"
    }

    public var ratioTotalQuadraticHarmonicGapText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        return "비율 총합 이차 조화 차이 \(String(format: "%.2f", quadraticMean - harmonicMean))"
    }

    public var ratioTotalArithmeticHarmonicGapText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let arithmeticMean = (sumTotal + averageTotal) / 2
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        return "비율 총합 산술 조화 차이 \(String(format: "%.2f", arithmeticMean - harmonicMean))"
    }

    public var ratioTotalMeanRangeText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 범위 \(String(format: "%.2f", harmonicMean))-\(String(format: "%.2f", quadraticMean))"
    }

    public var ratioTotalMeanMidpointText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 중간값 \(String(format: "%.2f", (harmonicMean + quadraticMean) / 2))"
    }

    public var ratioTotalMeanHalfRangeText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 반범위 \(String(format: "%.2f", (quadraticMean - harmonicMean) / 2))"
    }

    public var ratioTotalMeanRelativeRangeText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        let midpoint = (harmonicMean + quadraticMean) / 2
        return "비율 총합 평균 상대 범위 \(String(format: "%.1f", midpoint > 0 ? (quadraticMean - harmonicMean) / midpoint * 100 : 0))%"
    }

    public var ratioTotalMeanVariationText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        let midpoint = (harmonicMean + quadraticMean) / 2
        return "비율 총합 평균 변동 계수 \(String(format: "%.1f", midpoint > 0 ? (quadraticMean - harmonicMean) / 2 / midpoint * 100 : 0))%"
    }

    public var ratioTotalMeanDeviationText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 표준편차 \(String(format: "%.2f", (quadraticMean - harmonicMean) / 2))"
    }

    public var ratioTotalMeanVarianceText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        let deviation = (quadraticMean - harmonicMean) / 2
        return "비율 총합 평균 분산 \(String(format: "%.2f", deviation * deviation))"
    }

    public var ratioTotalMeanAbsoluteDeviationText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 평균 절대 편차 \(String(format: "%.2f", (quadraticMean - harmonicMean) / 2))"
    }

    public var ratioTotalMeanSquareSumText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 제곱합 \(String(format: "%.2f", harmonicMean * harmonicMean + quadraticMean * quadraticMean))"
    }

    public var ratioTotalMeanRootSquareSumText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 제곱근 제곱합 \(String(format: "%.2f", (harmonicMean * harmonicMean + quadraticMean * quadraticMean).squareRoot()))"
    }

    public var ratioTotalMeanProductText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 곱 \(String(format: "%.2f", harmonicMean * quadraticMean))"
    }

    public var ratioTotalMeanGeometricMeanText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 기하 평균 \(String(format: "%.2f", (harmonicMean * quadraticMean).squareRoot()))"
    }

    public var ratioTotalMeanHarmonicMeanText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 조화 평균 \(String(format: "%.2f", harmonicMean + quadraticMean > 0 ? 2 * harmonicMean * quadraticMean / (harmonicMean + quadraticMean) : 0))"
    }

    public var ratioTotalMeanQuadraticMeanText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 이차 평균 \(String(format: "%.2f", ((harmonicMean * harmonicMean + quadraticMean * quadraticMean) / 2).squareRoot()))"
    }

    public var ratioTotalMeanArithmeticGeometricGapText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 산술 기하 차이 \(String(format: "%.2f", (harmonicMean + quadraticMean) / 2 - (harmonicMean * quadraticMean).squareRoot()))"
    }

    public var ratioTotalMeanGeometricHarmonicGapText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 기하 조화 차이 \(String(format: "%.2f", (harmonicMean * quadraticMean).squareRoot() - (harmonicMean + quadraticMean > 0 ? 2 * harmonicMean * quadraticMean / (harmonicMean + quadraticMean) : 0)))"
    }

    public var ratioTotalMeanQuadraticArithmeticGapText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 이차 산술 차이 \(String(format: "%.2f", ((harmonicMean * harmonicMean + quadraticMean * quadraticMean) / 2).squareRoot() - (harmonicMean + quadraticMean) / 2))"
    }

    public var ratioTotalMeanQuadraticGeometricGapText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 이차 기하 차이 \(String(format: "%.2f", ((harmonicMean * harmonicMean + quadraticMean * quadraticMean) / 2).squareRoot() - (harmonicMean * quadraticMean).squareRoot()))"
    }

    public var ratioTotalMeanQuadraticHarmonicGapText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 이차 조화 차이 \(String(format: "%.2f", ((harmonicMean * harmonicMean + quadraticMean * quadraticMean) / 2).squareRoot() - (harmonicMean + quadraticMean > 0 ? 2 * harmonicMean * quadraticMean / (harmonicMean + quadraticMean) : 0)))"
    }

    public var ratioTotalMeanArithmeticHarmonicGapText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 산술 조화 차이 \(String(format: "%.2f", (harmonicMean + quadraticMean) / 2 - (harmonicMean + quadraticMean > 0 ? 2 * harmonicMean * quadraticMean / (harmonicMean + quadraticMean) : 0)))"
    }

    public var ratioTotalMeanArithmeticGeometricHarmonicRangeText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        return "비율 총합 평균 산술 기하 조화 범위 \(String(format: "%.2f", harmonicMean + quadraticMean > 0 ? 2 * harmonicMean * quadraticMean / (harmonicMean + quadraticMean) : 0))-\(String(format: "%.2f", (harmonicMean + quadraticMean) / 2))"
    }

    public var ratioTotalMeanArithmeticGeometricHarmonicMidpointText: String {
        let extent = edited.extent
        let area = extent.width * extent.height
        let longSide = max(extent.width, extent.height)
        let shorterSide = min(extent.width, extent.height)
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        let perimeter = (extent.width + extent.height) * 2
        let sumTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter)
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter)
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter)
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal)
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter)
            : 0
        let averageTotal = longSide > 0 && shorterSide > 0 && diagonal > 0 && perimeter > 0
            ? (longSide / shorterSide + longSide / diagonal + longSide / perimeter) / 3
                + (shorterSide / longSide + shorterSide / diagonal + shorterSide / perimeter) / 3
                + (diagonal / longSide + diagonal / shorterSide + diagonal / perimeter) / 3
                + (perimeter / longSide + perimeter / shorterSide + perimeter / diagonal) / 3
                + (area / longSide + area / shorterSide + area / diagonal + area / perimeter) / 4
            : 0
        let harmonicMean = sumTotal + averageTotal > 0 ? 2 * sumTotal * averageTotal / (sumTotal + averageTotal) : 0
        let quadraticMean = ((sumTotal * sumTotal + averageTotal * averageTotal) / 2).squareRoot()
        let arithmeticMean: CGFloat = (harmonicMean + quadraticMean) / 2
        let meanHarmonicMean: CGFloat = harmonicMean + quadraticMean > 0 ? 2 * harmonicMean * quadraticMean / (harmonicMean + quadraticMean) : 0
        return "비율 총합 평균 산술 기하 조화 중간값 \(String(format: "%.2f", (meanHarmonicMean + arithmeticMean) / 2))"
    }

    public var shorterShareText: String {
        let extent = edited.extent
        let total = extent.width + extent.height
        let shorter = total > 0 ? min(extent.width, extent.height) / total * 100 : 0
        return "짧은 변 비중 \(String(format: "%.1f", shorter))%"
    }

    public var shorterShareAccessibilityText: String {
        "사진 짧은 변 비중, \(shorterShareText)"
    }

    public var dominantShareText: String {
        let extent = edited.extent
        let total = extent.width + extent.height
        let dominant = total > 0 ? max(extent.width, extent.height) / total * 100 : 0
        return "긴 변 비중 \(String(format: "%.1f", dominant))%"
    }

    public var dominantShareAccessibilityText: String {
        "사진 긴 변 비중, \(dominantShareText)"
    }

    public var averageShareText: String {
        let extent = edited.extent
        let total = extent.width + extent.height
        let average = total > 0 ? 50.0 : 0
        return "평균 비중 \(String(format: "%.1f", average))%"
    }

    public var averageShareAccessibilityText: String {
        "사진 평균 비중, \(averageShareText)"
    }

    public var shareDifferenceText: String {
        let extent = edited.extent
        let total = extent.width + extent.height
        let difference = total > 0 ? abs(extent.width - extent.height) / total * 100 : 0
        return "비중 차 \(String(format: "%.1f", difference))%"
    }

    public var shareDifferenceAccessibilityText: String {
        "사진 비중 차, \(shareDifferenceText)"
    }

    public var heightShareText: String {
        let extent = edited.extent
        let total = extent.width + extent.height
        let share = total > 0 ? extent.height / total * 100 : 0
        return "세로 비중 \(String(format: "%.1f", share))%"
    }

    public var heightShareAccessibilityText: String {
        "사진 세로 비중, \(heightShareText)"
    }

    public var widthShareText: String {
        let extent = edited.extent
        let total = extent.width + extent.height
        let share = total > 0 ? extent.width / total * 100 : 0
        return "가로 비중 \(String(format: "%.1f", share))%"
    }

    public var widthShareAccessibilityText: String {
        "사진 가로 비중, \(widthShareText)"
    }

    public var halfPerimeterText: String {
        let extent = edited.extent
        return "반둘레 \(Int((extent.width + extent.height).rounded()))"
    }

    public var halfPerimeterAccessibilityText: String {
        "사진 반둘레, \(halfPerimeterText)"
    }

    public var averageSideText: String {
        let extent = edited.extent
        return "평균 변 \(String(format: "%.1f", (extent.width + extent.height) / 2))"
    }

    public var averageSideAccessibilityText: String {
        "사진 평균 변, \(averageSideText)"
    }

    public var sideDifferenceText: String {
        let extent = edited.extent
        return "가로세로 차 \(Int(abs(extent.width - extent.height).rounded()))"
    }

    public var sideDifferenceAccessibilityText: String {
        "사진 가로세로 차, \(sideDifferenceText)"
    }

    public var sideSumText: String {
        let extent = edited.extent
        return "가로세로 합 \(Int((extent.width + extent.height).rounded()))"
    }

    public var sideSumAccessibilityText: String {
        "사진 가로세로 합, \(sideSumText)"
    }

    public var perimeterText: String {
        let extent = edited.extent
        return "둘레 \(Int(((extent.width + extent.height) * 2).rounded()))"
    }

    public var perimeterAccessibilityText: String {
        "사진 둘레, \(perimeterText)"
    }

    public var diagonalText: String {
        let extent = edited.extent
        let diagonal = (extent.width * extent.width + extent.height * extent.height).squareRoot()
        return String(format: "대각선 %.1f", diagonal)
    }

    public var diagonalAccessibilityText: String {
        "사진 대각선, \(diagonalText)"
    }

    public var shortestSideText: String {
        let extent = edited.extent
        return "짧은 변 \(Int(min(extent.width, extent.height)))"
    }

    public var shortestSideAccessibilityText: String {
        "사진 짧은 변, \(shortestSideText)"
    }

    public var longestSideText: String {
        let extent = edited.extent
        return "긴 변 \(Int(max(extent.width, extent.height)))"
    }

    public var longestSideAccessibilityText: String {
        "사진 긴 변, \(longestSideText)"
    }

    public var pixelCountText: String {
        let extent = edited.extent
        return "\(Int(extent.width * extent.height)) 픽셀"
    }

    public var pixelCountAccessibilityText: String {
        "픽셀 수, \(pixelCountText)"
    }

    public var orientationText: String {
        let extent = edited.extent
        if extent.width > extent.height {
            return "가로 사진"
        }
        if extent.height > extent.width {
            return "세로 사진"
        }
        return "정사각 사진"
    }

    public var orientationAccessibilityText: String {
        "사진 방향, \(orientationText)"
    }

    public var megapixelText: String {
        let extent = edited.extent
        return String(format: "%.2fMP", extent.width * extent.height / 1_000_000)
    }

    public var megapixelAccessibilityText: String {
        "메가픽셀, \(megapixelText)"
    }

    public var aspectRatioText: String {
        let extent = edited.extent
        guard extent.height > 0 else { return "비율 없음" }
        return String(format: "비율 %.2f:1", extent.width / extent.height)
    }

    public var aspectRatioAccessibilityText: String {
        "사진 비율, \(aspectRatioText)"
    }

    public var editedDimensionText: String {
        let extent = edited.extent
        return "\(Int(extent.width.rounded())) x \(Int(extent.height.rounded()))"
    }

    public var dimensionAccessibilityText: String {
        "사진 치수, \(editedDimensionText)"
    }

    private var currentState: EditState {
        EditState(settings: settings, cropRect: cropRect, quarterTurns: quarterTurns, presetRawValue: lastAppliedPreset?.rawValue, presetIntensity: lastAppliedIntensity)
    }

    @Published public private(set) var lastAppliedPreset: FilterPreset?
    @Published public private(set) var lastAppliedIntensity: Double = 1

    @discardableResult
    public func applyPreset(_ preset: FilterPreset) -> Bool {
        applyPreset(preset, intensity: 1)
    }

    @discardableResult
    public func applyPreset(_ preset: FilterPreset, intensity: Double) -> Bool {
        let bounded = intensity.isNaN ? 0 : min(max(intensity, 0), 1)
        lastAppliedPreset = preset
        lastAppliedIntensity = bounded
        return applySettings(preset.settings.scaled(by: bounded))
    }

    public func clearLastAppliedPreset() {
        lastAppliedPreset = nil
        lastAppliedIntensity = 1
    }

    @discardableResult
    public func reapplyLastPreset(intensity: Double) -> Bool {
        guard let preset = lastAppliedPreset, settings == preset.settings.scaled(by: lastAppliedIntensity) else { return false }
        let bounded = intensity.isNaN ? 0 : min(max(intensity, 0), 1)
        lastAppliedIntensity = bounded
        let newSettings = preset.settings.scaled(by: bounded)
        guard settings != newSettings else { return false }
        settings = newSettings
        exportedPhoto = nil
        exportErrorMessage = nil
        return true
    }

    public var selectedPreset: FilterPreset? {
        if let preset = lastAppliedPreset, settings == preset.settings.scaled(by: lastAppliedIntensity) {
            return preset
        }
        return currentPreset
    }

    public func isPresetSelected(_ preset: FilterPreset) -> Bool {
        currentPreset == preset || (lastAppliedPreset == preset && settings == preset.settings.scaled(by: lastAppliedIntensity))
    }

    public var currentPreset: FilterPreset? {
        FilterPreset.allCases.first { $0.settings == settings }
    }

    public var currentPresetText: String {
        if let preset = lastAppliedPreset, preset != .original, settings == preset.settings.scaled(by: lastAppliedIntensity), lastAppliedIntensity < 1 {
            return "현재 필터: \(preset.displayName) \(Int((lastAppliedIntensity * 100).rounded()))%"
        }
        return "현재 필터: \(currentPreset?.displayName ?? "직접 조정")"
    }

    public var currentPresetAccessibilityText: String {
        if let preset = lastAppliedPreset, preset != .original, settings == preset.settings.scaled(by: lastAppliedIntensity), lastAppliedIntensity < 1 {
            return "현재 필터, \(preset.displayName) 강도 \(Int((lastAppliedIntensity * 100).rounded()))%입니다"
        }
        return currentPreset == nil ? "현재 필터, 직접 조정 중입니다" : "현재 필터, \(currentPreset!.displayName)입니다"
    }

    public var hasEdits: Bool {
        !settings.isIdentity || quarterTurns != 0 || cropRect != nil
    }

    @discardableResult
    public func applySettings(_ newSettings: FilterSettings) -> Bool {
        guard settings != newSettings else { return false }
        settings = newSettings
        history.apply(currentState)
        return true
    }

    @discardableResult
    public func cropToCenterSquare() -> CGRect {
        let extent = original.extent
        let side = min(extent.width, extent.height)
        cropRect = CGRect(x: extent.midX - side / 2, y: extent.midY - side / 2, width: side, height: side)
        history.apply(currentState)
        return cropRect ?? .null
    }

    @discardableResult
    public func cropInset(fraction: Double) -> CGRect {
        let clamped = Self.clamped(fraction, fallback: 0, range: 0...0.45)
        let extent = original.extent
        cropRect = extent.insetBy(dx: extent.width * clamped, dy: extent.height * clamped)
        history.apply(currentState)
        return cropRect ?? .null
    }

    @discardableResult
    public func cropToAspectRatio(width: Double, height: Double) -> CGRect {
        let extent = original.extent
        let ratio = Self.clamped(width / height, fallback: 1, range: 0.1...10)
        let cropWidth = min(extent.width, extent.height * ratio)
        let cropHeight = cropWidth / ratio
        cropRect = CGRect(x: extent.midX - cropWidth / 2, y: extent.midY - cropHeight / 2, width: cropWidth, height: cropHeight)
        history.apply(currentState)
        return cropRect ?? .null
    }

    @discardableResult
    public func clearCrop() -> Bool {
        guard cropRect != nil else { return false }
        cropRect = nil
        history.apply(currentState)
        return true
    }

    @discardableResult
    public func rotate() -> Int {
        quarterTurns = (quarterTurns + 1) % 4
        history.apply(currentState)
        return quarterTurns
    }

    @discardableResult
    public func rotate(by turns: Int) -> Int {
        quarterTurns = ((quarterTurns + turns % 4) % 4 + 4) % 4
        history.apply(currentState)
        return quarterTurns
    }

    @discardableResult
    public func undo() -> Bool {
        guard canUndo else { return false }
        restore(history.undo())
        return true
    }

    @discardableResult
    public func redo() -> Bool {
        guard canRedo else { return false }
        restore(history.redo())
        return true
    }

    @discardableResult
    public func reset() -> Bool {
        let changed = settings != .identity || quarterTurns != 0 || cropRect != nil || comparisonFraction != 0.5 || exportedPhoto != nil || exportErrorMessage != nil
        settings = .identity
        quarterTurns = 0
        cropRect = nil
        comparisonFraction = 0.5
        defaults?.set(comparisonFraction, forKey: "comparison-fraction")
        exportedPhoto = nil
        exportErrorMessage = nil
        lastAppliedPreset = nil
        lastAppliedIntensity = 1
        history.apply(currentState)
        return changed
    }

    @discardableResult
    public func setJPEGQuality(_ value: Double) -> Double {
        let newQuality = Self.clamped(value, fallback: 0.9, range: 0.1...1)
        if newQuality != jpegQuality {
            jpegQuality = newQuality
            clearExport()
        }
        defaults?.set(jpegQuality, forKey: "export-jpeg-quality")
        return jpegQuality
    }

    @discardableResult
    public func stepJPEGQuality(by amount: Double) -> Double {
        guard amount.isFinite else { return jpegQuality }
        return setJPEGQuality(jpegQuality + amount)
    }

    @discardableResult
    public func setExportBaseName(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: "\\", with: "-").replacingOccurrences(of: ":", with: "-")
        let newBaseName = trimmed.isEmpty ? "photo-filter" : String(trimmed.prefix(40))
        if newBaseName != exportBaseName {
            exportBaseName = newBaseName
            clearExport()
        }
        defaults?.set(exportBaseName, forKey: "export-base-name")
        return exportBaseName
    }

    public func exportButtonTitle(for formatName: String) -> String {
        let quality = formatName == "JPEG" ? " \(Int((jpegQuality * 100).rounded()))%" : ""
        return lastExportFormatName == formatName ? "✓ \(formatName) 내보내기 \(exportBaseName)\(quality)" : "\(formatName) 내보내기 \(exportBaseName)\(quality)"
    }

    public var suggestedCustomPresetButtonTitle: String { "이름 제안 \(suggestedCustomPresetName)" }
    public var suggestedCustomPresetName: String {
        if let preset = selectedPreset, preset != .original {
            return lastAppliedIntensity < 1 ? "\(preset.displayName) \(Int((lastAppliedIntensity * 100).rounded()))%" : preset.displayName
        }
        return "내 필터"
    }

    public var suggestedExportNameButtonTitle: String { "필터 이름으로 \(suggestedExportBaseName)" }
    public var suggestedExportBaseName: String {
        if let preset = selectedPreset, preset != .original {
            return "photo-\(preset.rawValue)"
        }
        return "photo-filter"
    }

    @discardableResult
    public func useSuggestedExportBaseName() -> String {
        setExportBaseName(suggestedExportBaseName)
    }

    public var exportBaseNameAccessibilityText: String {
        "내보낼 파일 이름, \(exportBaseName)"
    }

    public var jpegQualityPercentText: String { "\(Int((jpegQuality * 100).rounded()))%" }

    public var jpegQualityAccessibilityText: String {
        "JPEG 품질, \(jpegQualityPercentText)"
    }

    public func export(format: ExportFormat) -> Data? {
        exporter.export(original, state: currentState, format: format)
    }

    @discardableResult
    public func exportToFile(format: ExportFormat, directory: URL = FileManager.default.temporaryDirectory, baseName: String? = nil) -> Bool {
        guard directory.isFileURL, let data = export(format: format) else {
            exportedPhoto = nil
            exportErrorMessage = "사진을 내보낼 수 없어요"
            return false
        }
        let url = directory.appendingPathComponent(ExportFileName.make(baseName: baseName ?? exportBaseName, uniqueID: UUID().uuidString, format: format))
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try data.write(to: url, options: .atomic)
            exportedPhoto = ExportedPhoto(url: url, formatName: format.displayName, byteCount: data.count)
            lastExportFormatName = format.displayName
            defaults?.set(format.displayName, forKey: "export-last-format")
            exportErrorMessage = nil
            return true
        } catch {
            exportedPhoto = nil
            exportErrorMessage = "내보낸 사진을 저장할 수 없어요"
            return false
        }
    }

    @discardableResult
    public func clearExport() -> Bool {
        guard exportedPhoto != nil || exportErrorMessage != nil else { return false }
        exportedPhoto = nil
        exportErrorMessage = nil
        return true
    }

    @discardableResult
    public func clearExportError() -> Bool {
        guard exportErrorMessage != nil else { return false }
        exportErrorMessage = nil
        return true
    }

    private func restore(_ state: EditState) {
        settings = state.settings
        quarterTurns = state.quarterTurns
        cropRect = state.cropRect
        lastAppliedPreset = state.presetRawValue.flatMap(FilterPreset.init(rawValue:))
        lastAppliedIntensity = state.presetIntensity
        if let preset = lastAppliedPreset, settings != preset.settings.scaled(by: lastAppliedIntensity) {
            clearLastAppliedPreset()
        }
    }

    @discardableResult
    public func updateSettings(_ update: (inout FilterSettings) -> Void) -> FilterSettings {
        var newSettings = settings
        update(&newSettings)
        if newSettings != settings {
            exportedPhoto = nil
            exportErrorMessage = nil
            if let preset = lastAppliedPreset, newSettings != preset.settings.scaled(by: lastAppliedIntensity) {
                clearLastAppliedPreset()
            }
        }
        settings = newSettings
        return settings
    }

    @discardableResult
    public func stepExposure(by amount: Double) -> Double {
        guard amount.isFinite else { return settings.exposure }
        return updateSettings { $0.exposure += amount }.exposure
    }

    @discardableResult
    public func stepContrast(by amount: Double) -> Double {
        guard amount.isFinite else { return settings.contrast }
        return updateSettings { $0.contrast += amount }.contrast
    }

    @discardableResult
    public func stepSaturation(by amount: Double) -> Double {
        guard amount.isFinite else { return settings.saturation }
        return updateSettings { $0.saturation += amount }.saturation
    }

    @discardableResult
    public func resetSettings() -> Bool {
        let changed = applySettings(.identity)
        lastAppliedPreset = nil
        lastAppliedIntensity = 1
        return changed
    }

    @discardableResult
    public func setComparisonFraction(_ value: Double) -> Double {
        comparisonFraction = Self.clamped(value, fallback: 0.5, range: 0...1)
        defaults?.set(comparisonFraction, forKey: "comparison-fraction")
        return comparisonFraction
    }

    @discardableResult
    public func stepComparisonFraction(by amount: Double) -> Double {
        guard amount.isFinite else { return comparisonFraction }
        return setComparisonFraction(comparisonFraction + amount)
    }

    public var originalButtonTitle: String { comparisonFraction == 1 ? "✓ 원본 보기" : "원본 보기" }
    public var editedButtonTitle: String { comparisonFraction == 0 ? "✓ 편집본 보기" : "편집본 보기" }
    @discardableResult
    public func showOriginal() -> Double { setComparisonFraction(1) }

    @discardableResult
    public func showEdited() -> Double { setComparisonFraction(0) }

    @discardableResult
    public func toggleComparison() -> Double {
        comparisonFraction < 0.5 ? showOriginal() : showEdited()
    }

    public var comparisonCenterButtonTitle: String { comparisonFraction == 0.5 ? "✓ 반반 비교" : "반반 비교" }
    @discardableResult
    public func showComparisonCenter() -> Double { setComparisonFraction(0.5) }

    public var compositionGridStatusText: String { showsCompositionGrid ? "삼분할 격자 켜짐" : "삼분할 격자 꺼짐" }
    public var compositionGridButtonTitle: String { showsCompositionGrid ? "✓ 삼분할 격자" : "삼분할 격자" }
    public var compositionGridAccessibilityText: String { showsCompositionGrid ? "삼분할 격자 가이드 끄기, 지금 켜져 있어요" : "삼분할 격자 가이드 켜기, 지금 꺼져 있어요" }

    @discardableResult
    public func setShowsCompositionGrid(_ value: Bool) -> Bool {
        showsCompositionGrid = value
        defaults?.set(value, forKey: "composition-grid-visible")
        return showsCompositionGrid
    }

    @discardableResult
    public func toggleCompositionGrid() -> Bool {
        setShowsCompositionGrid(!showsCompositionGrid)
    }

    public func render(_ image: CIImage) -> CGImage? {
        context.createCGImage(image, from: image.extent)
    }
}

public struct CompositionGridGuide: Shape {
    public init() {}

    public func path(in rect: CGRect) -> Path {
        var path = Path()
        for fraction in [1.0 / 3.0, 2.0 / 3.0] {
            let x = rect.minX + rect.width * fraction
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.maxY))
            let y = rect.minY + rect.height * fraction
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
        }
        return path
    }
}

public struct PhotoEditorCanvas: View {
    @ObservedObject private var model: PhotoEditorModel

    public init(model: PhotoEditorModel) {
        self.model = model
    }

    public var body: some View {
        VStack(spacing: 16) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    imageView(model.edited)
                    imageView(model.original)
                        .frame(width: geometry.size.width * model.comparisonFraction)
                        .clipped()
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: 2)
                        .offset(x: geometry.size.width * model.comparisonFraction)
                    if model.showsCompositionGrid {
                        CompositionGridGuide()
                            .stroke(Color.white.opacity(0.85), lineWidth: 1)
                            .shadow(color: Color.black.opacity(0.55), radius: 1)
                            .allowsHitTesting(false)
                    }
                }
            }
            .aspectRatio(4 / 3, contentMode: .fit)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(model.accessibilitySummaryText)
            Text("\(model.orientationText) · \(model.editedDimensionText) · \(model.longestSideText) · \(model.shortestSideText) · \(model.diagonalText) · \(model.perimeterText) · \(model.sideSumText) · \(model.sideDifferenceText) · \(model.averageSideText) · \(model.halfPerimeterText) · \(model.widthShareText) · \(model.heightShareText) · \(model.shareDifferenceText) · \(model.averageShareText) · \(model.dominantShareText) · \(model.shorterShareText) · \(model.sideRatioText) · \(model.reciprocalSideRatioText) · \(model.diagonalRatioText) · \(model.diagonalShorterRatioText) · \(model.perimeterDiagonalRatioText) · \(model.areaPerimeterRatioText) · \(model.areaDiagonalRatioText) · \(model.longSidePerimeterRatioText) · \(model.shorterSidePerimeterRatioText) · \(model.diagonalRatioDifferenceText) · \(model.perimeterRatioDifferenceText) · \(model.diagonalPerimeterRatioSumText) · \(model.diagonalPerimeterRatioAverageText) · \(model.longSideRatioSumText) · \(model.longSideRatioAverageText) · \(model.shorterSideRatioSumText) · \(model.shorterSideRatioAverageText) · \(model.diagonalRatioSumText) · \(model.diagonalRatioAverageText) · \(model.perimeterRatioSumText) · \(model.perimeterRatioAverageText) · \(model.areaRatioSumText) · \(model.areaRatioAverageText) · \(model.ratioSumTotalText) · \(model.ratioAverageTotalText) · \(model.ratioTotalAverageText) · \(model.ratioTotalDifferenceText) · \(model.ratioTotalRangeText) · \(model.ratioTotalMidpointText) · \(model.ratioTotalHalfRangeText) · \(model.ratioTotalRelativeRangeText) · \(model.ratioTotalVariationText) · \(model.ratioTotalDeviationText) · \(model.ratioTotalVarianceText) · \(model.ratioTotalAbsoluteDeviationText) · \(model.ratioTotalSquareSumText) · \(model.ratioTotalRootSquareSumText) · \(model.ratioTotalProductText) · \(model.ratioTotalGeometricMeanText) · \(model.ratioTotalHarmonicMeanText) · \(model.ratioTotalQuadraticMeanText) · \(model.ratioTotalArithmeticGeometricGapText) · \(model.ratioTotalGeometricHarmonicGapText) · \(model.ratioTotalQuadraticArithmeticGapText) · \(model.ratioTotalQuadraticGeometricGapText) · \(model.ratioTotalQuadraticHarmonicGapText) · \(model.ratioTotalArithmeticHarmonicGapText) · \(model.ratioTotalMeanRangeText) · \(model.ratioTotalMeanMidpointText) · \(model.ratioTotalMeanHalfRangeText) · \(model.ratioTotalMeanRelativeRangeText) · \(model.ratioTotalMeanVariationText) · \(model.ratioTotalMeanDeviationText) · \(model.ratioTotalMeanVarianceText) · \(model.ratioTotalMeanAbsoluteDeviationText) · \(model.ratioTotalMeanSquareSumText) · \(model.ratioTotalMeanRootSquareSumText) · \(model.ratioTotalMeanProductText) · \(model.ratioTotalMeanGeometricMeanText) · \(model.ratioTotalMeanHarmonicMeanText) · \(model.ratioTotalMeanQuadraticMeanText) · \(model.ratioTotalMeanArithmeticGeometricGapText) · \(model.ratioTotalMeanGeometricHarmonicGapText) · \(model.ratioTotalMeanQuadraticArithmeticGapText) · \(model.ratioTotalMeanQuadraticGeometricGapText) · \(model.ratioTotalMeanQuadraticHarmonicGapText) · \(model.ratioTotalMeanArithmeticHarmonicGapText) · \(model.ratioTotalMeanArithmeticGeometricHarmonicRangeText) · \(model.ratioTotalMeanArithmeticGeometricHarmonicMidpointText) · \(model.pixelCountText) · \(model.megapixelText) · \(model.aspectRatioText) · \(model.rotationDegreeText) · \(model.cropStatusText)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.rotationAccessibilityText)
                .accessibilityHint("현재 회전 각도를 알려 줍니다")
            Text(model.orientationText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.orientationAccessibilityText)
                .accessibilityHint("현재 사진 방향을 알려 줍니다")
            Text(model.pixelCountText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.pixelCountAccessibilityText)
                .accessibilityHint("현재 사진의 픽셀 수를 알려 줍니다")
            Text(model.megapixelText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.megapixelAccessibilityText)
                .accessibilityHint("현재 사진의 메가픽셀을 알려 줍니다")
            Text(model.aspectRatioText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.aspectRatioAccessibilityText)
                .accessibilityHint("현재 사진의 가로세로 비율을 알려 줍니다")
            Text(model.longestSideText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.longestSideAccessibilityText)
                .accessibilityHint("현재 사진의 긴 변을 알려 줍니다")
            Text(model.shortestSideText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.shortestSideAccessibilityText)
                .accessibilityHint("현재 사진의 짧은 변을 알려 줍니다")
            Text(model.diagonalText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.diagonalAccessibilityText)
                .accessibilityHint("현재 사진의 대각선을 알려 줍니다")
            Text(model.perimeterText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.perimeterAccessibilityText)
                .accessibilityHint("현재 사진의 둘레를 알려 줍니다")
            Text(model.sideSumText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.sideSumAccessibilityText)
                .accessibilityHint("현재 사진의 가로세로 합을 알려 줍니다")
            Text(model.sideDifferenceText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.sideDifferenceAccessibilityText)
                .accessibilityHint("현재 사진의 가로세로 차를 알려 줍니다")
            Text(model.averageSideText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.averageSideAccessibilityText)
                .accessibilityHint("현재 사진의 평균 변을 알려 줍니다")
            Text(model.halfPerimeterText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.halfPerimeterAccessibilityText)
                .accessibilityHint("현재 사진의 반둘레를 알려 줍니다")
            Text(model.widthShareText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.widthShareAccessibilityText)
                .accessibilityHint("현재 사진의 가로 비중을 알려 줍니다")
            Text(model.heightShareText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.heightShareAccessibilityText)
                .accessibilityHint("현재 사진의 세로 비중을 알려 줍니다")
            Text(model.shareDifferenceText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.shareDifferenceAccessibilityText)
                .accessibilityHint("현재 사진의 비중 차를 알려 줍니다")
            Text(model.averageShareText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.averageShareAccessibilityText)
                .accessibilityHint("현재 사진의 평균 비중을 알려 줍니다")
            Text(model.dominantShareText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.dominantShareAccessibilityText)
                .accessibilityHint("현재 사진의 긴 변 비중을 알려 줍니다")
            Text(model.shorterShareText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.shorterShareAccessibilityText)
                .accessibilityHint("현재 사진의 짧은 변 비중을 알려 줍니다")
            Text(model.sideRatioText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.sideRatioAccessibilityText)
                .accessibilityHint("현재 사진의 긴 변과 짧은 변 비율을 알려 줍니다")
            Text(model.reciprocalSideRatioText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.reciprocalSideRatioAccessibilityText)
                .accessibilityHint("현재 사진의 짧은 변과 긴 변 비율을 알려 줍니다")
            Text(model.diagonalRatioText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.diagonalRatioAccessibilityText)
                .accessibilityHint("현재 사진의 대각선과 긴 변 비율을 알려 줍니다")
            Text(model.diagonalShorterRatioText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.diagonalShorterRatioAccessibilityText)
                .accessibilityHint("현재 사진의 대각선과 짧은 변 비율을 알려 줍니다")
            Text(model.perimeterDiagonalRatioText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.perimeterDiagonalRatioAccessibilityText)
                .accessibilityHint("현재 사진의 둘레와 대각선 비율을 알려 줍니다")
            Text(model.areaPerimeterRatioText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.areaPerimeterRatioAccessibilityText)
                .accessibilityHint("현재 사진의 넓이와 둘레 비율을 알려 줍니다")
            Text(model.areaDiagonalRatioText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.areaDiagonalRatioAccessibilityText)
                .accessibilityHint("현재 사진의 넓이와 대각선 비율을 알려 줍니다")
            Text(model.longSidePerimeterRatioText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.longSidePerimeterRatioAccessibilityText)
                .accessibilityHint("현재 사진의 긴 변과 둘레 비율을 알려 줍니다")
            Text(model.shorterSidePerimeterRatioText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.shorterSidePerimeterRatioAccessibilityText)
                .accessibilityHint("현재 사진의 짧은 변과 둘레 비율을 알려 줍니다")
            Text(model.diagonalRatioDifferenceText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.diagonalRatioDifferenceAccessibilityText)
                .accessibilityHint("현재 사진의 대각선 비율 차이를 알려 줍니다")
            Text(model.perimeterRatioDifferenceText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.perimeterRatioDifferenceAccessibilityText)
                .accessibilityHint("현재 사진의 둘레 비율 차이를 알려 줍니다")
            Text(model.diagonalPerimeterRatioSumText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.diagonalPerimeterRatioSumAccessibilityText)
                .accessibilityHint("현재 사진의 대각선 둘레 비율 합을 알려 줍니다")
            Text(model.diagonalPerimeterRatioAverageText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.diagonalPerimeterRatioAverageAccessibilityText)
                .accessibilityHint("현재 사진의 대각선 둘레 비율 평균을 알려 줍니다")
            Text(model.longSideRatioSumText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.longSideRatioSumAccessibilityText)
                .accessibilityHint("현재 사진의 긴 변 비율 합을 알려 줍니다")
            Text(model.shorterSideRatioSumText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.shorterSideRatioSumAccessibilityText)
                .accessibilityHint("현재 사진의 짧은 변 비율 합을 알려 줍니다")
            Text(model.diagonalRatioSumText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.diagonalRatioSumAccessibilityText)
                .accessibilityHint("현재 사진의 대각선 비율 합을 알려 줍니다")
            Text(model.perimeterRatioSumText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.perimeterRatioSumAccessibilityText)
                .accessibilityHint("현재 사진의 둘레 비율 합을 알려 줍니다")
            Text(model.areaRatioSumText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.areaRatioSumAccessibilityText)
                .accessibilityHint("현재 사진의 넓이 비율 합을 알려 줍니다")
            Text(model.ratioSumTotalText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioSumTotalAccessibilityText)
                .accessibilityHint("현재 사진의 비율 합 총합을 알려 줍니다")
            Text(model.ratioAverageTotalText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioAverageTotalAccessibilityText)
                .accessibilityHint("현재 사진의 비율 평균 총합을 알려 줍니다")
            Text(model.ratioTotalAverageText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalAverageAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 평균을 알려 줍니다")
            Text(model.ratioTotalDifferenceText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalDifferenceAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 차이를 알려 줍니다")
            Text(model.ratioTotalRangeText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalRangeAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 범위를 알려 줍니다")
            Text(model.ratioTotalMidpointText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalMidpointAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 중간값을 알려 줍니다")
            Text(model.ratioTotalHalfRangeText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalHalfRangeAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 반범위를 알려 줍니다")
            Text(model.ratioTotalRelativeRangeText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalRelativeRangeAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 상대 범위를 알려 줍니다")
            Text(model.ratioTotalVariationText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalVariationAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 변동 계수를 알려 줍니다")
            Text(model.ratioTotalDeviationText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalDeviationAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 표준편차를 알려 줍니다")
            Text(model.ratioTotalVarianceText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalVarianceAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 분산을 알려 줍니다")
            Text(model.ratioTotalAbsoluteDeviationText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalAbsoluteDeviationAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 평균 절대 편차를 알려 줍니다")
            Text(model.ratioTotalSquareSumText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalSquareSumAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 제곱합을 알려 줍니다")
            Text(model.ratioTotalRootSquareSumText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalRootSquareSumAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 제곱근 제곱합을 알려 줍니다")
            Text(model.ratioTotalProductText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalProductAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 곱을 알려 줍니다")
            Text(model.ratioTotalGeometricMeanText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalGeometricMeanAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 기하 평균을 알려 줍니다")
            Text(model.ratioTotalHarmonicMeanText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalHarmonicMeanAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 조화 평균을 알려 줍니다")
            Text(model.ratioTotalQuadraticMeanText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.ratioTotalQuadraticMeanAccessibilityText)
                .accessibilityHint("현재 사진의 비율 총합 이차 평균을 알려 줍니다")
            HStack {
                Text("비교")
                Slider(value: Binding(get: { model.comparisonFraction }, set: { model.setComparisonFraction($0) }), in: 0...1)
                    .accessibilityLabel("원본 비교 비율")
                    .accessibilityValue(model.comparisonPercentText)
                Text(model.comparisonPercentText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(width: 44, alignment: .trailing)
                    .accessibilityLabel(model.comparisonAccessibilityText)
                    .accessibilityHint("원본이 보이는 비율을 알려 줍니다")
            }
            HStack {
                Button(model.originalButtonTitle) { model.showOriginal() }
                    .accessibilityLabel("원본 보기, 지금 \(model.comparisonAccessibilityText)")
                    .accessibilityHint("편집 전 사진을 보여 줍니다")
                Button(model.editedButtonTitle) { model.showEdited() }
                    .accessibilityLabel("편집본 보기, 지금 \(model.comparisonAccessibilityText)")
                    .accessibilityHint("편집한 사진을 보여 줍니다")
                Button(model.originalButtonTitle) { model.showOriginal() }
                    .accessibilityLabel("원본 보기, 지금 \(model.comparisonAccessibilityText)")
                    .accessibilityHint("편집 전 사진을 보여 줍니다")
                Button(model.editedButtonTitle) { model.showEdited() }
                    .accessibilityLabel("편집본 보기, 지금 \(model.comparisonAccessibilityText)")
                    .accessibilityHint("편집한 사진을 보여 줍니다")
                Button(model.comparisonToggleButtonTitle) { model.toggleComparison() }
                Button(model.comparisonCenterButtonTitle) { model.showComparisonCenter() }
                Button("비교 낮추기") { model.stepComparisonFraction(by: -0.1) }
                    .accessibilityHint("원본 비교 비율을 10% 낮춥니다")
                Button("비교 높이기") { model.stepComparisonFraction(by: 0.1) }
                    .accessibilityHint("원본 비교 비율을 10% 높입니다")
                Button(model.compositionGridButtonTitle) { model.toggleCompositionGrid() }
                    .accessibilityAddTraits(model.showsCompositionGrid ? [.isSelected] : [])
                    .accessibilityLabel(model.compositionGridAccessibilityText)
                    .accessibilityHint("사진 위에 구도를 맞추는 삼분할 선을 보이거나 숨깁니다")
            }
            Text(model.currentPresetText)
                .accessibilityLabel(model.currentPresetAccessibilityText)
                .accessibilityHint("지금 적용된 필터를 알려 줍니다")
            HStack {
                Text(model.settingsSummaryText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel(model.settingsSummaryAccessibilityText)
                    .accessibilityHint("지금 노출과 대비와 채도 값을 알려 줍니다")
                ShareLink(item: model.shareText) {
                    Label(model.shareButtonTitle, systemImage: "square.and.arrow.up")
                }
                .accessibilityLabel(model.shareAccessibilityText)
                .accessibilityHint("현재 편집 설정 요약을 공유합니다")
            }
            sliderRow("노출", value: Binding(get: { model.settings.exposure }, set: { value in model.updateSettings { $0.exposure = value } }), range: -2...2)
            HStack {
                Button("노출 낮추기") { model.stepExposure(by: -0.1) }
                    .accessibilityHint("노출을 0.1 낮춥니다")
                Button("노출 높이기") { model.stepExposure(by: 0.1) }
                    .accessibilityHint("노출을 0.1 높입니다")
            }
            sliderRow("대비", value: Binding(get: { model.settings.contrast }, set: { value in model.updateSettings { $0.contrast = value } }), range: 0.5...1.5)
            HStack {
                Button("대비 낮추기") { model.stepContrast(by: -0.05) }
                    .accessibilityHint("대비를 0.05 낮춥니다")
                Button("대비 높이기") { model.stepContrast(by: 0.05) }
                    .accessibilityHint("대비를 0.05 높입니다")
            }
            sliderRow("채도", value: Binding(get: { model.settings.saturation }, set: { value in model.updateSettings { $0.saturation = value } }), range: 0...2)
            HStack {
                Button("채도 낮추기") { model.stepSaturation(by: -0.1) }
                    .accessibilityHint("채도를 0.1 낮춥니다")
                Button("채도 높이기") { model.stepSaturation(by: 0.1) }
                    .accessibilityHint("채도를 0.1 높입니다")
            }
            Text(model.historyStatusText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(model.historyAccessibilityText)
                .accessibilityHint("되돌리기와 다시 실행 가능 여부를 알려 줍니다")
            HStack {
                Button("되돌리기") { model.undo() }
                    .disabled(!model.canUndo)
                Button(model.redoButtonTitle) { model.redo() }
                    .disabled(!model.canRedo)
                Button(model.rotateRightButtonTitle) { model.rotate() }
                    .accessibilityLabel("오른쪽 회전, 지금 \(model.rotationAccessibilityText)")
                    .accessibilityHint("사진을 시계 방향으로 90도 돌립니다")
                Button(model.rotateLeftButtonTitle) { model.rotate(by: -1) }
                    .accessibilityLabel("왼쪽 회전, 지금 \(model.rotationAccessibilityText)")
                    .accessibilityHint("사진을 반시계 방향으로 90도 돌립니다")
                Button(model.undoButtonTitle) { model.undo() }
                    .accessibilityLabel("실행 취소, \(model.historyAccessibilityText)")
                    .accessibilityHint("바로 앞 편집을 되돌립니다")
                Button(model.redoButtonTitle) { model.redo() }
                    .accessibilityLabel("다시 실행, \(model.historyAccessibilityText)")
                    .accessibilityHint("되돌린 편집을 다시 적용합니다")
                Button(model.settingsResetButtonTitle) { model.resetSettings() }
                    .accessibilityLabel(model.settingsResetAccessibilityText)
                    .accessibilityHint("노출과 대비와 채도를 기본값으로 되돌립니다")
                Button(model.exportButtonTitle(for: "PNG")) { model.exportToFile(format: .png) }
                    .accessibilityLabel("PNG 내보내기, 파일 이름 \(model.exportBaseName)")
                    .accessibilityHint("편집한 사진을 PNG 파일로 저장합니다")
                Button(model.exportButtonTitle(for: "JPEG")) { model.exportToFile(format: .jpeg(quality: model.jpegQuality)) }
                    .accessibilityLabel("JPEG 내보내기, \(model.jpegQualityAccessibilityText), 파일 이름 \(model.exportBaseName)")
                    .accessibilityHint("편집한 사진을 JPEG 파일로 저장합니다")
                if model.hasExportError {
                    Button(model.clearExportErrorButtonTitle) { model.clearExportError() }
                        .accessibilityLabel(model.exportErrorClearAccessibilityText)
                        .accessibilityHint("화면에 보이는 내보내기 오류 안내를 지웁니다")
                }
                Button(model.fullResetButtonTitle) { model.reset() }
                    .accessibilityLabel(model.resetAccessibilityText)
                    .accessibilityHint("설정과 비교와 회전과 크롭을 기본 상태로 되돌립니다")
            }
            HStack {
                Button(model.squareCropButtonTitle) { model.cropToCenterSquare() }
                Button(model.aspectCropButtonTitle(width: 4, height: 3)) { model.cropToAspectRatio(width: 4, height: 3) }
                    .accessibilityLabel("4 대 3 크롭, 지금 \(model.cropAccessibilityText)")
                    .accessibilityHint("사진을 가로 4 세로 3 비율로 자릅니다")
                Button(model.aspectCropButtonTitle(width: 16, height: 9)) { model.cropToAspectRatio(width: 16, height: 9) }
                    .accessibilityLabel("16 대 9 크롭, 지금 \(model.cropAccessibilityText)")
                    .accessibilityHint("사진을 가로 16 세로 9 비율로 자릅니다")
                Button(model.clearCropButtonTitle) { model.clearCrop() }
                Button(model.insetCropButtonTitle) { model.cropInset(fraction: 0.1) }
                Button(model.clearCropButtonTitle) { model.clearCrop() }
                    .disabled(model.cropRect == nil)
            }
            HStack {
                TextField("내보낼 파일 이름", text: Binding(get: { model.exportBaseName }, set: { model.setExportBaseName($0) }))
                    .accessibilityLabel(model.exportBaseNameAccessibilityText)
                    .accessibilityHint("내보낸 사진 파일 이름에 쓸 이름을 알려 줍니다")
                Button(model.suggestedExportNameButtonTitle) { model.useSuggestedExportBaseName() }
                    .accessibilityHint("내보낼 파일 이름을 지금 필터 이름으로 바꿉니다")
            }
            HStack {
                Text("JPEG 품질")
                Slider(value: Binding(get: { model.jpegQuality }, set: { model.setJPEGQuality($0) }), in: 0.1...1)
                    .accessibilityLabel("JPEG 품질")
                    .accessibilityValue(model.jpegQualityPercentText)
                Text(model.jpegQualityPercentText)
                    .accessibilityLabel(model.jpegQualityAccessibilityText)
                    .accessibilityHint("JPEG로 내보낼 때 쓰는 품질 비율을 알려 줍니다")
                Button("품질 낮추기") { model.stepJPEGQuality(by: -0.1) }
                    .accessibilityHint("JPEG 품질을 10% 낮춥니다")
                Button("품질 높이기") { model.stepJPEGQuality(by: 0.1) }
                    .accessibilityHint("JPEG 품질을 10% 높입니다")
                Button("품질 기본값 90%") { model.setJPEGQuality(0.9) }
                    .accessibilityHint("JPEG 품질을 기본값 90%로 되돌립니다")
            }
            HStack {
                Button(model.exportButtonTitle(for: "PNG")) { model.exportToFile(format: .png) }
                    .accessibilityLabel("PNG 내보내기, 파일 이름 \(model.exportBaseName)")
                    .accessibilityHint("편집한 사진을 PNG 파일로 저장합니다")
                Button(model.exportButtonTitle(for: "JPEG")) { model.exportToFile(format: .jpeg(quality: model.jpegQuality)) }
                    .accessibilityLabel("JPEG 내보내기, \(model.jpegQualityAccessibilityText), 파일 이름 \(model.exportBaseName)")
                    .accessibilityHint("편집한 사진을 JPEG 파일로 저장합니다")
                if model.hasExportError {
                    Button(model.clearExportErrorButtonTitle) { model.clearExportError() }
                        .accessibilityLabel(model.exportErrorClearAccessibilityText)
                        .accessibilityHint("화면에 보이는 내보내기 오류 안내를 지웁니다")
                }
                if let exportedPhoto = model.exportedPhoto {
                    ShareLink(item: exportedPhoto.url) {
                        Label("공유", systemImage: "square.and.arrow.up")
                    }
                    .accessibilityLabel(model.exportedShareAccessibilityText)
                    .accessibilityHint("내보낸 사진 파일을 공유합니다")
                }
            }
            if let exportedPhoto = model.exportedPhoto {
                Text("\(exportedPhoto.formatName) · \(exportedPhoto.byteCount) bytes")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("내보낸 사진, \(exportedPhoto.formatName), \(exportedPhoto.byteCount) bytes")
            }
            if let exportErrorMessage = model.exportErrorMessage {
                ErrorMessageView(message: exportErrorMessage)
            }
        }
        .padding()
    }

    @ViewBuilder
    private func imageView(_ image: CIImage) -> some View {
        if let rendered = model.render(image) {
            Image(decorative: rendered, scale: 1)
                .resizable()
                .scaledToFill()
        } else {
            Color.gray
        }
    }

    private func sliderRow(_ title: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        HStack {
            Text(title)
                .frame(width: 44, alignment: .leading)
            Slider(value: value, in: range)
                .accessibilityLabel(title)
                .accessibilityValue(String(format: "%.2f", value.wrappedValue))
        }
    }
}
