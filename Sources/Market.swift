import SwiftUI
import Charts

struct Asset: Identifiable {
    let gecko, ticker, name, kind: String
    var price, change: Double
    let color: UInt
    var id: String { ticker }

    // цены — снимок из HTML; криптовалюта обновляется из CoinGecko
    static let snapshot: [Asset] = [
        .init(gecko: "bitcoin", ticker: "BTC", name: "Bitcoin", kind: "c", price: 3601698.78, change: -8.95, color: 0xf7931a),
        .init(gecko: "ethereum", ticker: "ETH", name: "Ethereum", kind: "c", price: 109796.86, change: -12.74, color: 0x8c9eff),
        .init(gecko: "tether-gold", ticker: "XAUT", name: "Золото", kind: "c", price: 312730.16, change: -0.29, color: 0xffcc4d),
        .init(gecko: "the-open-network", ticker: "GRAM", name: "Gram", kind: "c", price: 64.93, change: -0.43, color: 0x4db2ff),
        .init(gecko: "solana", ticker: "SOL", name: "Solana", kind: "c", price: 4707.12, change: -6.93, color: 0xb57bff),
        .init(gecko: "binancecoin", ticker: "BNB", name: "BNB", kind: "c", price: 35325.54, change: -10.37, color: 0xf3ba2f),
        .init(gecko: "ripple", ticker: "XRP", name: "XRP", kind: "c", price: 60.95, change: -4.39, color: 0xcfd8ff),
        .init(gecko: "tron", ticker: "TRX", name: "TRON", kind: "c", price: 21.26, change: -6.14, color: 0xff5a5f),
        .init(gecko: "dogecoin", ticker: "DOGE", name: "Dogecoin", kind: "c", price: 3.67, change: -16.75, color: 0xe0b94a),
        .init(gecko: "litecoin", ticker: "LTC", name: "Litecoin", kind: "c", price: 2697.59, change: -10.62, color: 0x8fb4ff),
        .init(gecko: "cardano", ticker: "ADA", name: "Cardano", kind: "c", price: 10.10, change: -8.56, color: 0x5aa0ff),
        .init(gecko: "sui", ticker: "SUI", name: "Sui", kind: "c", price: 46.44, change: -6.89, color: 0x6cc4ff),
        .init(gecko: "stellar", ticker: "XLM", name: "Stellar", kind: "c", price: 9.02, change: -7.02, color: 0xcfd8ff),
        .init(gecko: "hyperliquid", ticker: "HYPE", name: "Hyperliquid", kind: "c", price: 4952.02, change: -5.86, color: 0x7ff0d0),
        .init(gecko: "notcoin", ticker: "NOT", name: "Notcoin", kind: "c", price: 0.01727, change: -12.88, color: 0xcfd8ff),
        .init(gecko: "tether", ticker: "USDT", name: "Доллары", kind: "c", price: 83.26, change: -0.26, color: 0x3cd6a0),
        .init(gecko: "lighter", ticker: "LIT", name: "Lighter", kind: "c", price: 174.63, change: -5.36, color: 0xcfd8ff),
        .init(gecko: "adi-chain", ticker: "ADI", name: "ADI", kind: "c", price: 587.11, change: 0.05, color: 0x8f7bff),
        .init(gecko: "tac", ticker: "TAC", name: "TAC", kind: "c", price: 0.0613, change: -23.24, color: 0xa45bff),
        .init(gecko: "zcash", ticker: "ZEC", name: "Zcash", kind: "c", price: 69341.75, change: -10.52, color: 0xf4b728),
        .init(gecko: "monero", ticker: "XMR", name: "Monero", kind: "c", price: 21393.59, change: -16.83, color: 0xff6600),
        .init(gecko: "chainlink", ticker: "LINK", name: "Chainlink", kind: "c", price: 604.18, change: -9.68, color: 0x5a8bff),
        .init(gecko: "bittensor", ticker: "TAO", name: "Bittensor", kind: "c", price: 11822.89, change: -10.49, color: 0xcfd8ff),
        .init(gecko: "bitcoin-cash", ticker: "BCH", name: "Bitcoin Cash", kind: "c", price: 12931.94, change: -16.6, color: 0x8dc351),
        .init(gecko: "", ticker: "TSMx", name: "Taiwan Semiconductor", kind: "s", price: 29305.41, change: 1.50, color: 0x6cc4ff),
        .init(gecko: "", ticker: "MSTRx", name: "Strategy", kind: "s", price: 7529.97, change: 2.06, color: 0xff8a5c),
        .init(gecko: "", ticker: "MDTx", name: "Medtronic", kind: "s", price: 7777.80, change: -0.07, color: 0x4d8dff),
        .init(gecko: "", ticker: "SNDKx", name: "SanDisk", kind: "s", price: 8176.70, change: -3.06, color: 0x9fe0ff),
        .init(gecko: "", ticker: "BTGOx", name: "BitGo Holdings", kind: "s", price: 264.28, change: -2.17, color: 0x7aa7ff),
        .init(gecko: "", ticker: "BTBTx", name: "Bit Digital", kind: "s", price: 47.02, change: -5.09, color: 0xf7931a),
        .init(gecko: "", ticker: "SPYx", name: "SPDR S&P 500", kind: "f", price: 60579.26, change: -0.37, color: 0xff5c6c),
        .init(gecko: "", ticker: "QQQx", name: "Invesco QQQ", kind: "f", price: 54208.04, change: -0.50, color: 0x5aa0ff),
        .init(gecko: "", ticker: "VTIx", name: "Vanguard Total Stock", kind: "f", price: 29951.23, change: -0.62, color: 0xff7a7a),
        .init(gecko: "", ticker: "IWMx", name: "iShares Russell 2000", kind: "f", price: 22863.94, change: -0.33, color: 0x8fb4ff),
        .init(gecko: "", ticker: "SLVx", name: "Серебро", kind: "f", price: 3477.27, change: 0.35, color: 0xcfd8ff),
        .init(gecko: "", ticker: "PALLx", name: "Палладий", kind: "f", price: 1468.82, change: 0.54, color: 0x9fe0ff)
    ]
}

