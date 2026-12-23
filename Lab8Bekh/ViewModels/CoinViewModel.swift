import Foundation
import Combine

@MainActor
final class CoinViewModel: ObservableObject {
    // View обирає переклад відповідно до стану завантаження.
    enum Status {
        case loading, loaded, empty, failed
    }

    @Published private(set) var status: Status = .loading
    @Published private(set) var coins: [Coin] = []
    private let service = CoinService()

    func loadCoins() async {
        if coins.isEmpty { status = .loading }
        do {
            coins = try await service.fetchCoins()
            status = coins.isEmpty ? .empty : .loaded
        } catch {
            status = .failed
        }
    }
}
