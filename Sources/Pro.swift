import SwiftUI
import UIKit

// MARK: - Тарифы как PLN / PLX из HTML
struct PlanOption: Identifiable {
    let id: Int
    let label: String
    let perDay: Int
    let price: Int
    let discount: String
}

enum ProCatalog {
    static let pro: [PlanOption] = [
        .init(id: 0, label: "1 месяц", perDay: 33, price: 990, discount: ""),
        .init(id: 1, label: "3 месяца", perDay: 28, price: 2490, discount: "-16%"),
        .init(id: 2, label: "1 год", perDay: 21, price: 7490, discount: "-37%")
    ]
    static let max: [PlanOption] = [
        .init(id: 0, label: "1 месяц", perDay: 83, price: 2490, discount: ""),
        .init(id: 1, label: "3 месяца", perDay: 72, price: 6490, discount: "-13%"),
        .init(id: 2, label: "1 год", perDay: 55, price: 19900, discount: "-33%")
    ]
    static let featuresPro: [(String, String)] = [
        ("bolt.fill", "Лимиты в 20 раз выше, чем в бесплатной версии"),
        ("diamond.fill", "Bunny Pro, Claude Sonnet 5.5, GPT-5.6 Sol и DeepSeek V4 Pro"),
        ("circle.hexagongrid.fill", "300 токенов каждый месяц на фото и видео"),
        ("wand.and.stars", "Картинки и видео без водяных знаков"),
        ("link", "Подключай календарь, почту и 1000+ других приложений"),
        ("person.crop.circle", "Персональный аватар для Bunny")
    ]
    static let featuresMax: [(String, String)] = [
        ("bolt.fill", "Лимиты в 100 раз выше, чем в бесплатной версии"),
        ("diamond.fill", "Claude Opus 5.5, GPT-6 Astra и Claude Fable 5.2 — без очереди"),
        ("circle.hexagongrid.fill", "1 500 токенов каждый месяц на фото и видео"),
        ("film", "Видео в 4K: Bunny Film 4K и Bunny Cinema"),
        ("person.crop.circle", "Расширенная кастомизация Bunny: аватар, наряды, аксессуары"),
        ("star.fill", "Ранний доступ к новым функциям и приоритетная поддержка")
    ]
}

struct ProView: View {
    var gift = false
    @AppStorage("pro") private var proLevel = 0
    @AppStorage("planUntil") private var planUntil = 0.0
    @State private var tier = 0 // 0 Pro, 1 Max
    @State private var plan = 1
    @Environment(\.dismiss) private var dismiss

    private var plans: [PlanOption] { tier == 0 ? ProCatalog.pro : ProCatalog.max }
    private var features: [(String, String)] { tier == 0 ? ProCatalog.featuresPro : ProCatalog.featuresMax }
    private var selected: PlanOption { plans[min(plan, plans.count - 1)] }

