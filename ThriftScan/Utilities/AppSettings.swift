import Foundation
import Combine

final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private let baseURLKey = "backendBaseURL"
    private let useMockKey = "useMockData"

    @Published var baseURL: String {
        didSet { UserDefaults.standard.set(baseURL, forKey: baseURLKey) }
    }

    @Published var useMockData: Bool {
        didSet { UserDefaults.standard.set(useMockData, forKey: useMockKey) }
    }

    private init() {
        self.baseURL = UserDefaults.standard.string(forKey: "backendBaseURL") ?? "http://localhost:8000"
        self.useMockData = UserDefaults.standard.bool(forKey: "useMockData")
    }
}
