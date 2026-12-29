import SwiftUI

extension Color {
    init(hex: UInt) {
        self.init(red: Double((hex >> 16) & 255) / 255,
                  green: Double((hex >> 8) & 255) / 255,
                  blue: Double(hex & 255) / 255)
    }
}

// MARK: - SVG path parser (M L V C Q Z) from HTML mascot
struct SVGShape: Shape {
    let d: String

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let scanner = Scanner(string: d)
        scanner.charactersToBeSkipped = CharacterSet(charactersIn: " ,")
        var command: Character = "M"
        func number() -> CGFloat { CGFloat(scanner.scanDouble() ?? 0) }
        func point() -> CGPoint { let x = number(); return CGPoint(x: x, y: number()) }

        while !scanner.isAtEnd {
            if let letter = scanner.scanCharacters(from: .letters) { command = letter.first ?? "Z" }
            switch command {
            case "M": path.move(to: point()); command = "L"
            case "L": path.addLine(to: point())
            case "V": path.addLine(to: CGPoint(x: path.currentPoint?.x ?? 0, y: number()))
            case "C":
                let a = point(), b = point()
                path.addCurve(to: point(), control1: a, control2: b)
            case "Q":
                let a = point()
                path.addQuadCurve(to: point(), control: a)
            default: path.closeSubpath()
            }
        }
        // viewBox="22 18 176 168"
        let k = min(rect.width / 176, rect.height / 168)
        return path.applying(CGAffineTransform(a: k, b: 0, c: 0, d: k,
            tx: rect.midX - 110 * k, ty: rect.midY - 102 * k))
    }
}

// MARK: - Маскот: float / blink / hop / wink / ear / crown как в HTML
struct BunnyMascot: View {
    var size: CGFloat = 150
    @State private var floatY: CGFloat = 0
    @State private var hop = false
    @State private var blink = false
    @State private var winkRight = false
    @State private var earL: Double = 0
    @State private var earR: Double = 0
    @State private var crownTilt: Double = 0
    @State private var mouthScale: CGFloat = 1
    @State private var lookX: CGFloat = 0
    @State private var flip = false

    private let face = "M98 92Q110 90 122 92C127 93 136 96 140 101C148 114 149 136 143 151C136 166 124 172 110 172C96 172 84 166 77 151C71 136 72 114 80 101C84 96 93 93 98 92Z"
    private let lines = [
        "M80 101C70 79 67 48 79 29C90 46 98 70 98 92",
        "M140 101C150 79 153 48 141 29C130 46 122 70 122 92",
        "M98 89L98 72L104 79L110 67L116 79L122 72L122 89",
        "M80 121C86 115 99 116 107 121L105 135C99 140 87 140 82 135C79 131 78 125 80 121Z",
        "M140 121C134 115 121 116 113 121L115 135C121 140 133 140 138 135C141 131 142 125 140 121Z",
        "M107 121Q110 119 113 121",
        "M110 150.5V155.5M102 156Q106 160.5 110 155.5Q114 160.5 118 156",
        "M68 137L31 126M68 146L30 148M70 155L34 170",
        "M152 137L189 126M152 146L190 148M150 155L186 170"
    ]

    private var stroke: StrokeStyle {
        StrokeStyle(lineWidth: 4.4 * (size / 150), lineCap: .round, lineJoin: .round)
    }

    var body: some View {
        ZStack {
            // body + ears + whiskers
            SVGShape(d: face).fill(.white.opacity(0.08))
            SVGShape(d: face).stroke(style: stroke)
            ForEach(Array(lines.enumerated()), id: \.offset) { i, d in
                SVGShape(d: d)
                    .stroke(style: stroke)
                    .rotationEffect(.degrees(i == 0 ? earL : (i == 1 ? earR : 0)),
                                    anchor: i == 0 ? .bottomTrailing : (i == 1 ? .bottomLeading : .center))
                    .rotationEffect(.degrees(i == 2 ? crownTilt : 0), anchor: .bottom)
            }

            // eyes
            HStack(spacing: size * 0.12) {
                Ellipse()
                    .frame(width: size * 0.063, height: size * 0.08)
                    .scaleEffect(y: blink ? 0.08 : 1)
                Ellipse()
                    .frame(width: size * 0.063, height: size * 0.08)
                    .scaleEffect(y: (blink || winkRight) ? 0.08 : 1)
            }
            .offset(x: lookX, y: size * 0.147)

            // nose
            Ellipse()
                .frame(width: size * 0.073, height: size * 0.04)
                .offset(y: size * 0.253)

            // mouth pulse
            Capsule()
                .frame(width: size * 0.09 * mouthScale, height: size * 0.018)
                .offset(y: size * 0.30)
                .opacity(0.85)
        }
        .foregroundStyle(.white.opacity(0.93))
        .frame(width: size, height: size * 0.933)
        .rotation3DEffect(.degrees(flip ? 360 : 0), axis: (0, 1, 0))
        .offset(y: hop ? -26 : floatY)
        .onAppear { startIdle() }
        .onTapGesture { playTap() }
    }

