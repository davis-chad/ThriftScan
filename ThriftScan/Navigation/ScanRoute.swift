import Foundation

enum ScanRoute: Hashable {
    case price
    case result(AnalysisResponse)
}
