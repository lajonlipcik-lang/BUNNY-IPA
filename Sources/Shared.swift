import SwiftUI
import UIKit

// MARK: - Глобальный toast (как toast() в HTML)
@MainActor
final class ToastCenter: ObservableObject {
    static let shared = ToastCenter()
    @Published var message: String?
    private var hideTask: Task<Void, Never>?

    func show(_ text: String) {
        hideTask?.cancel()
        message = text
        hideTask = Task {
            try? await Task.sleep(for: .seconds(2.2))
            withAnimation { message = nil }
        }
    }
}

struct ToastOverlay: ViewModifier {
    @ObservedObject private var toast = ToastCenter.shared
    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let message = toast.message {
                Text(message)
                    .font(Theme.text(14, .medium))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(Color(hex: 0x1C2648).opacity(0.92), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .padding(.horizontal, 20)
                    .padding(.bottom, 96)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(60)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: toast.message)
    }
}

extension View {
    func bunnyToast() -> some View { modifier(ToastOverlay()) }
}

// MARK: - Темы кастомизации (THEMES из HTML)
struct BunnyTheme: Identifiable {
    let id: Int
    let colors: [Color]
    static let all: [BunnyTheme] = [
        .init(id: 0, colors: [Color(hex: 0x3D8BFF), Color(hex: 0x1537B8), Color(hex: 0x08123A)]),
        .init(id: 1, colors: [Color(hex: 0x9A6CFF), Color(hex: 0x4A2AA8), Color(hex: 0x150A40)]),
        .init(id: 2, colors: [Color(hex: 0x3DD68F), Color(hex: 0x0F6E52), Color(hex: 0x04231C)]),
        .init(id: 3, colors: [Color(hex: 0xFF6BA0), Color(hex: 0xA8174F), Color(hex: 0x34061C)]),
        .init(id: 4, colors: [Color(hex: 0xFFC04D), Color(hex: 0xA8650A), Color(hex: 0x331D02)])
    ]
}

// MARK: - Sheet кастомизации (openSheet из HTML)
struct CustomizeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("bunnyTheme") private var themeIdx = 0
    @State private var preview = 0
    @State private var showPro = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Color.black.opacity(0.85), in: Circle())
                }
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)

            HStack(alignment: .center, spacing: 2) {
                BunnyMascot(size: 118)
                    .rotationEffect(.degrees(-6))
                Image(systemName: "arrow.right")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.top, 12)
                ZStack {
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: BunnyTheme.all[preview].colors,
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                        .frame(width: 118, height: 118)
                        .shadow(color: .black.opacity(0.5), radius: 14, y: 10)
                    BunnyMascot(size: 90)
                }
            }
            .padding(.top, 8)

            HStack(spacing: 10) {
                ForEach(BunnyTheme.all) { t in
                    Button {
                        withAnimation { preview = t.id }
                    } label: {
                        Circle()
                            .fill(LinearGradient(colors: Array(t.colors.prefix(2)), startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 28, height: 28)
                            .overlay {
                                if preview == t.id {
                                    Circle().strokeBorder(.white, lineWidth: 2)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 14)

            Text("PRO")
                .font(Theme.text(13, .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    LinearGradient(colors: [Color(hex: 0x2F7BFF), Color(hex: 0x58B8FF)], startPoint: .leading, endPoint: .trailing),
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.white.opacity(0.35), lineWidth: 1))
                .padding(.top, 8)

            Text("Кастомизируйте Вашего Bunny")
                .font(Theme.title(24))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
                .padding(.top, 14)

            Text("Свой цвет и образ. Аватар будет и в приложении, и в боте")
                .font(Theme.text(16))
                .foregroundStyle(.white.opacity(0.62))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.top, 8)

            Button {
                showPro = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.fill")
                    Text("Приобрести Pro")
                }
                .font(Theme.text(17, .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(17)
                .background(
                    LinearGradient(colors: [Color(hex: 0x0A5CFF), Color(hex: 0x3D8BFF)], startPoint: .leading, endPoint: .trailing),
                    in: RoundedRectangle(cornerRadius: 26, style: .continuous)
                )
                .overlay(RoundedRectangle(cornerRadius: 26).strokeBorder(.white.opacity(0.35), lineWidth: 1.5))
            }
            .buttonStyle(BunnyPressStyle())
            .padding(.horizontal, 16)
            .padding(.top, 18)
            .padding(.bottom, 22)
        }
        .background {
            LinearGradient(
                colors: [
                    Color(hex: 0x5CBCFF),
                    Color(hex: 0x2F7BFF),
                    Color(hex: 0x1537B8),
                    Color(hex: 0x08123A)
                ],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
        }
        .onAppear {
            preview = themeIdx
            // авто-перебор тем как SW в HTML
            Task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(2.8))
                    withAnimation { preview = (preview + 1) % BunnyTheme.all.count }
                }
            }
        }
        .sheet(isPresented: $showPro) {
            NavigationStack { ProView() }
        }
    }
}

