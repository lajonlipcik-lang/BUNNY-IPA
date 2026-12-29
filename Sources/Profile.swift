import SwiftUI

struct ProfileView: View {
    @AppStorage("model") private var model = "Bunny Fast"
    @AppStorage("lang") private var language = "Русский"
    @AppStorage("daily") private var daily = false
    @AppStorage("tokens") private var tokens = 120
    @AppStorage("pro") private var proLevel = 0
    @AppStorage("planUntil") private var planUntil = 0.0

    private var proActive: Bool {
        proLevel > 0 && planUntil > Date().timeIntervalSince1970 * 1000
    }
    private var proTitle: String {
        proLevel == 2 ? "Bunny Pro Max" : "Bunny Pro"
    }
    private var proSub: String {
        if proActive {
            let d = Date(timeIntervalSince1970: planUntil / 1000)
            return "Активна до \(d.formatted(date: .numeric, time: .omitted))"
        }
        return "Бесплатный тариф"
    }
    private var tokenLabel: String {
        proActive ? "∞" : tokens.formatted()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    section("Подписка") {
                        NavigationLink { ProView() } label: {
                            IconRow(
                                icon: "bolt.fill",
                                title: proTitle,
                                subtitle: proSub,
                                accent: Theme.accent
                            )
                        }
                    }
                    section("Мой Bunny") {
                        NavigationLink { PersonaView() } label: {
                            IconRow(icon: "theatermasks", title: "Личность Bunny", subtitle: "")
                        }
                        Divider().overlay(Theme.sep).padding(.leading, 60)
                        NavigationLink { DailyView() } label: {
                            IconRow(icon: "bell", title: "Bunny Daily", subtitle: "", trailing: "chevron.right")
                                .overlay(alignment: .trailing) {
                                    Text(daily ? "Включено" : "Выключено")
                                        .font(Theme.text(16))
                                        .foregroundStyle(Theme.muted)
                                        .padding(.trailing, 28)
                                }
                        }
                        Divider().overlay(Theme.sep).padding(.leading, 60)
                        NavigationLink { SecretaryView() } label: {
                            IconRow(icon: "bubble.left", title: "Режим секретаря", subtitle: "")
                        }
                    }
                    section("Профиль") {
                        NavigationLink { AboutView() } label: {
                            IconRow(icon: "person", title: "Обо мне", subtitle: "")
                        }
                        Divider().overlay(Theme.sep).padding(.leading, 60)
                        NavigationLink { TopupView() } label: {
                            IconRow(icon: "circle.hexagongrid.fill", title: "Мои токены", subtitle: "")
                                .overlay(alignment: .trailing) {
                                    Text(tokenLabel)
                                        .font(Theme.text(16))
                                        .foregroundStyle(Theme.muted)
                                        .padding(.trailing, 28)
                                }
                        }
                    }
                    section("Приложение") {
                        NavigationLink { ModelsView() } label: {
                            IconRow(icon: "slider.horizontal.3", title: "LLM-модель", subtitle: "")
                                .overlay(alignment: .trailing) {
                                    Text(model)
                                        .font(Theme.text(16))
                                        .foregroundStyle(Theme.muted)
                                        .lineLimit(1)
                                        .padding(.trailing, 28)
                                }
                        }
                        Divider().overlay(Theme.sep).padding(.leading, 60)
                        NavigationLink { LanguageView() } label: {
                            IconRow(icon: "globe", title: "Язык", subtitle: "")
                                .overlay(alignment: .trailing) {
                                    Text(language)
                                        .font(Theme.text(16))
                                        .foregroundStyle(Theme.muted)
                                        .padding(.trailing, 28)
                                }
                        }
                    }
                    section("Документы") {
                        ForEach(Array(LegalDoc.all.enumerated()), id: \.element.id) { i, doc in
                            if i > 0 { Divider().overlay(Theme.sep).padding(.leading, 60) }
                            NavigationLink { LegalView(doc: doc) } label: {
                                IconRow(icon: doc.icon, title: doc.title, subtitle: doc.subtitle)
                            }
                        }
                    }
                    NavigationLink { PartnerView() } label: {
                        IconRow(icon: "person.2", title: "Партнёрская программа", subtitle: "Приглашайте друзей")
                    }
                    .buttonStyle(.plain)
                    .bunnyCard()
                }
                .padding(12)
                .buttonStyle(.plain)
            }
            .background(BunnyBackground())
            .navigationTitle("Профиль")
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(Theme.text(13, .semibold))
                .foregroundStyle(Theme.muted)
                .padding(.horizontal, 6)
            VStack(spacing: 0, content: content)
                .bunnyCard()
        }
    }
}

