import Foundation

/// Reads earned Full Reset details from the official Codex app-server protocol.
///
/// The lightweight usage endpoint only exposes counts on some accounts. Newer Codex
/// builds expose the authoritative credit rows, including nullable expiration dates,
/// through `account/rateLimits/read`. Failures are intentionally non-fatal because the
/// existing OAuth usage snapshot remains usable without the enrichment.
actor CodexAppServerService {
    private struct Cache: Sendable {
        let binaryPath: String
        let codexHome: String
        let expectedCount: Int
        let snapshot: CodexOAuthService.RateLimitResetCredits
        let fetchedAt: Date
    }

    enum ServiceError: LocalizedError {
        case unavailable
        case timedOut
        case invalidResponse
        case server(String)

        var errorDescription: String? {
            switch self {
            case .unavailable: return "Codex app-server is unavailable"
            case .timedOut: return "Codex app-server did not respond in time"
            case .invalidResponse: return "Codex app-server returned an invalid response"
            case .server(let message): return message
            }
        }
    }

    private var cache: Cache?
    private var lastFailureAt: Date?
    private var tokenCache: (accountID: String?, checkedAt: Date, count: Int?)?

    func fetchLifetimeTokens(
        binaryPath: String,
        codexHome: String,
        accountID: String?,
        now: Date = Date()
    ) async -> Int? {
        if let tokenCache, tokenCache.accountID == accountID,
           now.timeIntervalSince(tokenCache.checkedAt) < 5 * 60 {
            return tokenCache.count
        }

        let count = await Task.detached(priority: .utility) {
            guard let response = try? Self.query(
                binaryPath: binaryPath,
                codexHome: codexHome,
                method: "account/usage/read",
                timeout: 5
            ) else { return nil as Int? }
            return Self.parseLifetimeTokens(response)
        }.value
        tokenCache = (accountID, now, count)
        return count
    }

    func fetchResetCredits(
        binaryPath: String,
        codexHome: String = AppConstants.codexConfigPath,
        expectedCount: Int,
        now: Date = Date()
    ) async throws -> CodexOAuthService.RateLimitResetCredits {
        if let cache,
           cache.binaryPath == binaryPath,
           cache.codexHome == codexHome,
           cache.expectedCount == expectedCount,
           now.timeIntervalSince(cache.fetchedAt) < 60 * 60 {
            return cache.snapshot
        }

        if let lastFailureAt, now.timeIntervalSince(lastFailureAt) < 60 * 60 {
            throw ServiceError.unavailable
        }

        do {
            let snapshot = try await Task.detached(priority: .utility) {
                let response = try Self.query(
                    binaryPath: binaryPath,
                    codexHome: codexHome,
                    method: "account/rateLimits/read",
                    timeout: 5
                )
                return try Self.parseRateLimitResetResponse(response)
            }.value
            cache = Cache(
                binaryPath: binaryPath,
                codexHome: codexHome,
                expectedCount: expectedCount,
                snapshot: snapshot,
                fetchedAt: now
            )
            lastFailureAt = nil
            return snapshot
        } catch {
            lastFailureAt = now
            throw error
        }
    }

    nonisolated static func parseRateLimitResetResponse(
        _ data: Data
    ) throws -> CodexOAuthService.RateLimitResetCredits {
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ServiceError.invalidResponse
        }
        if let error = root["error"] as? [String: Any] {
            throw ServiceError.server(error["message"] as? String ?? "Codex app-server request failed")
        }
        guard let result = root["result"] as? [String: Any],
              let resetBlock = result["rateLimitResetCredits"] as? [String: Any]
        else {
            throw ServiceError.invalidResponse
        }

        let availableCount = integerValue(resetBlock["availableCount"]) ?? 0
        let credits = (resetBlock["credits"] as? [[String: Any]] ?? []).map { item in
            CodexOAuthService.ResetCredit(
                status: item["status"] as? String ?? "available",
                grantedAt: unixDate(item["grantedAt"]),
                expiresAt: unixDate(item["expiresAt"])
            )
        }
        return CodexOAuthService.RateLimitResetCredits(
            availableCount: availableCount,
            applicableAvailableCount: 0,
            credits: credits
        )
    }

    nonisolated static func parseLifetimeTokens(_ data: Data) -> Int? {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let result = root["result"] as? [String: Any],
              let summary = result["summary"] as? [String: Any],
              let count = integerValue(summary["lifetimeTokens"]), count >= 0
        else { return nil }
        return count
    }

    nonisolated private static func query(
        binaryPath: String,
        codexHome: String,
        method: String,
        timeout: TimeInterval
    ) throws -> Data {
        guard FileManager.default.isExecutableFile(atPath: binaryPath) else {
            throw ServiceError.unavailable
        }

        let process = Process()
        let inputPipe = Pipe()
        let outputPipe = Pipe()
        let collector = CodexAppServerResponseCollector(responseIDs: [1, 2])

        process.executableURL = URL(fileURLWithPath: binaryPath)
        process.arguments = ["app-server", "--listen", "stdio://"]
        var environment = ProcessInfo.processInfo.environment
        environment["CODEX_HOME"] = codexHome
        process.environment = environment
        process.standardInput = inputPipe
        process.standardOutput = outputPipe
        process.standardError = FileHandle.nullDevice
        outputPipe.fileHandleForReading.readabilityHandler = { handle in
            collector.consume(handle.availableData)
        }

        defer {
            outputPipe.fileHandleForReading.readabilityHandler = nil
            try? inputPipe.fileHandleForWriting.close()
            if process.isRunning {
                process.terminate()
                process.waitUntilExit()
            }
        }

        do {
            try process.run()
        } catch {
            throw ServiceError.unavailable
        }

        let messages = requestMessages(method: method)

        func send(_ message: [String: Any]) throws {
            let encoded = try JSONSerialization.data(withJSONObject: message)
            try inputPipe.fileHandleForWriting.write(contentsOf: encoded + Data([0x0A]))
        }

        try send(messages[0])
        guard collector.wait(for: [1], timeout: timeout) else {
            throw ServiceError.timedOut
        }
        try send(messages[1])
        try send(messages[2])

        guard collector.wait(for: [2], timeout: timeout),
              let response = collector.response(for: 2)
        else {
            throw ServiceError.timedOut
        }
        return response
    }

    /// Parameterless app-server requests omit the `params` object.
    nonisolated private static func requestMessages(method: String) -> [[String: Any]] {
        var request: [String: Any] = ["method": method, "id": 2]
        if method == "account/usage/read" { request["params"] = [String: Any]() }
        return [
            [
                "method": "initialize",
                "id": 1,
                "params": [
                    "clientInfo": [
                        "name": "cc_overlay",
                        "title": "CC-Overlay",
                        "version": AppConstants.version,
                    ],
                    "capabilities": ["experimentalApi": true],
                ],
            ],
            ["method": "initialized"],
            request,
        ]
    }

    nonisolated private static func integerValue(_ value: Any?) -> Int? {
        switch value {
        case let number as NSNumber: return number.intValue
        case let text as String: return Int(text)
        default: return nil
        }
    }

    nonisolated private static func unixDate(_ value: Any?) -> Date? {
        let timestamp: TimeInterval?
        switch value {
        case let number as NSNumber: timestamp = number.doubleValue
        case let text as String: timestamp = TimeInterval(text)
        default: timestamp = nil
        }
        guard let timestamp, timestamp > 0 else { return nil }
        return Date(timeIntervalSince1970: timestamp)
    }
}