// MARK: - Подарок токенов (token-gift)
struct TokenGiftOverlay: View {
    let amount: Int
    let balance: Int?
    var onDismiss: () -> Void
    @State private var visible = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea().onTapGesture(perform: dismiss)
            VStack(spacing: 8) {
                Text("✦  ·  ✧  ·  ✦")
                    .foregroundStyle(Color(hex: 0xFFE49A))
                    .tracking(13)
                    .font(.system(size: 13))
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [Color(hex: 0xFFF3BD), Color(hex: 0xE8AD42), Color(hex: 0x9C5C17)], center: UnitPoint(x: 0.35, y: 0.28), startRadius: 0, endRadius: 40))
                        .frame(width: 76, height: 76)
                        .overlay(Circle().strokeBorder(Color(hex: 0xFFE8A1), lineWidth: 3))
                    Text("✦").font(.system(size: 38)).foregroundStyle(Color(hex: 0xFFF4C6))
                }
                .scaleEffect(visible ? 1 : 0.35)
                Text("Bunny решил сделать тебе подарок!")
                    .font(Theme.text(19, .bold))
                    .multilineTextAlignment(.center)
                Text("+\(amount.formatted()) токенов")
                    .font(Theme.title(30))
                    .foregroundStyle(Color(hex: 0xFFDF8A))
                Text("Токены уже зачислены на твой баланс 🐰")
                    .font(Theme.text(13))
                    .foregroundStyle(.white.opacity(0.78))
                if let balance {
                    Text("Теперь на балансе: \(balance.formatted()) токенов")
                        .font(Theme.text(13))
                        .foregroundStyle(.white.opacity(0.7))
                }
                Text("✦  ·  ✧  ·  ✦")
                    .foregroundStyle(Color(hex: 0xFFE49A))
                    .tracking(13)
                    .font(.system(size: 13))
                    .padding(.top, 6)
            }
            .padding(24)
            .frame(maxWidth: 310)
            .background(
                LinearGradient(colors: [Color(hex: 0x26345E).opacity(0.97), Color(hex: 0x121935).opacity(0.98)], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 26, style: .continuous)
            )
            .overlay(RoundedRectangle(cornerRadius: 26).strokeBorder(.white.opacity(0.2), lineWidth: 1))
            .scaleEffect(visible ? 1 : 0.78)
            .opacity(visible ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { visible = true }
            Task {
                try? await Task.sleep(for: .seconds(4.2))
                dismiss()
            }
        }
    }

    private func dismiss() {
        withAnimation { visible = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: onDismiss)
    }
}

// MARK: - Подарок подписки
struct PlanGiftOverlay: View {
    let level: Int
    let days: Int
    let until: Date
    var onDismiss: () -> Void
    @State private var visible = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [Color(hex: 0xFFF3BD), Color(hex: 0xE8AD42)], center: .center, startRadius: 0, endRadius: 40))
                        .frame(width: 76, height: 76)
                    Text("✦").font(.system(size: 38))
                }
                Text("Bunny решил сделать тебе подарок!")
                    .font(Theme.text(19, .bold)).multilineTextAlignment(.center)
                Text(level == 2 ? "Bunny Pro Max" : "Bunny Pro")
                    .font(Theme.title(28))
                    .foregroundStyle(Color(hex: 0xFFDF8A))
                Text("Тебе подарена подписка. Теперь возможностей ещё больше 🐰")
                    .font(Theme.text(13)).foregroundStyle(.white.opacity(0.78)).multilineTextAlignment(.center)
                Text("Срок: \(days) дней · до \(until.formatted(date: .numeric, time: .omitted))")
                    .font(Theme.text(13)).foregroundStyle(.white.opacity(0.7))
            }
            .padding(24)
            .frame(maxWidth: 310)
            .background(Color(hex: 0x1C2648).opacity(0.96), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .scaleEffect(visible ? 1 : 0.8)
            .opacity(visible ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { visible = true }
            Task {
                try? await Task.sleep(for: .seconds(4.4))
                onDismiss()
            }
        }
    }
}

