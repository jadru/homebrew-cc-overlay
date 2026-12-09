import Foundation

/// Incrementally reads recent Claude Code JSONL transcripts. A full file is parsed
/// once; subsequent scans read only bytes appended after the prior offset.
struct ClaudeSessionScanner: Sendable {
    struct FileState: Sendable {
        let offset: UInt64
        let modificationDate: Date
        let entries: [ParsedUsageEntry]
        let trailingLine: Data
    }

    struct ScanResult: Sendable {
        let entries: [ParsedUsageEntry]
        let fileStates: [String: FileState]
    }

    static func scan(
        projectsPath: String,
        previousStates: [String: FileState],
        now: Date = Date()
    ) throws -> ScanResult {
        let fileManager = FileManager.default
        let projectsURL = URL(fileURLWithPath: projectsPath)
        guard fileManager.fileExists(atPath: projectsURL.path) else {
            return ScanResult(entries: [], fileStates: [:])
        }

        let cutoff = now.addingTimeInterval(-AppConstants.claudeTranscriptLookback)
        let projectDirectories = try fileManager.contentsOfDirectory(
            at: projectsURL,
            includingPropertiesForKeys: [.isDirectoryKey]
        )

        var nextStates: [String: FileState] = [:]

        for projectDirectory in projectDirectories {
            guard (try? projectDirectory.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true
            else { continue }

            let files: [URL]
            do {
                files = try fileManager.contentsOfDirectory(
                    at: projectDirectory,
                    includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey]
                ).filter { $0.pathExtension == "jsonl" }
            } catch {
                continue
            }

            for file in files {
                let previous = previousStates[file.path]
                do {
                    nextStates[file.path] = try readTranscript(file, previous: previous, cutoff: cutoff)
                } catch {
                    // A transcript can be rotated or become unreadable while another session is active.
                    if let previous, previous.modificationDate >= cutoff {
                        nextStates[file.path] = previous
                    }
                }
            }
        }

        return ScanResult(
            entries: nextStates.values.flatMap(\.entries),
            fileStates: nextStates
        )
    }

    static func hasRecentSession(
        projectsPath: String,
        now: Date = Date()
    ) -> Bool {
        let fileManager = FileManager.default
        let projectsURL = URL(fileURLWithPath: projectsPath)
        guard let projectDirectories = try? fileManager.contentsOfDirectory(
            at: projectsURL,
            includingPropertiesForKeys: [.isDirectoryKey]
        ) else {
            return false
        }

        let cutoff = now.addingTimeInterval(-AppConstants.claudeTranscriptLookback)
        for projectDirectory in projectDirectories {
            guard (try? projectDirectory.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true,
                  let files = try? fileManager.contentsOfDirectory(
                      at: projectDirectory,
                      includingPropertiesForKeys: [.contentModificationDateKey]
                  )
            else {
                continue
            }

            if files.contains(where: { file in
                file.pathExtension == "jsonl" &&
                    ((try? file.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast) >= cutoff
            }) {
                return true
            }
        }

        return false
    }

    private static func readTranscript(_ file: URL, previous: FileState?, cutoff: Date) throws -> FileState? {
        let values = try file.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey, .isRegularFileKey])
        guard values.isRegularFile == true,
              let modificationDate = values.contentModificationDate,
              modificationDate >= cutoff,
              let fileSize = values.fileSize
        else { return nil }

        let size = UInt64(fileSize)
        if let previous, previous.offset == size, previous.modificationDate == modificationDate {
            return previous
        }

        let incremental = previous.flatMap { size > $0.offset ? $0 : nil }
        let addedData: Data
        if let incremental {
            addedData = try readAppendedData(from: file, offset: incremental.offset)
        } else {
            addedData = try Data(contentsOf: file)
        }
        let parsed = JSONLParser.parseCompleteLines(
            in: (incremental?.trailingLine ?? Data()) + addedData,
            sessionId: file.deletingPathExtension().lastPathComponent,
            projectName: file.deletingLastPathComponent().lastPathComponent
        )
        return FileState(
            offset: (incremental?.offset ?? 0) + UInt64(addedData.count),
            modificationDate: modificationDate,
            entries: (incremental?.entries ?? []) + parsed.entries,
            trailingLine: parsed.trailingLine
        )
    }

    private static func readAppendedData(from file: URL, offset: UInt64) throws -> Data {
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        try handle.seek(toOffset: offset)
        return try handle.readToEnd() ?? Data()
    }
}