    private var active: Bool {
        proLevel > 0 && planUntil > Date().timeIntervalSince1970 * 1000
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                VStack(alignment: .leading, spacing: 14) {
                    if active {
                        activeCard
                    }
                    Text(tier == 0
                         ? "Для ежедневных задач и быстрых ответов"
                         : "Максимум мощности: все модели и приоритет")
                        .font(Theme.text(14))
                        .foregroundStyle(.white.opacity(0.78))
                        .padding(.horizontal, 10)

                    HStack(spacing: 8) {
                        ForEach(plans) { p in
                            planCard(p)
                        }
                    }

                    Text(tier == 0 ? "Для задач на каждый день:" : "Всё из Pro и ещё:")
                        .font(Theme.text(15, .semibold))
                        .foregroundStyle(Theme.accent)
                        .padding(.top, 8)

                    VStack(spacing: 0) {
                        ForEach(features, id: \.1) { icon, text in
                            HStack(spacing: 12) {
                                Image(systemName: icon)
                                    .foregroundStyle(Theme.accent)
                                    .frame(width: 26, height: 26)
                                Text(text).font(Theme.text(15)).foregroundStyle(Theme.text)
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 12)
                            if text != features.last?.1 {
                                Divider().overlay(Theme.sep)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .bunnyCard()

                    Color.clear.frame(height: 100)
                }
                .padding(.horizontal, 12)
            }
        }
        .background {
            LinearGradient(stops: [
                .init(color: Color(hex: 0x2F7BFF), location: 0),
                .init(color: Color(hex: 0x1537B8), location: 0.55),
                .init(color: Color(hex: 0x08123A), location: 1)
            ], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
        }
        .safeAreaInset(edge: .bottom) { cta }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                }
                .foregroundStyle(.white)
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    private var header: some View {
        VStack(spacing: 10) {
            BunnyMascot(size: 110)
            Text(gift ? "Подарить Pro" : "Bunny Pro")
                .font(Theme.title(22))
                .foregroundStyle(.white)
            // seg Pro / Pro Max
            if !gift {
                HStack(spacing: 0) {
                    segBtn("Pro", 0)
                    segBtn("Pro Max", 1)
                }
                .padding(3)
                .background(.black.opacity(0.3), in: Capsule())
                .padding(.bottom, 6)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity)
    }

    private func segBtn(_ title: String, _ value: Int) -> some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                tier = value
                plan = min(plan, plans.count - 1)
            }
        } label: {
            Text(title)
                .font(Theme.text(15, .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 26)
                .padding(.vertical, 9)
                .background {
                    if tier == value {
                        Capsule().fill(.white.opacity(0.22))
                    }
                }
        }
        .buttonStyle(.plain)
    }

    private var activeCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Подписка активна: \(proLevel == 2 ? "Bunny Pro Max" : "Bunny Pro")")
                .font(Theme.text(16, .bold))
            Text("До \(Date(timeIntervalSince1970: planUntil / 1000).formatted(date: .numeric, time: .omitted))")
                .font(Theme.text(13))
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func planCard(_ p: PlanOption) -> some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { plan = p.id }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(p.label).font(Theme.text(13)).opacity(0.9)
                HStack(spacing: 4) {
                    Text("\(p.perDay)")
                        .font(Theme.title(26))
                    Image(systemName: "star.fill").font(.system(size: 13)).opacity(0.85)
                }
                .padding(.top, 12)
                Text("в день").font(Theme.text(12)).opacity(0.65)
                Spacer(minLength: 12)
                HStack(spacing: 3) {
                    Text(p.price.formatted())
                    Image(systemName: "star.fill").font(.system(size: 11))
                }
                .font(Theme.text(13))
                .opacity(0.9)
                .padding(.top, 12)
                Group {
                    if p.discount.isEmpty {
                        Color.clear.frame(height: 22)
                    } else {
                        Text(p.discount)
                            .font(Theme.text(11, .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1)
                            .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 6))
                    }
                }
                .padding(.top, 6)
            }
            .foregroundStyle(.white)
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 140, alignment: .topLeading)
            .background(.white.opacity(plan == p.id ? 0.2 : 0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(plan == p.id ? Color(hex: 0x9FD2FF) : .clear, lineWidth: 1.5)
            )
            .offset(y: plan == p.id ? -2 : 0)
        }
        .buttonStyle(.plain)
    }

    private var cta: some View {
        Button {
            // демо: активируем локально
            proLevel = gift ? 1 : (tier + 1)
            planUntil = (Date().timeIntervalSince1970 + Double([30, 90, 365][plan]) * 86400) * 1000
            dismiss()
        } label: {
            VStack(spacing: 5) {
                HStack(spacing: 8) {
                    Image(systemName: gift ? "gift.fill" : "bolt.fill")
                    Text(gift ? "Подарить Pro" : (tier == 0 ? "Оформить Pro" : "Оформить Pro Max"))
                        .font(Theme.text(17, .bold))
                }
                HStack(spacing: 4) {
                    Text("\(selected.price.formatted())")
                    Image(systemName: "star.fill").font(.system(size: 11))
                    Text("· \(selected.label)").font(Theme.text(13))
                }
                .opacity(0.85)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                LinearGradient(colors: [Color(hex: 0x0A5CFF), Color(hex: 0x3D8BFF)], startPoint: .leading, endPoint: .trailing),
                in: RoundedRectangle(cornerRadius: 24, style: .continuous)
            )
            .shadow(color: Color(hex: 0x0A66FF).opacity(0.45), radius: 12, y: 4)
        }
        .buttonStyle(BunnyPressStyle())
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
    }
}

