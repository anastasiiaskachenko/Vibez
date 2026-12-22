import Testing
@testable import Vibez

struct LlamaModelsTests {
    @Test("Generates questions with the local Llama model", .enabled(if: LlamaModelService().isAvailable, "Llama model not downloaded"))
    func testReflectionQuestionGeneration() async throws {
        let service = LlamaModelService()

        let questions = try await service.generateQuestions(for: Movie.mock.overview)

        #expect(!questions.isEmpty)
        print("[Llama] Generated \(questions.count) questions:")
        for (index, question) in questions.enumerated() {
            print("\(index + 1). \(question)")
        }
    }
}
