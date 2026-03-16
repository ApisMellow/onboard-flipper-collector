// OnboardFlipperTests/KeychainHelperTests.swift
import Testing
import Foundation
@testable import OnboardFlipper

@Suite("KeychainHelper")
struct KeychainHelperTests {

    @Test("Save and retrieve a value")
    func saveAndRetrieve() throws {
        let key = "test-api-key-\(UUID().uuidString)"
        defer { KeychainHelper.delete(key: key) }

        try KeychainHelper.save(key: key, value: "sk-test-12345")
        let retrieved = KeychainHelper.retrieve(key: key)
        #expect(retrieved == "sk-test-12345")
    }

    @Test("Retrieve returns nil for missing key")
    func retrieveMissing() {
        let result = KeychainHelper.retrieve(key: "nonexistent-key-\(UUID().uuidString)")
        #expect(result == nil)
    }

    @Test("Delete removes value")
    func deleteRemoves() throws {
        let key = "test-delete-\(UUID().uuidString)"
        try KeychainHelper.save(key: key, value: "temporary")
        KeychainHelper.delete(key: key)
        let result = KeychainHelper.retrieve(key: key)
        #expect(result == nil)
    }

    @Test("Save overwrites existing value")
    func saveOverwrites() throws {
        let key = "test-overwrite-\(UUID().uuidString)"
        defer { KeychainHelper.delete(key: key) }

        try KeychainHelper.save(key: key, value: "first")
        try KeychainHelper.save(key: key, value: "second")
        let retrieved = KeychainHelper.retrieve(key: key)
        #expect(retrieved == "second")
    }
}