    private func startIdle() {
        // float fl 3.4s
        withAnimation(.easeInOut(duration: 1.7).repeatForever(autoreverses: true)) {
            floatY = -7
        }
        // crown cr
        withAnimation(.easeInOut(duration: 1.7).repeatForever(autoreverses: true)) {
            crownTilt = -7
        }
        // mouth sm
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            mouthScale = 1.18
        }
        // ears ear keyframes-ish
        Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2.5))
                withAnimation(.easeInOut(duration: 0.18)) { earL = -13; earR = 10 }
                try? await Task.sleep(for: .milliseconds(220))
                withAnimation(.easeInOut(duration: 0.16)) { earL = 6; earR = -8 }
                try? await Task.sleep(for: .milliseconds(180))
                withAnimation(.easeInOut(duration: 0.16)) { earL = -5; earR = 4 }
                try? await Task.sleep(for: .milliseconds(160))
                withAnimation(.easeInOut(duration: 0.2)) { earL = 0; earR = 0 }
                try? await Task.sleep(for: .seconds(1.2))
            }
        }
        // blink bl every ~4s
        Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(4))
                withAnimation(.easeInOut(duration: 0.08)) { blink = true }
                try? await Task.sleep(for: .milliseconds(100))
                withAnimation(.easeInOut(duration: 0.08)) { blink = false }
            }
        }
        // occasional look / wink
        Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(Double.random(in: 6...11)))
                let mode = Int.random(in: 0...2)
                if mode == 0 {
                    withAnimation(.easeInOut(duration: 0.35)) { lookX = -4 }
                    try? await Task.sleep(for: .milliseconds(700))
                    withAnimation(.easeInOut(duration: 0.4)) { lookX = 4 }
                    try? await Task.sleep(for: .milliseconds(700))
                    withAnimation(.easeInOut(duration: 0.3)) { lookX = 0 }
                } else if mode == 1 {
                    withAnimation(.easeInOut(duration: 0.1)) { winkRight = true }
                    try? await Task.sleep(for: .milliseconds(280))
                    withAnimation(.easeInOut(duration: 0.1)) { winkRight = false }
                    withAnimation(.easeInOut(duration: 0.25).repeatCount(2, autoreverses: true)) {
                        mouthScale = 1.25
                    }
                } else {
                    withAnimation(.easeInOut(duration: 0.12).repeatCount(8, autoreverses: true)) {
                        earL = -12; earR = 12
                    }
                    try? await Task.sleep(for: .milliseconds(900))
                    withAnimation(.easeOut(duration: 0.2)) { earL = 0; earR = 0 }
                }
            }
        }
    }

    private func playTap() {
        // hop like a-hop
        withAnimation(.interpolatingSpring(stiffness: 280, damping: 12)) { hop = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            withAnimation(.interpolatingSpring(stiffness: 220, damping: 14)) { hop = false }
        }
        // sometimes flip
        if Bool.random() {
            withAnimation(.easeInOut(duration: 1.0)) { flip = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.05) { flip = false }
        }
    }
}

