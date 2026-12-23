import Foundation

// Одна монета з відповіді CoinGecko. Деякі показники можуть бути відсутні.
struct Coin: Identifiable, Decodable {
    let id: String
    let name: String
    let symbol: String
    let image: URL?
    let price: Double?
    let marketCap: Double?
    let change: Double?

    // Зіставляємо назви властивостей Swift з полями JSON.
    enum CodingKeys: String, CodingKey {
        case id, name, symbol, image
        case price = "current_price"
        case marketCap = "market_cap"
        case change = "price_change_percentage_24h"
    }
}
