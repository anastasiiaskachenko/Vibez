import Foundation
import SwiftLlama

let temperature: CFloat = 0.3
let seed: UInt32 = 0
let topP: Float = 0.9

enum LlamaModelServiceError: LocalizedError {
    case modelUnavailable
    case generationFailed(String)

    var errorDescription: String? {
        switch self {
        case .modelUnavailable:
            return "Model is not downloaded yet."
        case .generationFailed(let error):
            return "Failed to generate reflection prompt: \(error)"
        }
    }
}

nonisolated struct LlamaModelService: LLMWorkerServiceProtocol {
    var isAvailable: Bool {
        return LlamaModelManager.shared.isModelReady
    }

    func generateQuestions(for overview: String) async throws -> [String] {
        guard isAvailable else {
            throw  LlamaModelServiceError.modelUnavailable
        }

        let llamaService = await LlamaModelManager.shared.sharedLlamaService()

        let messages = [
            LlamaChatMessage(role: .system, content: Prompt.reflection),
            LlamaChatMessage(role: .user, content: "Movie overview: \(overview)")
        ]

        var fullResponse = ""

        do {
            let stream = try await llamaService.streamCompletion(
                    of: messages,
                    samplingConfig: .init(
                        temperature: temperature,
                        seed: seed,
                        topP: topP
                    )
                )

            for try await token in stream {
                fullResponse += token
            }

        } catch let error as CancellationError {
            throw error
        } catch {
            throw LlamaModelServiceError.generationFailed(error.localizedDescription)
        }

        let questions = parseLLMResponseBody(responseBody: fullResponse)
            guard !questions.isEmpty else {
                throw LlamaModelServiceError.generationFailed("Invalid questions, count is 0.")
            }
            return questions
    }
}
