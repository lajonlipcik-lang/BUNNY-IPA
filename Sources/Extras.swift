import SwiftUI
import Charts

// MARK: - Скиллы
struct Skill: Identifiable {
    let id, icon, title, about, category: String
    static let all: [Skill] = [
        .init(id: "digest", icon: "envelope", title: "Утренний дайджест", about: "Новости, погода и планы к 8:00", category: "Продуктивность"),
        .init(id: "motiv", icon: "lightbulb", title: "Ежедневная мотивация", about: "Короткий заряд на день", category: "Продуктивность"),
        .init(id: "week", icon: "calendar", title: "Планировщик недели", about: "Расставит дела по дням", category: "Продуктивность"),
        .init(id: "mail", icon: "envelope.open", title: "Разбор почты", about: "Выделит важное и набросает ответы", category: "Работа"),
        .init(id: "meet", icon: "bell", title: "Напоминания о встречах", about: "Подтянет события из календаря", category: "Работа"),
        .init(id: "sum", icon: "bubble.left", title: "Саммари чата", about: "Итоги обсуждений за день", category: "Работа"),
        .init(id: "post", icon: "pencil", title: "Пост для канала", about: "Черновик в вашем стиле", category: "Контент"),
        .init(id: "plan", icon: "list.bullet", title: "Контент-план", about: "Идеи и график публикаций", category: "Контент")
    ]
}

struct SkillsView: View {
    @AppStorage("skills") private var saved = "digest,motiv"
    @State private var query = ""
    @State private var category = "Все"

    private var list: [Skill] {
        Skill.all.filter {
            (category == "Все" || $0.category == category) &&
            (query.isEmpty || "\($0.title) \($0.about)".localizedCaseInsensitiveContains(query))
        }
    }

    var body: some View {
        List {
            Picker("Категория", selection: $category) {
                ForEach(["Все", "Продуктивность", "Работа", "Контент"], id: \.self) { Text($0) }
            }
            ForEach(list) { skill in
                Button { toggle(skill.id) } label: {
                    HStack {
                        Label {
                            VStack(alignment: .leading) {
                                Text(skill.title)
                                Text(skill.about).font(.caption).foregroundStyle(.secondary)
                            }
                        } icon: { Image(systemName: skill.icon) }
                        Spacer()
                        Image(systemName: isOn(skill.id) ? "checkmark" : "plus")
                    }
                }
                .foregroundStyle(.primary)
            }
        }
        .searchable(text: $query, prompt: "Найти скилл")
        .navigationTitle("Скиллы")
    }

    private func isOn(_ id: String) -> Bool { saved.split(separator: ",").contains(Substring(id)) }

    private func toggle(_ id: String) {
        var set = Set(saved.split(separator: ",").map(String.init))
        if set.remove(id) == nil { set.insert(id) }
        saved = set.sorted().joined(separator: ",")
    }
}

// MARK: - Шаблоны
struct TemplatesView: View {
    private let items = ["Аватар Bunny", "Постер", "Стикеры", "Открытка", "Обои", "Логотип",
                         "Портрет", "Сцена", "Стилизация", "Обложка", "Мем", "Иконка"]
    var body: some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                ForEach(items, id: \.self) { name in
                    Text(name)
                        .font(.footnote.bold())
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .frame(height: 130, alignment: .bottom)
                        .padding(.bottom, 8)
                        .background(LinearGradient(colors: [.blue, .indigo.opacity(0.4)],
                                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                                    in: RoundedRectangle(cornerRadius: 18))
                }
            }
            .padding()
        }
        .navigationTitle("Шаблоны")
    }
}

// MARK: - Анимированный заяц
struct BunnyMascot: View {
    @State private var float = false
    @State private var hop = false

    var body: some View {
        ZStack {
            Capsule().frame(width: 28, height: 80).rotationEffect(.degrees(-14)).offset(x: -26, y: -46)
            Capsule().frame(width: 28, height: 80).rotationEffect(.degrees(14)).offset(x: 26, y: -46)
            Ellipse().frame(width: 120, height: 96).offset(y: 20)
            HStack(spacing: 34) {
                Circle().frame(width: 12, height: 12)
                Circle().frame(width: 12, height: 12)
            }
            .foregroundStyle(.blue)
            .offset(y: 14)
            Capsule().fill(.pink).frame(width: 14, height: 9).offset(y: 34)
        }
        .foregroundStyle(.white)
        .frame(width: 150, height: 170)
        .offset(y: hop ? -30 : (float ? -7 : 0))
        .onAppear {
            withAnimation(.easeInOut(duration: 1.7).repeatForever(autoreverses: true)) { float = true }
        }
        .onTapGesture {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) { hop = true }
            withAnimation(.spring(response: 0.35, dampingFraction: 0.45).delay(0.25)) { hop = false }
        }
    }
}

// MARK: - График актива за 7 дней
struct CoinView: View {
    let coin: Coin
    @State private var prices: [Double] = []
    @State private var failed = false

    private struct History: Decodable { let prices: [[Double]] }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(coin.current_price ?? 0, format: .currency(code: "USD")).font(.largeTitle.bold())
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
            Spacer()
        }
        .padding()
        .navigationTitle(coin.name)
        .task {
            guard let url = URL(string: "https://api.coingecko.com/api/v3/coins/\(coin.id)/market_chart?vs_currency=usd&days=7") else { return }
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                prices = try JSONDecoder().decode(History.self, from: data).prices.compactMap(\.last)
            } catch { failed = true }
        }
    }
}