struct LanguageView: View {
    @AppStorage("lang") private var language = "Русский"
    private let languages = ["Русский", "English", "Українська", "Қазақша"]

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(languages, id: \.self) { lang in
                    Button { language = lang } label: {
                        HStack {
                            Text(lang).font(Theme.text(16, .medium)).foregroundStyle(Theme.text)
                            Spacer()
                            if language == lang {
                                Image(systemName: "checkmark").foregroundStyle(Theme.accent)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 14)
                    }
                    .buttonStyle(.plain)
                    if lang != languages.last {
                        Divider().overlay(Theme.sep).padding(.leading, 14)
                    }
                }
            }
            .bunnyCard()
            .padding(12)
        }
        .background(BunnyBackground())
        .navigationTitle("Язык")
    }
}

// MARK: - Личность Bunny
struct PersonaView: View {
    @AppStorage("pv.style") private var style = ""
    @AppStorage("pv.lang") private var lang = ""
    @AppStorage("pv.emoji") private var emoji = ""
    @AppStorage("pv.trait") private var trait = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                row(style, "Указать стиль общения", "Стиль общения")
                Divider().overlay(Theme.sep).padding(.leading, 14)
                row(lang, "Указать язык Bunny", "Язык Bunny")
                Divider().overlay(Theme.sep).padding(.leading, 14)
                row(emoji, "Указать любимый эмодзи", "Любимый эмодзи")
                Divider().overlay(Theme.sep).padding(.leading, 14)
                row(trait, "Указать черты характера", "Черты характера")
            }
            .bunnyCard()
            .padding(12)
        }
        .background(BunnyBackground())
        .navigationTitle("Личность Bunny")
        .toolbar {
            NavigationLink("Изменить") { PersonaEditView() }
        }
    }

    private func row(_ value: String, _ prompt: String, _ caption: String) -> some View {
        NavigationLink { PersonaEditView() } label: {
            Group {
                if value.isEmpty {
                    Text(prompt).foregroundStyle(Theme.accent).font(Theme.text(16))
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(value).font(Theme.text(16, .medium)).foregroundStyle(Theme.text)
                        Text(caption).font(Theme.text(13)).foregroundStyle(Theme.muted)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
        }
    }
}

struct PersonaEditView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("pv.style") private var savedStyle = ""
    @AppStorage("pv.lang") private var savedLang = ""
    @AppStorage("pv.emoji") private var savedEmoji = ""
    @AppStorage("pv.trait") private var savedTrait = ""
    @State private var style = ""
    @State private var lang = ""
    @State private var emoji = ""
    @State private var trait = ""
    @State private var loaded = false

    private let styles = [
        ("Дружелюбный", "Жизнерадостный и адаптивный"),
        ("Слушатель", "Внимательный и поддерживающий"),
        ("Робот", "Эффективный и прямолинейный"),
        ("Ботан", "Исследовательский и увлечённый"),
        ("Циник", "Критичный и саркастичный")
    ]

    private var changed: Bool {
        [style, lang, emoji, trait].map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            != [savedStyle, savedLang, savedEmoji, savedTrait]
    }

    var body: some View {
        Form {
            Section("Стиль общения Bunny") {
                ForEach(styles, id: \.0) { item in
                    Button { style = item.0 } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(item.0)
                                Text(item.1).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if style == item.0 { Image(systemName: "checkmark").foregroundStyle(Theme.accent) }
                        }
                    }
                    .foregroundStyle(.primary)
                }
            }
            Section("Язык Bunny") {
                TextField("Укажите язык Bunny", text: $lang, axis: .vertical)
            }
            Section("Любимый эмодзи") {
                TextField("Укажите свой любимый эмодзи", text: $emoji)
            }
            Section("Черты характера") {
                TextField("Любопытная, умная, красивая...", text: $trait, axis: .vertical)
            }
        }
        .bunnyList()
        .navigationTitle("Изменить")
        .toolbar {
            Button("Обновить") {
                savedStyle = style
                savedLang = lang.trimmingCharacters(in: .whitespacesAndNewlines)
                savedEmoji = emoji.trimmingCharacters(in: .whitespacesAndNewlines)
                savedTrait = trait.trimmingCharacters(in: .whitespacesAndNewlines)
                dismiss()
            }
            .disabled(!changed)
        }
        .onAppear {
            guard !loaded else { return }
            (style, lang, emoji, trait, loaded) = (savedStyle, savedLang, savedEmoji, savedTrait, true)
        }
    }
}

