import Foundation

enum AppResources {
    private final class BundleLocator: NSObject {}

    static let bundle = bundle(in: .main) ?? bundle(in: Bundle(for: BundleLocator.self))

    static func bundle(in host: Bundle) -> Bundle? {
        let filename = "CC-Overlay_CCOverlay.bundle"
        let directories = [
            host.resourceURL,
            host.bundleURL,
            host.bundleURL.deletingLastPathComponent(),
        ]
        return directories.lazy
            .compactMap { $0?.appendingPathComponent(filename, isDirectory: true) }
            .compactMap(Bundle.init(url:))
            .first
    }
}