// MARK: - Пополнение токенов (PKG)
struct TokenPackage: Identifiable {
    let id: Int
    let tokens: Int
    let discount: Int
    let about: String
    let stars: Int
}

struct TopupView: View {
    @AppStorage("tokens") private var tokens = 120
    @AppStorage("pro") private var proLevel = 0
    @AppStorage("planUntil") private var planUntil = 0.0
    @State private var selected: Int? = nil

    private let packages: [TokenPackage] = [
        .init(id: 0, tokens: 500, discount: 10, about: "16 фото или 2 видео", stars: 450),
        .init(id: 1, tokens: 2000, discount: 20, about: "66 фото или 8 видео", stars: 1600),
        .init(id: 2, tokens: 5000, discount: 28, about: "166 фото или 20 видео", stars: 3600),
        .init(id: 3, tokens: 15000, discount: 34, about: "500 фото или 60 видео", stars: 9900)
    ]

    private var infinite: Bool {
        proLevel > 0 && planUntil > Date().timeIntervalSince1970 * 1000
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                // balance card
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(RadialGradient(colors: [Color(hex: 0x7FB0FF), Color(hex: 0x0A66FF)], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: 28))
                            .frame(width: 48, height: 48)
                        Image(systemName: "circle.hexagongrid.fill").foregroundStyle(.white)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(infinite ? "∞" : tokens.formatted())
                            .font(Theme.title(34))
                        Text(infinite ? "токены без списания по подписке" : "токенов на балансе")
                            .font(Theme.text(14))
                            .foregroundStyle(.white.opacity(0.65))
                    }
                    Spacer()
                }
                .padding(18)
                .foregroundStyle(.white)
                .background {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(
                            LinearGradient(colors: [Color(hex: 0x0A2A78), Color(hex: 0x07133A), Color(hex: 0x050B1E)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .overlay {
                            RadialGradient(colors: [Color(hex: 0x2F7BFF).opacity(0.5), .clear], center: .topLeading, startRadius: 0, endRadius: 200)
                        }
                }

                HStack(spacing: 8) {
                    costChip("photo", "Фото · 30")
                    costChip("film", "Видео · 250")
                }

                Text("Пополнить").font(Theme.title(17))

                VStack(spacing: 0) {
                    ForEach(packages) { p in
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) { selected = p.id }
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle().fill(RadialGradient(colors: [Color(hex: 0x7FB0FF), Color(hex: 0x0A66FF)], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: 16)).frame(width: 30, height: 30)
                                    Image(systemName: "circle.hexagongrid.fill").font(.system(size: 12)).foregroundStyle(.white)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text("\(p.tokens.formatted()) токенов").font(Theme.text(16, .medium))
                                        if p.discount > 0 {
                                            Text("-\(p.discount)%")
                                                .font(Theme.text(11, .bold))
                                                .foregroundStyle(Color(hex: 0x5AA0FF))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 1)
                                                .background(Color(hex: 0x0A66FF).opacity(0.22), in: RoundedRectangle(cornerRadius: 6))
                                        }
                                    }
                                    Text(p.about).font(Theme.text(13)).foregroundStyle(Theme.muted)
                                }
                                Spacer()
                                HStack(spacing: 4) {
                                    Image(systemName: "star.fill").foregroundStyle(Color(hex: 0xFFB340))
                                    Text(p.stars.formatted()).font(Theme.text(15, .bold))
                                }
                                Circle()
                                    .strokeBorder(selected == p.id ? Theme.accent : Theme.muted, lineWidth: 2)
                                    .background {
                                        if selected == p.id {
                                            Circle().fill(Theme.accent).padding(4)
                                        }
                                    }
                                    .frame(width: 22, height: 22)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(selected == p.id ? Theme.accent.opacity(0.14) : .clear)
                        }
                        .buttonStyle(.plain)
                        if p.id != packages.last?.id {
                            Divider().overlay(Theme.sep).padding(.leading, 56)
                        }
                    }
                }
                .bunnyCard()

                Text("Бесплатные токены").font(Theme.title(17))
                NavigationLink {
                    PartnerView()
                } label: {
                    IconRow(icon: "person.2", title: "Пригласить друга", subtitle: "За каждого друга", trailing: "plus")
                        .overlay(alignment: .trailing) {
                            Text("+30")
                                .font(Theme.text(11, .bold))
                                .foregroundStyle(Color(hex: 0x5AA0FF))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 1)
                                .background(Color(hex: 0x0A66FF).opacity(0.22), in: RoundedRectangle(cornerRadius: 6))
                                .padding(.trailing, 36)
                        }
                }
                .buttonStyle(.plain)
                .bunnyCard()

                Color.clear.frame(height: 90)
            }
            .padding(12)
        }
        .background(BunnyBackground())
        .navigationTitle("Мои токены")
        .safeAreaInset(edge: .bottom) {
            if let selected, let pkg = packages.first(where: { $0.id == selected }) {
                Button {
                    tokens += pkg.tokens
                    self.selected = nil
                } label: {
                    VStack(spacing: 4) {
                        Text("Купить \(pkg.tokens.formatted()) токенов")
                            .font(Theme.text(17, .bold))
                        HStack(spacing: 4) {
                            Text("\(pkg.stars.formatted())")
                            Image(systemName: "star.fill").font(.system(size: 11))
                        }
                        .font(Theme.text(13))
                        .opacity(0.85)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.button, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                }
                .buttonStyle(BunnyPressStyle())
                .padding(12)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private func costChip(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).foregroundStyle(Theme.accent)
            Text(text).font(Theme.text(14)).foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 11)
        .bunnyCard(16)
    }
}

