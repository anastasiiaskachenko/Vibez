import Testing
@testable import Vibez

@MainActor
struct LLMResponseParserTests {
    private let question = "What did you think of the ending?"

    @Test func testSplitsResponseIntoOneQuestionPerLine() {
        let response = """
        What did you think of the ending?
        Which character changed the most?
        """

        let questions = parseLLMResponseBody(responseBody: response)

        #expect(questions == [
            "What did you think of the ending?",
            "Which character changed the most?"
        ])
    }

    @Test(arguments: [
        "1. What did you think of the ending?",
        "10. What did you think of the ending?",
        "2.What did you think of the ending?",
        "- What did you think of the ending?",
        "* What did you think of the ending?",
        "• What did you think of the ending?",
        "   3. What did you think of the ending?   "
    ])
    func testStripsListMarkersAndWhitespace(line: String) {
        #expect(parseLLMResponseBody(responseBody: line) == [question])
    }

    @Test func testDropsEmptyAndBlankLines() {
        let response = "\n\nWhat did you think of the ending?\n   \n"

        #expect(parseLLMResponseBody(responseBody: response) == [question])
    }

    @Test func testDropsLinesOfTenCharactersOrFewer() {
        let tenCharacters = String(repeating: "a", count: 10)
        let elevenCharacters = String(repeating: "a", count: 11)
        let response = "Sure!\n\(tenCharacters)\n\(elevenCharacters)"

        #expect(parseLLMResponseBody(responseBody: response) == [elevenCharacters])
    }

    @Test func testDropsChatTemplateTokens() {
        let response = """
        <|im_start|>assistant
        What did you think of the ending?
        <|im_end|> end of response
        """

        #expect(parseLLMResponseBody(responseBody: response) == [question])
    }

    @Test func testReturnsEmptyArrayForEmptyResponse() {
        #expect(parseLLMResponseBody(responseBody: "").isEmpty)
    }

    @Test func testParsesTypicalModelResponse() {
        let response = """
        Sure!

        1. What did you think of the ending?
        2. Which character changed the most?
        3. Would you watch it again, and why?
        <|im_end|>
        """

        #expect(parseLLMResponseBody(responseBody: response) == [
            "What did you think of the ending?",
            "Which character changed the most?",
            "Would you watch it again, and why?"
        ])
    }

    @Test func testKeepsNumbersThatArePartOfTheQuestion() {
        let line = "2001: A Space Odyssey — what did the monolith mean to you?"

        withKnownIssue("The list-marker regex also strips leading numbers that belong to the question") {
            #expect(parseLLMResponseBody(responseBody: line) == [line])
        }
    }
}
