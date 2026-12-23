import Foundation

struct CoinService {
    // Отримуємо 20 найбільших монет за капіталізацією. Ціни в доларах США.
    func fetchCoins() async throws -> [Coin] {
        let address = "https://api.coingecko.com/api/v3/coins/markets"
            + "?vs_currency=usd&order=market_cap_desc&per_page=20&page=1"
        guard let url = URL(string: address) else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        // Сервер повертає масив об'єктів.
        return try JSONDecoder().decode([Coin].self, from: data)
    }
}
