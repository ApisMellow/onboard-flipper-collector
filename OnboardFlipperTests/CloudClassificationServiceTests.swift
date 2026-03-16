// CloudClassificationServiceTests.swift
import Testing
import Foundation
@testable import OnboardFlipper

@Suite("CloudClassificationService")
struct CloudClassificationServiceTests {

    @Test("Parse valid JSON response")
    func parseValidJSON() throws {
        let raw = #"{"tableName": "Medieval Madness"}"#
        let result = CloudClassificationService.parseTableName(from: raw)
        #expect(result == "Medieval Madness")
    }

    @Test("Parse JSON wrapped in markdown code block")
    func parseMarkdownJSON() throws {
        let raw = """
        ```json
        {"tableName": "Attack From Mars"}
        ```
        """
        let result = CloudClassificationService.parseTableName(from: raw)
        #expect(result == "Attack From Mars")
    }

    @Test("Parse JSON embedded in extra text")
    func parseEmbeddedJSON() throws {
        let raw = #"I think this is {"tableName": "Twilight Zone"} based on the artwork."#
        let result = CloudClassificationService.parseTableName(from: raw)
        #expect(result == "Twilight Zone")
    }

    @Test("Returns raw text when no JSON found")
    func fallbackToRawText() throws {
        let raw = "Medieval Madness"
        let result = CloudClassificationService.parseTableName(from: raw)
        #expect(result == "Medieval Madness")
    }

    @Test("Map HTTP 401 to invalidAPIKey")
    func map401() {
        let error = CloudClassificationService.mapHTTPError(statusCode: 401, body: "")
        #expect(error == .invalidAPIKey)
    }

    @Test("Map HTTP 429 to rateLimited")
    func map429() {
        let error = CloudClassificationService.mapHTTPError(statusCode: 429, body: "")
        #expect(error == .rateLimited)
    }

    @Test("Map HTTP 402 to insufficientCredits")
    func map402() {
        let error = CloudClassificationService.mapHTTPError(statusCode: 402, body: "")
        #expect(error == .insufficientCredits)
    }

    @Test("Map insufficient_quota in body to insufficientCredits")
    func mapQuotaBody() {
        let body = #"{"error": {"code": "insufficient_quota", "message": "You exceeded your current quota"}}"#
        let error = CloudClassificationService.mapHTTPError(statusCode: 429, body: body)
        #expect(error == .insufficientCredits)
    }

    @Test("Map HTTP 500 to serverError")
    func map500() {
        let error = CloudClassificationService.mapHTTPError(statusCode: 500, body: "")
        #expect(error == .serverError)
    }
}
