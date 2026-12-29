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

// MARK: - Корневой экран
// Стандартный TabView на iOS 26 сам получает системную панель Liquid Glass.
struct ContentView: View {
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            HomeView(tab: $tab).tag(0).tabItem { Label("Главная", systemImage: "house.fill") }
            MarketView().tag(1).tabItem { Label("Рынок", systemImage: "chart.line.uptrend.xyaxis") }
            GenerateView().tag(2).tabItem { Label("Студия", systemImage: "wand.and.stars") }
            ProfileView().tag(3).tabItem { Label("Профиль", systemImage: "person.fill") }
        }
        .environment(\.font, Theme.text(16))
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Liquid Glass (системный iOS 26+) с fallback
extension View {
    @ViewBuilder
    func liquidGlass(cornerRadius: CGFloat, tint: Color? = nil) -> some View {
        if #available(iOS 26.0, *) {
            if let tint {
                self.glassEffect(.regular.tint(tint), in: .rect(cornerRadius: cornerRadius))
            } else {
                self.glassEffect(.regular, in: .rect(cornerRadius: cornerRadius))
            }
        } else {
            self
                .background(tint ?? Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
    }
}

struct ModelsView: View {
    @AppStorage("model") private var model = "Bunny Fast"
    @AppStorage("pro") private var proLevel = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(Array(AIModel.all.enumerated()), id: \.element.id) { i, m in
                    Button {
                        if m.tier <= proLevel { model = m.name }
                    } label: {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(m.name).font(Theme.text(16, .medium)).foregroundStyle(Theme.text)
                                    if m.tier == 1 {
                                        Text("PRO")
                                            .font(Theme.text(10, .bold))
                                            .foregroundStyle(.white)
                                            .padding(.horizontal, 5)
                                            .padding(.vertical, 2)
                                            .background(
                                                LinearGradient(colors: [Color(hex: 0x2F7BFF), Color(hex: 0x58B8FF)], startPoint: .leading, endPoint: .trailing),
                                                in: RoundedRectangle(cornerRadius: 6)
                                            )
                                    } else if m.tier == 2 {
                                        Text("MAX")
                                            .font(Theme.text(10, .bold))
                                            .foregroundStyle(Color(hex: 0x2A1A00))
                                            .padding(.horizontal, 5)
                                            .padding(.vertical, 2)
                                            .background(
                                                LinearGradient(colors: [Color(hex: 0xFF9F1A), Color(hex: 0xFFD36B)], startPoint: .leading, endPoint: .trailing),
                                                in: RoundedRectangle(cornerRadius: 6)
                                            )
                                    }
                                }
                                Text(m.about).font(Theme.text(13)).foregroundStyle(Theme.muted)
                            }
                            Spacer()
                            if m.tier > proLevel {
                                Image(systemName: "lock.fill").foregroundStyle(Theme.muted)
                            } else if model == m.name {
                                Image(systemName: "checkmark").foregroundStyle(Theme.accent)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                    if i < AIModel.all.count - 1 {
                        Divider().overlay(Theme.sep).padding(.leading, 14)
                    }
                }
            }
            .bunnyCard()
            .padding(12)
        }
        .background(BunnyBackground())
        .navigationTitle("LLM-модель")
    }
}
