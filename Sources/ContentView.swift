// Bunny — SwiftUI, iOS 17+
import SwiftUI
import PhotosUI

// MARK: - Настройки и модели
enum Config {
    static let api = ""       // адрес вашего сервера (window.BUNNY_API). Пусто = демо-режим
    static let initData = ""  // авторизация для сервера (заголовок X-Init-Data)
}

struct AIModel: Identifiable {
    let name, about: String
    let tier: Int   // 0 — бесплатно, 1 — Pro, 2 — Pro Max
    var id: String { name }

    static let all: [AIModel] = [
        .init(name: "Bunny Fast", about: "Мгновенные ответы на каждый день", tier: 0),
        .init(name: "DeepSeek V4.1 Flash", about: "Быстрая и экономичная для повседневных задач", tier: 0),
        .init(name: "Qwen 3.7 Plus", about: "Код, переводы и тексты", tier: 0),
        .init(name: "Bunny Pro", about: "Самая умная модель Bunny для сложных задач", tier: 1),
        .init(name: "Claude Sonnet 5.5", about: "Баланс скорости и качества, сильна в коде", tier: 1),
        .init(name: "GPT-5.6 Sol", about: "Рассуждения, код и агентные задачи", tier: 1),
        .init(name: "DeepSeek V4 Pro", about: "Глубокий анализ и сложный код", tier: 1),
        .init(name: "Claude Opus 5.5", about: "Многошаговые задачи и большие проекты", tier: 2),
        .init(name: "GPT-6 Astra", about: "Самая мощная модель OpenAI", tier: 2),
        .init(name: "Claude Fable 5.2", about: "Максимум возможностей · отдельный дневной лимит", tier: 2)
    ]
}

struct Message: Identifiable {
    let id = UUID()
    let isUser: Bool
    var text: String
}

// MARK: - Чат
@MainActor
final class ChatStore: ObservableObject {
    @Published var messages: [Message] = []
    @Published var busy = false
    private var task: Task<Void, Never>?

    func stop() { task?.cancel() }

    private struct Saved: Decodable { let r: String; let t: String? }

    func loadHistory() async {
        guard !Config.api.isEmpty, !busy, let url = URL(string: Config.api + "/api/history") else { return }
        var req = URLRequest(url: url)
        req.setValue(Config.initData, forHTTPHeaderField: "X-Init-Data")
        guard let (data, _) = try? await URLSession.shared.data(for: req),
              let items = try? JSONDecoder().decode([Saved].self, from: data),
              !items.isEmpty, !busy else { return }
        messages = items.map { Message(isUser: $0.r == "u", text: $0.t ?? "") }
    }

    func send(_ text: String, image: Data? = nil) {
        messages.append(Message(isUser: true, text: image == nil ? text : "📷 " + text))
        messages.append(Message(isUser: false, text: ""))
        let i = messages.count - 1
        busy = true
        task = Task {
            defer { busy = false }
            do {
                guard !Config.api.isEmpty, let url = URL(string: Config.api + "/api/chat") else {
                    try await Task.sleep(for: .seconds(1))
                    messages[i].text = "Привет! 👋 Это демо-ответ: сервер пока не подключён."
                    return
                }
                var req = URLRequest(url: url)
                req.httpMethod = "POST"
                req.setValue("application/json", forHTTPHeaderField: "Content-Type")
                req.setValue(Config.initData, forHTTPHeaderField: "X-Init-Data")
                req.httpBody = try JSONSerialization.data(withJSONObject: ["text": text, "media": image.map { [["kind": "image", "data": $0.base64EncodedString()]] } ?? []])
                let (bytes, response) = try await URLSession.shared.bytes(for: req)
                let code = (response as? HTTPURLResponse)?.statusCode ?? 0
                guard code == 200 else {
                    messages[i].text = code == 402 ? "Недостаточно токенов 🐰" : "Ошибка сервера (\(code))"
                    return
                }
                var data = Data()
                for try await byte in bytes {
                    data.append(byte)
                    // обновляем текст, только когда символ UTF-8 пришёл целиком
                    if let s = String(data: data, encoding: .utf8) { messages[i].text = s }
                }
            } catch {
                if messages[i].text.isEmpty {
                    messages[i].text = Task.isCancelled ? "Остановлено" : "Не удалось получить ответ"
                }
            }
        }
    }
}

