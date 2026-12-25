import SwiftUI

public enum AccessibilityText {
    public static func bounded(_ text: String, limit: Int = 200) -> String {
        String(text.prefix(min(max(1, limit), 200)))
    }
}

public enum ErrorAccessibilityText {
    public static func normalized(_ message: String) -> String {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "알 수 없는 오류가 생겼어요" : String(trimmed.prefix(200))
    }

    public static func label(for message: String) -> String {
        "오류, \(normalized(message))"
    }

    public static func hint(for message: String) -> String {
        normalized(message) == "알 수 없는 오류가 생겼어요" ? "다시 시도해 보세요" : "안내를 확인하고 다시 시도해 보세요"
    }
}

public struct ErrorMessageView: View {
    public let message: String

    public init(message: String) {
        self.message = ErrorAccessibilityText.normalized(message)
    }

    public var body: some View {
        Label(message, systemImage: "exclamationmark.triangle")
            .foregroundStyle(.red)
            .accessibilityLabel(ErrorAccessibilityText.label(for: message))
            .accessibilityHint(ErrorAccessibilityText.hint(for: message))
    }
}