struct PartnerView: View {
    private let link = "t.me/bunny?start=ref_5012390438"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    stat("Приглашено", "0")
                    stat("Заработано", "0")
                }
                Text("Ваша ссылка").font(Theme.title(17))
                VStack(spacing: 10) {
                    HStack {
                        Text(link).font(Theme.text(15)).lineLimit(1)
                        Spacer()
                        Button {
                            UIPasteboard.general.string = "https://\(link)"
                        } label: {
                            Image(systemName: "doc.on.doc").foregroundStyle(Theme.accent)
                        }
                    }
                    .padding(14)
                    .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                    Button {
                        // share
                    } label: {
                        HStack {
                            Image(systemName: "paperplane.fill")
                            Text("Пригласить друзей")
                        }
                        .font(Theme.text(16, .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(16)
                        .background(Theme.button, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                    .buttonStyle(BunnyPressStyle())
                }
                .padding(14)
                .bunnyCard()

                Text("Как это работает").font(Theme.title(17))
                VStack(spacing: 0) {
                    step(1, "Отправьте ссылку", "Друзьям или в чат")
                    step(2, "Друг запускает Bunny", "По вашей ссылке")
                    step(3, "Получайте токены", "Награда за каждого друга")
                }
                .bunnyCard()
            }
            .padding(12)
        }
        .background(BunnyBackground())
        .navigationTitle("Партнёрская программа")
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(Theme.text(13)).foregroundStyle(Theme.muted)
            Text(value).font(Theme.title(24))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .bunnyCard(20)
    }

    private func step(_ n: Int, _ title: String, _ sub: String) -> some View {
        HStack(spacing: 12) {
            Text("\(n)")
                .font(Theme.text(14, .bold))
                .foregroundStyle(Theme.accent)
                .frame(width: 28, height: 28)
                .background(Theme.accent.opacity(0.2), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Theme.text(15, .medium))
                Text(sub).font(Theme.text(13)).foregroundStyle(Theme.muted)
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}
