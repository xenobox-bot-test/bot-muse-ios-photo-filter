import SwiftUI

public enum ErrorAccessibilityText {
    public static func label(for message: String) -> String {
        "오류, \(message)"
    }
}

public struct ErrorMessageView: View {
    public let message: String

    public init(message: String) {
        self.message = message
    }

    public var body: some View {
        Text(message)
            .foregroundStyle(.red)
            .accessibilityLabel(ErrorAccessibilityText.label(for: message))
    }
}
