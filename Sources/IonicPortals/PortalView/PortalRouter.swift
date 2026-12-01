import Foundation
import Capacitor

struct PortalRouter: Router {
    var index: String
    var assetMaps: [AssetMap]
    var basePath: String = ""

    func route(for path: String) -> String {
        let path = "/" + path.split(separator: "/").reduce(into: [Substring]()) { segments, segment in
            switch segment {
            case ".": break
            case "..": _ = segments.popLast()
            default: segments.append(segment)
            }
        }.joined(separator: "/")
        let pathUrl = URL(fileURLWithPath: path)
        if pathUrl.pathExtension.isEmpty {
            return basePath + "/\(index)"
        }

        return assetMaps.lazy.compactMap { $0.path(for: path) }.first ?? basePath + path
    }
}

extension AssetMap {
    func path(for virtualPath: String) -> String? {
        guard virtualPath.hasPrefix(self.virtualPath) else { return nil }
        let relativeAssetPath = virtualPath.dropFirst(self.virtualPath.count)
        guard relativeAssetPath.isEmpty
                || relativeAssetPath.hasPrefix("/")
                || self.virtualPath.hasSuffix("/")
        else { return nil }

        let assetUrl = "\(startDir)/\(relativeAssetPath)"
            .split(separator: "/")
            .reduce(bundle.bundleURL) { $0.appendingPathComponent(String($1)) }
        return FileManager.default.fileExists(atPath: assetUrl.path) ? assetUrl.path : nil
    }
}
