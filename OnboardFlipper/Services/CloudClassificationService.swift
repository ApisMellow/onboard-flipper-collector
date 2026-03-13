// Services/CloudClassificationService.swift
import Foundation
import UIKit
import os

enum CloudClassificationService {
    private static let apiURL = URL(string: "https://api.openai.com/v1/chat/completions")!
    private static let model = "gpt-4.1-mini"
    private static let maxImageDimension: CGFloat = 1568
    static let keychainKey = "openai-api-key"

    private static let prompt = """
        Identify the pinball table in this photo. \
        Read any visible text on the playfield, backglass, or translite carefully. \
        Be precise with the exact title. \
        Respond with ONLY this JSON, no other text: {"tableName": "<string>"}
        """

    // MARK: - Public API

    static func classify(image: UIImage) async throws -> String {
        guard let apiKey = KeychainHelper.retrieve(key: keychainKey), !apiKey.isEmpty else {
            throw CloudError.noAPIKey
        }

        let base64 = try encodeImage(image)

        let requestBody: [String: Any] = [
            "model": model,
            "max_tokens": 256,
            "temperature": 0.0,
            "messages": [
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "image_url",
                            "image_url": [
                                "url": "data:image/jpeg;base64,\(base64)",
                                "detail": "high"
                            ]
                        ],
                        [
                            "type": "text",
                            "text": prompt
                        ]
                    ]
                ]
            ]
        ]

        var request = URLRequest(url: apiURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        request.timeoutInterval = 30

        AppLogger.cloud.info("Sending image to OpenAI Vision API")

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            if (error as NSError).code == NSURLErrorNotConnectedToInternet ||
               (error as NSError).code == NSURLErrorNetworkConnectionLost {
                throw CloudError.networkUnavailable
            }
            throw CloudError.networkUnavailable
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw CloudError.serverError
        }

        let body = String(data: data, encoding: .utf8) ?? ""

        guard httpResponse.statusCode == 200 else {
            throw mapHTTPError(statusCode: httpResponse.statusCode, body: body)
        }

        // Parse response JSON to get the content text
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let message = choices.first?["message"] as? [String: Any],
              let content = message["content"] as? String else {
            AppLogger.cloud.error("Failed to parse OpenAI response: \(body)")
            throw CloudError.serverError
        }

        guard let tableName = parseTableName(from: content) else {
            AppLogger.cloud.error("Could not extract table name from: \(content)")
            throw CloudError.serverError
        }

        AppLogger.cloud.info("Cloud identified: \(tableName)")
        return tableName
    }

    /// Check if an API key is configured.
    static var hasAPIKey: Bool {
        guard let key = KeychainHelper.retrieve(key: keychainKey) else { return false }
        return !key.isEmpty
    }

    // MARK: - Image Encoding

    private static func encodeImage(_ image: UIImage) throws -> String {
        // Resize if needed
        let size = image.size
        var targetSize = size
        if max(size.width, size.height) > maxImageDimension {
            let scale = maxImageDimension / max(size.width, size.height)
            targetSize = CGSize(width: size.width * scale, height: size.height * scale)
        }

        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }

        guard let jpegData = resized.jpegData(compressionQuality: 0.90) else {
            throw CloudError.invalidImage
        }

        return jpegData.base64EncodedString()
    }

    // MARK: - Response Parsing

    static func parseTableName(from text: String) -> String? {
        var cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)

        // Handle markdown code blocks
        if cleaned.hasPrefix("```") {
            let lines = cleaned.components(separatedBy: "\n")
            cleaned = lines.dropFirst().joined(separator: "\n")
            if let end = cleaned.range(of: "```") {
                cleaned = String(cleaned[cleaned.startIndex..<end.lowerBound])
            }
            cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // Try parsing as JSON directly
        if let name = extractTableNameFromJSON(cleaned) {
            return name
        }

        // Scan for {...} in the text
        if let start = cleaned.range(of: "{"),
           let end = cleaned.range(of: "}", range: start.upperBound..<cleaned.endIndex) {
            let jsonString = String(cleaned[start.lowerBound...end.lowerBound])
            if let name = extractTableNameFromJSON(jsonString) {
                return name
            }
        }

        // Fallback: return the raw text (may be just the table name)
        let fallback = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        return fallback.isEmpty ? nil : fallback
    }

    private static func extractTableNameFromJSON(_ text: String) -> String? {
        guard let data = text.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let name = json["tableName"] as? String else {
            return nil
        }
        return name
    }

    // MARK: - Error Mapping

    static func mapHTTPError(statusCode: Int, body: String) -> CloudError {
        // Check body for quota errors (OpenAI returns 429 for both rate limit AND quota)
        if body.contains("insufficient_quota") || body.contains("billing") {
            return .insufficientCredits
        }

        switch statusCode {
        case 401:
            return .invalidAPIKey
        case 402:
            return .insufficientCredits
        case 429:
            return .rateLimited
        default:
            return .serverError
        }
    }

    // MARK: - Errors

    enum CloudError: Error, LocalizedError, Equatable {
        case noAPIKey
        case invalidAPIKey
        case insufficientCredits
        case rateLimited
        case networkUnavailable
        case serverError
        case invalidImage

        var errorDescription: String? {
            switch self {
            case .noAPIKey:
                return "No API key configured. Add your OpenAI API key in Settings."
            case .invalidAPIKey:
                return "Invalid API key. Check your key in Settings."
            case .insufficientCredits:
                return "Out of OpenAI credits. Add credits at platform.openai.com"
            case .rateLimited:
                return "Too many requests. Try again in a moment."
            case .networkUnavailable:
                return "No internet connection."
            case .serverError:
                return "OpenAI is having issues. Try again later."
            case .invalidImage:
                return "Could not encode image for upload."
            }
        }
    }
}