// MARK: - Главный экран
struct HomeView: View {
    @Binding var tab: Int
    @AppStorage("model") private var model = "Bunny Fast"
    @AppStorage("name") private var name = ""
    @AppStorage("skills") private var skills = "digest,motiv"
    @AppStorage("daily") private var daily = false
    @AppStorage("pro") private var proLevel = 0
    @AppStorage("planUntil") private var planUntil = 0.0
    @State private var showCustomize = false
    @State private var showPro = false

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: .now)
        let part = h < 5 ? "Доброй ночи" : h < 12 ? "Доброе утро" : h < 18 ? "Добрый день" : "Добрый вечер"
        return "\(part), \(name.isEmpty ? "друг" : name)!"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    hero
                    VStack(spacing: 12) {
                        HStack {
                            Text("Мои скиллы").font(Theme.title(17))
                            Spacer()
                            NavigationLink("Все скиллы") { SkillsView() }
                                .font(Theme.text(15, .medium))
                                .foregroundStyle(Theme.accent)
                        }
                        let mine = Skill.all.filter { skills.split(separator: ",").contains(Substring($0.id)) }
                        if mine.isEmpty {
                            VStack(spacing: 14) {
                                Text("Пока нет скиллов")
                                    .font(Theme.text(15))
                                    .foregroundStyle(Theme.muted)
                                NavigationLink { SkillsView() } label: {
                                    Text("Открыть каталог")
                                        .font(Theme.text(15, .semibold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 9)
                                        .background(Theme.button, in: Capsule())
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(22)
                            .bunnyCard()
                        } else {
                            VStack(spacing: 0) {
                                ForEach(mine) { skill in
                                    NavigationLink { SkillsView() } label: { row(skill) }
                                        .buttonStyle(.plain)
                                    if skill.id != mine.last?.id {
                                        Divider().overlay(Theme.sep).padding(.leading, 60)
                                    }
                                }
                            }
                            .bunnyCard()
                        }

                        Text("Быстрый доступ")
                            .font(Theme.title(17))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 12)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            Button { tab = 2 } label: {
                                tile("wand.and.stars", "Студия", "Фото и видео")
                            }
                            .buttonStyle(BunnyPressStyle())

                            NavigationLink { TopupView() } label: {
                                tile("circle.hexagongrid.fill", "Мои токены", "Баланс и пакеты")
                            }
                            .buttonStyle(BunnyPressStyle())

                            NavigationLink { ChatView() } label: {
                                tile("bubble.left.and.bubble.right", "Чат", "Спросить Bunny")
                            }
                            .buttonStyle(BunnyPressStyle())

                            NavigationLink { DailyView() } label: {
                                tile("bell", "Bunny Daily", daily ? "Включено" : "Выключено")
                            }
                            .buttonStyle(BunnyPressStyle())
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 24)
                }
            }
            .background(BunnyBackground())
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink { ModelsView() } label: {
                        Label(model, systemImage: "chevron.down").labelStyle(.titleAndIcon)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showPro = true
                    } label: {
                        Label(proLevel > 0 && planUntil > Date().timeIntervalSince1970 * 1000 ? "Подписка активна" : "Купить Pro", systemImage: "bolt.fill")
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .sheet(isPresented: $showCustomize) { CustomizeSheet() }
            .sheet(isPresented: $showPro) { NavigationStack { ProView() } }
        }
    }

    // hero: radial + vertical gradient как в HTML .hero
    private var hero: some View {
        VStack(spacing: 8) {
            ZStack(alignment: .bottomTrailing) {
                BunnyMascot()
                    .overlay {
                        ForEach(Array([(-66.0, -44.0), (60.0, -52), (66.0, 4), (-72.0, 10), (-36.0, -68)].enumerated()), id: \.offset) { i, p in
                            Image(systemName: "sparkle")
                                .font(.system(size: 12))
                                .foregroundStyle(Color(hex: 0xCFEAFF))
                                .phaseAnimator([false, true]) { star, on in
                                    star.opacity(on ? 1 : 0).scaleEffect(on ? 1 : 0.3).rotationEffect(.degrees(on ? 90 : 0))
                                } animation: { _ in
                                    .easeInOut(duration: 1.2).delay(Double(i) * 0.2).repeatForever(autoreverses: true)
                                }
                                .offset(x: p.0, y: p.1)
                        }
                    }
                Button { showCustomize = true } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 26, height: 26)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().strokeBorder(.white.opacity(0.28), lineWidth: 1))
                }
                .offset(x: -30, y: -10)
            }
            BunnyWordmark()
            Text(greeting)
                .font(Theme.title(23))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.text)
        }
        .padding(.top, 16)
        .padding(.bottom, 44)
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                LinearGradient(stops: [
                    .init(color: Color(hex: 0x0A2A78), location: 0),
                    .init(color: Color(hex: 0x0A1F5C), location: 0.22),
                    .init(color: Color(hex: 0x07133A), location: 0.5),
                    .init(color: Color(hex: 0x050B1E), location: 0.75),
                    .init(color: Color(hex: 0x04060C), location: 0.97)
                ], startPoint: .top, endPoint: .bottom)
                // radial как в CSS radial-gradient(70% 34% at 50% 26%, rgba(47,123,255,.45), transparent)
                RadialGradient(
                    colors: [Color(hex: 0x2F7BFF).opacity(0.45), .clear],
                    center: UnitPoint(x: 0.5, y: 0.26),
                    startRadius: 0,
                    endRadius: 180
                )
                // aurora blobs a1/a2
                Circle()
                    .fill(Color(hex: 0x1F4DFF).opacity(0.45))
                    .frame(width: 240, height: 240)
                    .blur(radius: 50)
                    .offset(x: -90, y: -60)
                Circle()
                    .fill(Color(hex: 0x3D8BFF).opacity(0.32))
                    .frame(width: 240, height: 240)
                    .blur(radius: 50)
                    .offset(x: 100, y: 20)
            }
            .padding(.top, -220)
            .allowsHitTesting(false)
        }
    }

    private func icon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color(hex: 0x6CC4FF))
            .frame(width: 34, height: 34)
            .background(Color(hex: 0x6CC4FF).opacity(0.17), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func row(_ skill: Skill) -> some View {
        HStack(spacing: 12) {
            icon(skill.icon)
            VStack(alignment: .leading, spacing: 1) {
                Text(skill.title).font(Theme.text(16, .medium))
                Text(skill.about).font(Theme.text(13)).foregroundStyle(Theme.muted)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.muted)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }

    private func tile(_ symbol: String, _ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            icon(symbol).padding(.bottom, 8)
            Text(title).font(Theme.text(16, .medium))
            Text(subtitle).font(Theme.text(13)).foregroundStyle(Theme.muted).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .bunnyCard(20)
    }
}

// MARK: - Заглушки экранов, если их нет в других файлах
