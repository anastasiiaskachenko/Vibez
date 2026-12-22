import Testing
@testable import Vibez

struct FoundationModelsTests {

    @Test("Generates questions with the local foundation model", .enabled(if: FoundationModelsService().isAvailable, "Foundation model is not available"))
    func testReflectionQuestionGeneration() async throws {
        let service = FoundationModelsService()

        let questions = try await service.generateQuestions(for: Movie.mock.overview)

        #expect(!questions.isEmpty)
        print("[Foundation model] Generated \(questions.count) questions:")
        for (index, question) in questions.enumerated() {
            print("\(index + 1). \(question)")
        }
    }
}
