import Foundation

struct CodexAccountProfile: Decodable, Identifiable {
    let displayName: String
    let codexHome: String
    let isEnabled: Bool

    var id: String { codexHome }

    static func discover(
        defaults: UserDefaults = .standard,
        userHome: URL = FileManager.default.homeDirectoryForCurrentUser,
        currentHome: String = AppConstants.codexConfigPath
    ) -> [Self] {
        let stored = ["codexAccountProfiles.v2", "codexAccountProfiles.v1"].lazy.compactMap { key in
            defaults.data(forKey: key).flatMap { try? JSONDecoder().decode([Self].self, from: $0) }
        }.first ?? []

        func normalizedPath(_ path: String) -> String {
            let trimmed = path.trimmingCharacters(in: .whitespacesAndNewlines)
            let expanded = trimmed.hasPrefix("~/") ? userHome.path + String(trimmed.dropFirst()) : trimmed
            return URL(fileURLWithPath: expanded, isDirectory: true).standardizedFileURL
                .resolvingSymlinksInPath().path
        }

        let currentPath = normalizedPath(currentHome)
        var profiles: [Self] = []
        var seen: Set<String> = []
        for profile in stored where !profile.codexHome.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let path = normalizedPath(profile.codexHome)
            guard seen.insert(path).inserted else { continue }
            profiles.append(Self(displayName: profile.displayName, codexHome: path, isEnabled: profile.isEnabled))
        }
        if seen.insert(currentPath).inserted {
            profiles.insert(Self(displayName: "Default", codexHome: currentPath, isEnabled: true), at: 0)
        }

        let defaultHome = userHome.appendingPathComponent(".codex", isDirectory: true)
        let accountsHome = userHome.appendingPathComponent(".codex-accounts", isDirectory: true)
        let directories = (try? FileManager.default.contentsOfDirectory(
            at: accountsHome,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )) ?? []
        for candidate in [defaultHome] + directories.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            let path = normalizedPath(candidate.path)
            guard seen.insert(path).inserted,
                  FileManager.default.fileExists(atPath: "\(path)/auth.json")
            else { continue }
            let label = candidate == defaultHome ? "Default" : candidate.lastPathComponent
            profiles.append(Self(displayName: label, codexHome: path, isEnabled: true))
        }

        return profiles
    }
}

struct CodexProfileUsage: Identifiable {
    let profile: CodexAccountProfile
    let data: ProviderUsageData

    var id: String { profile.id }
}