// MARK: - Корневой экран
// Стандартный TabView на iOS 26 сам получает системную панель Liquid Glass.
struct ContentView: View {
    @StateObject private var chat = ChatStore()

    var body: some View {
        TabView {
            HomeView().tabItem { Label("Главная", systemImage: "house.fill") }
            MarketView().tabItem { Label("Рынок", systemImage: "chart.line.uptrend.xyaxis") }
            GenerateView().tabItem { Label("Генерация", systemImage: "sparkles") }
            ProfileView().tabItem { Label("Профиль", systemImage: "person.fill") }
        }
        .environmentObject(chat)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Liquid Glass с запасным вариантом
extension View {
    @ViewBuilder
    func liquidGlass(cornerRadius: CGFloat, tint: Color? = nil) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.tint(tint), in: .rect(cornerRadius: cornerRadius))
        } else {
            self.background(tint ?? .clear, in: RoundedRectangle(cornerRadius: cornerRadius))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius))
        }
    }
}

struct HomeView: View {
    @AppStorage("model") private var model = "Bunny Fast"
    @AppStorage("name") private var name = ""

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: .now)
        let part = h < 5 ? "Доброй ночи" : h < 12 ? "Доброе утро" : h < 18 ? "Добрый день" : "Добрый вечер"
        return "\(part), \(name.isEmpty ? "друг" : name)!"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Spacer()
                BunnyMascot()
                Text("BUNNY").font(.headline).tracking(8).foregroundStyle(.cyan)
                Text(greeting).font(.title2.bold()).multilineTextAlignment(.center)
                Spacer()
                NavigationLink { ChatView() } label: {
                    Label("Открыть чат", systemImage: "bubble.left.fill")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .liquidGlass(cornerRadius: 26, tint: .blue.opacity(0.6))
                }
                .buttonStyle(.plain)
                NavigationLink("Модель: \(model)") { ModelsView() }
                NavigationLink("Все скиллы") { SkillsView() }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(LinearGradient(colors: [Color(red: 0.04, green: 0.16, blue: 0.47), .black],
                                       startPoint: .top, endPoint: .bottom))
        }
    }
}