private struct Quote: Decodable {
    let id: String
    let current_price: Double?
    let price_change_percentage_24h: Double?
}

private func rub(_ value: Double) -> String {
    value.formatted(.currency(code: "RUB").precision(.fractionLength(value < 1 ? 4 : 2)).locale(Locale(identifier: "ru_RU")))
}

struct MarketView: View {
    @AppStorage("favorites") private var favorites = "BTC,ETH,SOL"
    @State private var assets = Asset.snapshot
    @State private var tab = "Все"
    @State private var query = ""
    @State private var live = false

    private let groups = [("c", "Крипто"), ("s", "Акции"), ("f", "Фонды")]
    private var favoriteSet: Set<String> { Set(favorites.split(separator: ",").map(String.init)) }

    private var visible: [Asset] {
        assets.filter { a in
            (tab == "Все" || (tab == "Избранное" ? favoriteSet.contains(a.ticker) : groups.contains { $0.0 == a.kind && $0.1 == tab })) &&
            (query.isEmpty || "\(a.ticker) \(a.name)".localizedCaseInsensitiveContains(query))
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Chips(items: ["Все", "Избранное", "Крипто", "Акции", "Фонды"], selection: $tab)
                    .listRowBackground(Color.clear)
                Text(live ? "Криптовалюта обновлена. Акции и фонды — снимок." : "Показан сохранённый снимок цен.")
                    .font(.footnote).foregroundStyle(.secondary)
                ForEach(groups, id: \.0) { group in
                    let list = visible.filter { $0.kind == group.0 }.sorted { rank($0) < rank($1) }
                    if !list.isEmpty {
                        Section(group.1) { ForEach(list) { row($0) } }
                    }
                }
                if visible.isEmpty {
                    Text(tab == "Избранное" && query.isEmpty ? "Нажмите на звезду у актива" : "Ничего не найдено")
                }
            }
            .bunnyList()
            .searchable(text: $query, prompt: "Найти актив")
            .navigationTitle("Рынок")
            .task { await load() }
            .refreshable { await load() }
        }
    }

    private func row(_ asset: Asset) -> some View {
        NavigationLink { AssetView(asset: asset) } label: {
            HStack(spacing: 12) {
                Text(String(asset.ticker.prefix(4)))
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: asset.color))
                    .frame(width: 40, height: 40)
                    .background(Color(hex: asset.color).opacity(0.3), in: Circle())
                VStack(alignment: .leading) {
                    Text(asset.name).lineLimit(1)
                    Text(asset.ticker + (yields[asset.ticker].map { " · \($0) годовых" } ?? "")).font(Theme.text(12)).foregroundStyle(Theme.muted)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text(rub(asset.price))
                    Text((asset.change >= 0 ? "▲ " : "▼ ") + String(format: "%.2f%%", abs(asset.change)))
                        .font(.caption).foregroundStyle(asset.change >= 0 ? .green : .red)
                }
                Button { toggle(asset.ticker) } label: {
                    Image(systemName: favoriteSet.contains(asset.ticker) ? "star.fill" : "star").foregroundStyle(.orange)
                }
                .buttonStyle(.borderless)
            }
        }
    }

    private var yields: [String: String] { ["ETH": "4,76%", "GRAM": "11,75%", "SOL": "4,71%", "TRX": "10,71%"] }

    private func rank(_ asset: Asset) -> Int {
        ["GRAM", "BTC", "XAUT", "ETH", "TRX", "SOL", "LIT", "ADI", "TAC"].firstIndex(of: asset.ticker)
            ?? 99 + (Asset.snapshot.firstIndex { $0.ticker == asset.ticker } ?? 0)
    }

    private func toggle(_ ticker: String) {
        var set = favoriteSet
        if set.remove(ticker) == nil { set.insert(ticker) }
        favorites = set.sorted().joined(separator: ",")
    }

    private func load() async {
        let ids = assets.map(\.gecko).filter { !$0.isEmpty }.joined(separator: ",")
        guard let url = URL(string: "https://api.coingecko.com/api/v3/coins/markets?vs_currency=rub&per_page=100&ids=" + ids),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let quotes = try? JSONDecoder().decode([Quote].self, from: data) else { live = false; return }
        for quote in quotes {
            guard let i = assets.firstIndex(where: { $0.gecko == quote.id }) else { continue }
            assets[i].price = quote.current_price ?? assets[i].price
            assets[i].change = quote.price_change_percentage_24h ?? assets[i].change
        }
        live = true
    }
}

