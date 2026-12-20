import Foundation
import FoundationModels

enum AppleModel {
    static var available: Bool { SystemLanguageModel.default.isAvailable }

    static func prewarm() {
        LanguageModelSession().prewarm()
    }

    static func complete(_ messages: [ChatMessage], maxTokens: Int?, temperature: Double,
                         onText: @escaping @Sendable (String) -> Void) async throws -> String {
        // Отдельная сессия для каждой правки, чтобы переписки не смешивались.
        let instructions = messages.filter { $0.role == "system" }.map(\.content).joined(separator: "\n")
        // Если склеить демонстрационные пары с запросом, модель вернёт и чужие примеры.
        guard let prompt = messages.last(where: { $0.role == "user" })?.content else {
            throw LLMError.emptyAppleResponse
        }
        let session = LanguageModelSession(instructions: instructions)
        let options = GenerationOptions(temperature: temperature, maximumResponseTokens: maxTokens)
        var result = ""
        for try await snapshot in session.streamResponse(to: prompt, options: options) {
            try Task.checkCancellation()
            result = Prompts.clean(snapshot.content)
            onText(result)
        }
        guard !result.isEmpty else { throw LLMError.emptyAppleResponse }
        return result
    }
}
