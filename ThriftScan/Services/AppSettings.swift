import Foundation
import Observation

@Observable
final class AppSettings {
    private enum Keys {
        static let backendBaseURL = "thriftscan.backendBaseURL"
        static let useMockAPI = "thriftscan.useMockAPI"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.backendBaseURLString = Self.loadURLString(from: defaults)
        self.useMockAPI = defaults.bool(forKey: Keys.useMockAPI)
    }

    /// User-editable absolute base URL, e.g. `http://192.168.1.10:8080` (no trailing slash required).
    var backendBaseURLString: String {
        didSet { defaults.set(backendBaseURLString, forKey: Keys.backendBaseURL) }
    }

    var useMockAPI: Bool {
        didSet { defaults.set(useMockAPI, forKey: Keys.useMockAPI) }
    }

    var resolvedAnalyzeURL: URL? {
        let trimmed = backendBaseURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let base = URL(string: trimmed) else { return nil }
        return base.appendingPathComponent("analyze-item")
    }

    func analyzeItemEndpoint() throws -> URL {
        guard let url = resolvedAnalyzeURL else {
            throw AnalysisAPIError.invalidURL
        }
        return url
    }

    private static func loadURLString(from defaults: UserDefaults) -> String {
        if let s = defaults.string(forKey: Keys.backendBaseURL), !s.isEmpty {
            return s
        }
        return "http://localhost:8080"
    }
}
