import SwiftUI

public enum ErrorAccessibilityText {
    public static func normalized(_ message: String) -> String {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "알 수 없는 오류가 생겼어요" : String(trimmed.prefix(200))
    }

    public static func label(for message: String) -> String {
        "오류, \(normalized(message))"
    }
}

public struct ErrorMessageView: View {
    public let message: String

    public init(message: String) {
        self.message = ErrorAccessibilityText.normalized(message)
    }

    public var body: some View {
        Text(message)
            .foregroundStyle(.red)
            .accessibilityLabel(ErrorAccessibilityText.label(for: message))
    }
}