struct AssetView: View {
    let asset: Asset
    @State private var days = 7
    @State private var prices: [Double] = []
    @State private var failed = false

    private struct History: Decodable { let prices: [[Double]] }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(rub(asset.price)).font(.largeTitle.bold())
            if asset.gecko.isEmpty {
                Text("График для этого актива недоступен")
            } else {
                Picker("Период", selection: $days) {
                    Text("День").tag(1)
                    Text("Неделя").tag(7)
                    Text("Месяц").tag(30)
                    Text("Год").tag(365)
                }
                .pickerStyle(.segmented)
                if !prices.isEmpty {
                    Chart(Array(prices.enumerated()), id: \.offset) { point in
                        LineMark(x: .value("Точка", point.offset), y: .value("Цена", point.element))
                    }
                    .chartYScale(domain: .automatic(includesZero: false))
                    .chartXAxis(.hidden)
                    .frame(height: 240)
                } else if failed {
                    Text("Не удалось загрузить график")
                } else {
                    ProgressView()
                }
            }
            Spacer()
        }
        .padding()
        .navigationTitle(asset.name)
        .task(id: days) {
            prices = []
            failed = false
            guard !asset.gecko.isEmpty,
                  let url = URL(string: "https://api.coingecko.com/api/v3/coins/\(asset.gecko)/market_chart?vs_currency=rub&days=\(days)") else { return }
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                prices = try JSONDecoder().decode(History.self, from: data).prices.compactMap(\.last)
                failed = prices.isEmpty
            } catch { failed = true }
        }
    }
}
