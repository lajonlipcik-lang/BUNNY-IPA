import SwiftUI
import CoreText

enum Theme {
    static let bg = Color(hex: 0x04060C)
    static let card = Color(hex: 0x0E1424)
    static let text = Color(hex: 0xF2F6FF)
    static let muted = Color(hex: 0x8792AD)
    static let accent = Color(hex: 0x5CB6FF)
    static let button = Color(hex: 0x0A66FF)
    static let sep = Color.white.opacity(0.08)

    static func title(_ size: CGFloat) -> Font {
        .custom("Unbounded", size: size).weight(.bold)
    }
    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .custom("Onest", size: size).weight(weight)
    }

    static func registerFonts() {
        for url in Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? [] {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}

// MARK: - Фон как .bgfx (три орба + медленный drift bgd)
struct BunnyBackground: View {
    @State private var drift = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Theme.bg
                glow(0x2F7BFF, 0.34)
                    .offset(x: drift ? 70 : 0, y: drift ? -50 : 0)
                    .position(x: 60, y: 340)
                glow(0x3D8BFF, 0.22)
                    .offset(x: drift ? -40 : 0, y: drift ? 30 : 0)
                    .position(x: geo.size.width - 20, y: geo.size.height * 0.6)
                glow(0x0A66FF, 0.24)
                    .offset(x: drift ? 50 : 0, y: drift ? -40 : 0)
                    .position(x: 100, y: geo.size.height - 80)
            }
            .animation(.easeInOut(duration: 20).repeatForever(autoreverses: true), value: drift)
            .onAppear { drift = true }
        }
        .ignoresSafeArea()
    }

    private func glow(_ hex: UInt, _ opacity: Double) -> some View {
        Circle()
            .fill(RadialGradient(
                colors: [Color(hex: hex).opacity(opacity), .clear],
                center: .center, startRadius: 0, endRadius: 180
            ))
            .frame(width: 440, height: 440)
            .scaleEffect(drift ? 1.15 : 1)
    }
}

// MARK: - Карточки: на iOS 26+ системный Liquid Glass, иначе лёгкий fallback
extension View {
    @ViewBuilder
    func bunnyCard(_ radius: CGFloat = 22) -> some View {
        if #available(iOS 26.0, *) {
            // Системный Liquid Glass (iOS 26+)
            self.glassEffect(.regular, in: .rect(cornerRadius: radius))
        } else {
            self.background(
                LinearGradient(
                    colors: [.white.opacity(0.075), .white.opacity(0.03)],
                    startPoint: .top, endPoint: .bottom
                ),
                in: RoundedRectangle(cornerRadius: radius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(.white.opacity(0.09), lineWidth: 0.5)
            )
        }
    }

    func bunnyList() -> some View {
        scrollContentBackground(.hidden).background(BunnyBackground())
    }
}

// MARK: - Чипы
struct Chips: View {
    let items: [String]
    @Binding var selection: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(items, id: \.self) { item in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                            selection = item
                        }
                    } label: {
                        Text(item)
                            .font(Theme.text(14, .semibold))
                            .foregroundStyle(selection == item ? .white : Theme.muted)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(selection == item ? Theme.button : Theme.card, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// MARK: - Строка .row
struct IconRow: View {
    let icon, title, subtitle: String
    var trailing = "chevron.right"
    var accent: Color = Theme.accent

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 34, height: 34)
                .background(accent.opacity(0.17), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(Theme.text(16, .medium))
                if !subtitle.isEmpty {
                    Text(subtitle).font(Theme.text(13)).foregroundStyle(Theme.muted)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: trailing)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(trailing == "checkmark" ? Theme.accent : Theme.muted)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }
}

// MARK: - Бегущий градиент «BUNNY» как .wm
struct BunnyWordmark: View {
    @State private var phase: CGFloat = 0

    var body: some View {
        Text("BUNNY")
            .font(Theme.title(15))
            .tracking(6.7)
            .foregroundStyle(
                LinearGradient(
                    colors: [
                        .white,
                        Color(hex: 0x8FD4FF),
                        .white,
                        Color(hex: 0x8FD4FF),
                        .white
                    ],
                    startPoint: UnitPoint(x: phase - 0.5, y: 0.5),
                    endPoint: UnitPoint(x: phase + 0.5, y: 0.5)
                )
            )
            .onAppear {
                withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                    phase = 1.5
                }
            }
    }
}

// MARK: - Press scale как :active
struct BunnyPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.65), value: configuration.isPressed)
    }
}