struct ChatView: View {
    @EnvironmentObject private var chat: ChatStore
    @State private var input = ""
    @State private var picked: PhotosPickerItem?
    @State private var photo: Data?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(chat.messages) { m in
                    Text(m.text.isEmpty ? "Думаю…" : m.text)
                        .padding(12)
                        .background(m.isUser ? Color.blue : Color.gray.opacity(0.25),
                                    in: RoundedRectangle(cornerRadius: 18))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: m.isUser ? .trailing : .leading)
                }
            }
            .padding()
        }
        .defaultScrollAnchor(.bottom)
        .safeAreaInset(edge: .bottom) {
            HStack {
                PhotosPicker(selection: $picked, matching: .images) {
                    Image(systemName: photo == nil ? "paperclip" : "photo.fill")
                        .frame(width: 44, height: 44)
                        .liquidGlass(cornerRadius: 22)
                }
                TextField("Сообщение", text: $input, axis: .vertical)
                    .lineLimit(1...5)
                    .padding(12)
                    .liquidGlass(cornerRadius: 22)
                Button {
                    if chat.busy { chat.stop(); return }
                    let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !text.isEmpty || photo != nil else { return }
                    input = ""
                    chat.send(text, image: photo)
                    photo = nil
                    picked = nil
                } label: {
                    Image(systemName: chat.busy ? "stop.fill" : "arrow.up")
                        .font(.headline)
                        .frame(width: 44, height: 44)
                        .liquidGlass(cornerRadius: 22, tint: .blue.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
            .padding()
        }
        .navigationTitle("Чат")
        .task { await chat.loadHistory() }
        .onChange(of: picked) {
            Task {
                guard let data = try? await picked?.loadTransferable(type: Data.self),
                      let image = UIImage(data: data) else { return }
                let k = min(1, 1280 / max(image.size.width, image.size.height))
                let size = CGSize(width: image.size.width * k, height: image.size.height * k)
                let format = UIGraphicsImageRendererFormat()
                format.scale = 1
                photo = UIGraphicsImageRenderer(size: size, format: format)
                    .jpegData(withCompressionQuality: 0.85) { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
            }
        }
    }
}

struct ModelsView: View {
    @AppStorage("model") private var model = "Bunny Fast"
    var body: some View {
        List(AIModel.all) { m in
            Button { model = m.name } label: {
                HStack {
                    VStack(alignment: .leading) {
                        Text(m.name).foregroundStyle(.primary)
                        Text(m.about).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if m.tier > 0 { Image(systemName: "lock.fill") }
                    else if model == m.name { Image(systemName: "checkmark") }
                }
            }
            .disabled(m.tier > 0)
        }
        .navigationTitle("LLM-модель")
    }
}

// MARK: - Рынок
struct Coin: Decodable, Identifiable {
    let id, name: String
    let current_price: Double?
    let price_change_percentage_24h: Double?
}

struct MarketView: View {
    @State private var coins: [Coin] = []
    @State private var query = ""
    @State private var failed = false

    var body: some View {
        NavigationStack {
            List(coins.filter { query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) }) { c in
                NavigationLink { CoinView(coin: c) } label: { HStack {
                    Text(c.name)
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text(c.current_price ?? 0, format: .currency(code: "USD"))
                        let change = c.price_change_percentage_24h ?? 0
                        Text(String(format: "%+.2f%%", change))
                            .font(.caption).foregroundStyle(change >= 0 ? .green : .red)
                    }
                } }
            }
            .overlay { if failed && coins.isEmpty { Text("Нет данных. Потяните, чтобы обновить.") } }
            .searchable(text: $query, prompt: "Найти актив")
            .navigationTitle("Рынок")
            .task { await load() }
            .refreshable { await load() }
        }
    }

    private func load() async {
        let url = URL(string: "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&per_page=50")!
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            coins = try JSONDecoder().decode([Coin].self, from: data)
            failed = false
        } catch { failed = true }
    }
}

// MARK: - Генерация и профиль
struct GenerateView: View {
    var body: some View {
        NavigationStack {
            List {
                Label("Создать фото — временно недоступно", systemImage: "photo")
                Label("Создать видео — временно недоступно", systemImage: "film")
                NavigationLink("Шаблоны") { TemplatesView() }
            }
            .foregroundStyle(.secondary)
            .navigationTitle("Генерация")
        }
    }
}

struct ProfileView: View {
    @AppStorage("name") private var name = ""
    @AppStorage("model") private var model = "Bunny Fast"
    @AppStorage("daily") private var daily = false
    @AppStorage("gender") private var gender = ""
    @AppStorage("age") private var age = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Обо мне") {
                    TextField("Имя", text: $name)
                    Picker("Пол", selection: $gender) {
                        Text("Не указан").tag("")
                        Text("Мужской").tag("m")
                        Text("Женский").tag("f")
                    }
                    TextField("Возраст", text: $age).keyboardType(.numberPad)
                }
                Section("Приложение") {
                    NavigationLink("LLM-модель: \(model)") { ModelsView() }
                    Toggle("Bunny Daily", isOn: $daily)
                }
                Section("Подписка") { Text("Бесплатный тариф") }
            }
            .navigationTitle("Профиль")
        }
    }
}