// MARK: - Daily и секретарь
struct DailyView: View {
    @AppStorage("daily") private var daily = false
    @AppStorage("daily.time") private var minutes = 480

    private var time: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
        } set: { date in
            let c = Calendar.current.dateComponents([.hour, .minute], from: date)
            minutes = (c.hour ?? 8) * 60 + (c.minute ?? 0)
        }
    }

    var body: some View {
        Form {
            Section("Утро с Bunny") {
                Text("Каждое утро Bunny пришлёт в чат погоду, планы на день и короткую мотивацию.")
            }
            Toggle("Присылать каждое утро", isOn: $daily.animation())
            if daily {
                DatePicker("Время", selection: time, displayedComponents: .hourAndMinute)
            }
        }
        .bunnyList()
        .navigationTitle("Bunny Daily")
    }
}

struct SecretaryView: View {
    @AppStorage("tg.mail") private var mail = false
    @AppStorage("tg.cal") private var calendar = false
    @AppStorage("tg.rem") private var reminders = true

    var body: some View {
        Form {
            Section("Bunny разбирает дела за вас") {
                Text("Подключите почту и календарь: Bunny выделит важное, напомнит о встречах и подготовит ответы.")
            }
            Toggle(isOn: $mail) { label("Почта", "Разбор писем и черновики ответов") }
            Toggle(isOn: $calendar) { label("Календарь", "Напоминания о встречах") }
            Toggle(isOn: $reminders) { label("Напоминания", "Задачи и дедлайны") }
        }
        .bunnyList()
        .navigationTitle("Режим секретаря")
    }

    private func label(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading) {
            Text(title)
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
    }
}

// MARK: - Обо мне
struct AboutView: View {
    @AppStorage("name") private var name = ""
    @AppStorage("gender") private var gender = ""
    @AppStorage("age") private var age = ""

    private var filled: Double {
        Double([name, gender, age].filter { !$0.isEmpty }.count) / 3
    }

    var body: some View {
        Form {
            Section {
                LabeledContent("Заполненность профиля", value: "\(Int((filled * 100).rounded()))%")
                ProgressView(value: filled)
            } footer: {
                Text("Чем больше Bunny знает о вас, тем точнее советы")
            }
            Section("Имя") { TextField("Необязательно", text: $name) }
            Section("Пол") {
                Picker("Пол", selection: $gender) {
                    ForEach(["Мужской", "Женский", "Не указан"], id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.segmented)
            }
            Section("Возраст") {
                TextField("Например, 25", text: $age).keyboardType(.numberPad)
            }
        }
        .bunnyList()
        .navigationTitle("Обо мне")
        .onChange(of: name) {
            if name.count > 24 { name = String(name.prefix(24)) }
        }
        .onChange(of: age) {
            let digits = String(age.filter(\.isNumber).prefix(3))
            let fixed = (Int(digits) ?? 0) > 120 ? "120" : digits
            if fixed != age { age = fixed }
        }
    }
}