// MARK: - API (как в HTML: me, access, settings, models, status)
enum BunnyAPI {
    static func headers() -> [String: String] {
        [
            "Content-Type": "application/json",
            "X-Init-Data": Config.initData
        ]
    }

    static func get(_ path: String) async throws -> Data {
        guard !Config.api.isEmpty, let url = URL(string: Config.api + path) else {
            throw URLError(.badURL)
        }
        var req = URLRequest(url: url)
        headers().forEach { req.setValue($0.value, forHTTPHeaderField: $0.key) }
        req.cachePolicy = .reloadIgnoringLocalCacheData
        let (data, resp) = try await URLSession.shared.data(for: req)
        if let http = resp as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw NSError(domain: "Bunny", code: http.statusCode)
        }
        return data
    }

    static func put(_ path: String, body: [String: Any]) async throws -> Data {
        guard !Config.api.isEmpty, let url = URL(string: Config.api + path) else {
            throw URLError(.badURL)
        }
        var req = URLRequest(url: url)
        req.httpMethod = "PUT"
        headers().forEach { req.setValue($0.value, forHTTPHeaderField: $0.key) }
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, resp) = try await URLSession.shared.data(for: req)
        if let http = resp as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw NSError(domain: "Bunny", code: http.statusCode)
        }
        return data
    }
}

@MainActor
final class SessionStore: ObservableObject {
    @Published var tokens: Int = UserDefaults.standard.integer(forKey: "tokens").nonZeroOr(120)
    @Published var proLevel: Int = UserDefaults.standard.integer(forKey: "pro")
    @Published var planUntil: Double = UserDefaults.standard.double(forKey: "planUntil")
    @Published var blocked = false
    @Published var blockReason = ""
    @Published var error: BunnyError?
    @Published var tokenGift: (amount: Int, balance: Int?)?
    @Published var planGift: (level: Int, days: Int, until: Date)?

    func pullMe() async {
        guard !Config.api.isEmpty else { return }
        do {
            let data = try await BunnyAPI.get("/api/me?ts=\(Int(Date().timeIntervalSince1970))")
            guard let j = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return }
            if let t = j["tok"] as? Int {
                tokens = t
                UserDefaults.standard.set(t, forKey: "tokens")
            }
            if let lvl = j["lvl"] as? Int {
                proLevel = min(2, max(0, lvl))
                UserDefaults.standard.set(proLevel, forKey: "pro")
            }
            if let until = j["until"] as? Double {
                planUntil = until
                UserDefaults.standard.set(until, forKey: "planUntil")
            }
            if let notices = j["tokenNotices"] as? [[String: Any]], let first = notices.first,
               let amount = first["amount"] as? Int, amount > 0 {
                tokenGift = (amount, j["tok"] as? Int)
            }
            if let notices = j["planNotices"] as? [[String: Any]], let first = notices.first,
               let level = first["level"] as? Int, let days = first["days"] as? Int, let until = first["until"] as? Double {
                planGift = (level, days, Date(timeIntervalSince1970: until / 1000))
            }
        } catch {
            // тихо
        }
    }

    func checkAccess() async {
        guard !Config.api.isEmpty else { return }
        do {
            let data = try await BunnyAPI.get("/api/access?ts=\(Int(Date().timeIntervalSince1970))")
            guard let j = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return }
            blocked = (j["blocked"] as? Bool) ?? false
            blockReason = (j["reason"] as? String) ?? ""
            if blocked { self.error = .blocked }
        } catch {
            if let e = error as NSError?, e.domain == "Bunny" {
                self.error = BunnyError(rawValue: String(e.code)) ?? .internalErr
            }
        }
    }
}

private extension Int {
    func nonZeroOr(_ fallback: Int) -> Int { self == 0 ? fallback : self }
}