private final class CodexAppServerResponseCollector: @unchecked Sendable {
    private let responseIDs: Set<Int>
    private let lock = NSLock()
    private let semaphore = DispatchSemaphore(value: 0)
    private var buffer = Data()
    private var responses: [Int: Data] = [:]

    init(responseIDs: Set<Int>) {
        self.responseIDs = responseIDs
    }

    func response(for id: Int) -> Data? {
        lock.withLock { responses[id] }
    }

    func consume(_ data: Data) {
        guard !data.isEmpty else { return }

        lock.lock()
        defer { lock.unlock() }
        buffer.append(data)
        while let newline = buffer.firstIndex(of: 0x0A) {
            let line = Data(buffer[..<newline])
            buffer.removeSubrange(...newline)
            guard let object = try? JSONSerialization.jsonObject(with: line) as? [String: Any],
                  let id = (object["id"] as? NSNumber)?.intValue,
                  responseIDs.contains(id)
            else {
                continue
            }
            responses[id] = line
            semaphore.signal()
        }
    }

    func wait(for responseIDs: Set<Int>, timeout: TimeInterval) -> Bool {
        let deadline = DispatchTime.now() + timeout
        while !lock.withLock({ responseIDs.isSubset(of: Set(responses.keys)) }) {
            guard semaphore.wait(timeout: deadline) == .success else { return false }
        }
        return true
    }
}
