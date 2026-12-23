import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = CoinViewModel()

    // При першому запуску беремо мову застосунку, потім запам'ятовуємо вибір.
    @AppStorage("language") private var language = Bundle.main.preferredLocalizations.first ?? "uk"

    private var direction: LayoutDirection {
        language == "ar" ? .rightToLeft : .leftToRight
    }

    var body: some View {
        VStack(spacing: 12) {
            Text("market.title")
                .font(.largeTitle.bold())
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)

            // Назви мов завжди відображаються рідною мовою.
            Picker("market.language", selection: $language) {
                Text(verbatim: "Українська").tag("uk")
                Text(verbatim: "English").tag("en")
                Text(verbatim: "العربية").tag("ar")
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            marketContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.top)
        // Locale обирає переклад з каталогу, а layoutDirection задає напрямок.
        .environment(\.locale, Locale(identifier: language))
        .environment(\.layoutDirection, direction)
        .task { await viewModel.loadCoins() }
    }

    @ViewBuilder
    private var marketContent: some View {
        switch viewModel.status {
        case .loading:
            ProgressView("market.loading")
        case .empty, .failed:
            VStack(spacing: 12) {
                if viewModel.status == .empty {
                    Text("market.empty")
                } else {
                    Text("market.error")
                }
                Button("market.retry") {
                    Task { await viewModel.loadCoins() }
                }
                .buttonStyle(.borderedProminent)
            }
            .multilineTextAlignment(.center)
            .padding()
        case .loaded:
            // Напрямок рядків змінюється, а контейнер прокрутки залишається стабільним.
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(viewModel.coins) { coin in
                        CoinRow(coin: coin)
                            .padding(.vertical, 6)
                        Divider()
                    }
                }
                .padding(.horizontal)
                .environment(\.layoutDirection, direction)
            }
            .environment(\.layoutDirection, .leftToRight)
            .refreshable { await viewModel.loadCoins() }
        }
    }
}

private struct CoinRow: View {
    let coin: Coin
    @Environment(\.locale) private var locale

    var body: some View {
        // HStack та leading автоматично змінюють розташування елементів у RTL.
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                AsyncImage(url: coin.image) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    Image(systemName: "dollarsign.circle").foregroundColor(.secondary)
                }
                .frame(width: 36, height: 36)
                .accessibilityHidden(true)

                VStack(alignment: .leading) {
                    Text(verbatim: coin.name).font(.headline)
                    Text(verbatim: coin.symbol.uppercased())
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if let price = coin.price {
                    Text(price, format: .currency(code: "USD").precision(.fractionLength(2...6)).locale(locale))
                        .fontWeight(.semibold)
                } else {
                    Text("market.missing")
                }
            }

            HStack {
                Text("market.change").foregroundColor(.secondary)
                Spacer()
                if let change = coin.change {
                    // CoinGecko вже повертає відсотки, а формат percent очікує частку.
                    Text(change / 100, format: .percent.precision(.fractionLength(2)).locale(locale))
                        .foregroundColor(change < 0 ? .red : .green)
                } else {
                    Text("market.missing")
                }
            }
            .font(.subheadline)

            HStack {
                Text("market.cap").foregroundColor(.secondary)
                Spacer()
                if let cap = coin.marketCap {
                    Text(cap, format: .currency(code: "USD").precision(.fractionLength(0)).locale(locale))
                } else {
                    Text("market.missing")
                }
            }
            .font(.subheadline)
        }
        .padding(.vertical, 6)
    }
}
