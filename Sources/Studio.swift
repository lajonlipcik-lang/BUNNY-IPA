import SwiftUI
import PhotosUI
import UIKit

struct Template: Identifiable, Hashable {
    let id, name, icon: String
    let from, to: UInt
    static let all: [Template] = [
        .init(id: "avatar", name: "Аватар Bunny", icon: "person", from: 0x5CB6FF, to: 0x1537B8),
        .init(id: "poster", name: "Постер", icon: "photo", from: 0x10183A, to: 0x27386E),
        .init(id: "sticker", name: "Стикеры", icon: "star", from: 0x5CB6FF, to: 0x0B2A6B),
        .init(id: "card", name: "Открытка", icon: "gift", from: 0x7AA7FF, to: 0x162A7A),
        .init(id: "wall", name: "Обои", icon: "wand.and.stars", from: 0x0E1630, to: 0x1F2F63),
        .init(id: "logo", name: "Логотип", icon: "lightbulb", from: 0x2F7BFF, to: 0x0A1230),
        .init(id: "portrait", name: "Портрет", icon: "theatermasks", from: 0x3D8BFF, to: 0x0A1F5C),
        .init(id: "scene", name: "Сцена", icon: "film", from: 0x1A2A5C, to: 0x0A1230),
        .init(id: "style", name: "Стилизация", icon: "sparkles", from: 0x6CC4FF, to: 0x1537B8),
        .init(id: "cover", name: "Обложка", icon: "photo.on.rectangle", from: 0x0E1630, to: 0x2F7BFF),
        .init(id: "meme", name: "Мем", icon: "bubble.left", from: 0x4D8DFF, to: 0x0B2A6B),
        .init(id: "icon", name: "Иконка", icon: "diamond", from: 0x8FD8FF, to: 0x162A7A)
    ]
}

struct GenModel: Identifiable {
    let name, about: String
    let tier: Int
    var id: String { name }
    static let photo: [GenModel] = [
        .init(name: "Bunny Vision", about: "Детали и надписи", tier: 0),
        .init(name: "Bunny Flash", about: "Быстрый и точный", tier: 0),
        .init(name: "Bunny Lite", about: "Похожесть лица", tier: 0),
        .init(name: "Bunny Pro Image", about: "Премиальный фотореализм", tier: 1)
    ]
    static let video: [GenModel] = [
        .init(name: "Bunny Motion Mini", about: "Быстрая и доступная · 720p", tier: 0),
        .init(name: "Bunny Motion", about: "Быстрое видео · 768p", tier: 1),
        .init(name: "Bunny Cinema", about: "Кинематограф · 720p", tier: 1),
        .init(name: "Bunny Film 4K", about: "Создание фильма · до 4K", tier: 2)
    ]
}

struct TemplateGrid: View {
    let items: [Template]
    let tap: (Template) -> Void
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.element.id) { i, t in
                Button { tap(t) } label: {
                    VStack {
                        Image(systemName: t.icon).font(.system(size: 32)).frame(maxHeight: .infinity)
                        Text(t.name).font(Theme.text(13, .bold)).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .padding(8)
                    .frame(maxWidth: .infinity)
                    .aspectRatio(0.75, contentMode: .fit)
                    .foregroundStyle(.white)
                    .background(
                        LinearGradient(colors: [Color(hex: t.from), Color(hex: t.to)], startPoint: .top, endPoint: .bottom),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
                }
                .buttonStyle(BunnyPressStyle())
            }
        }
    }
}

struct StudioRoute: Hashable {
    var video = false
    var template: Template?
}

struct GenerateView: View {
    @AppStorage("tokens") private var tokens = 120
    @AppStorage("pro") private var proLevel = 0
    @AppStorage("planUntil") private var planUntil = 0.0
    @State private var route: StudioRoute?
    @State private var sheet: Template?

    private var infinite: Bool {
        proLevel > 0 && planUntil > Date().timeIntervalSince1970 * 1000
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    // tokens bar
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("мои токены").font(Theme.text(13)).foregroundStyle(Theme.muted)
                            HStack(spacing: 6) {
                                Image(systemName: "circle.hexagongrid.fill").foregroundStyle(Theme.accent)
                                Text(infinite ? "∞" : tokens.formatted()).font(Theme.text(17, .semibold))
                            }
                        }
                        Spacer()
                        NavigationLink { TopupView() } label: {
                            Text("Пополнить")
                                .font(Theme.text(15, .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 9)
                                .background(Theme.button, in: Capsule())
                        }
                    }
                    .padding(16)
                    .bunnyCard()

                    VStack(spacing: 0) {
                        Button { route = StudioRoute() } label: {
                            IconRow(icon: "photo", title: "Создать фото", subtitle: "Генерация на сервере")
                        }
                        Divider().overlay(Theme.sep).padding(.leading, 60)
                        Button { route = StudioRoute(video: true) } label: {
                            IconRow(icon: "film", title: "Создать видео", subtitle: "Генерация на сервере")
                        }
                    }
                    .buttonStyle(.plain)
                    .bunnyCard()

                    HStack {
                        Text("Шаблоны").font(Theme.title(17))
                        Spacer()
                        NavigationLink("Показать все") {
                            ScrollView {
                                TemplateGrid(items: Template.all) { sheet = $0 }
                                    .padding(12)
                            }
                            .background(BunnyBackground())
                            .navigationTitle("Шаблоны")
                        }
                        .font(Theme.text(15, .medium))
                        .foregroundStyle(Theme.accent)
                    }
                    .padding(.top, 8)

                    TemplateGrid(items: Array(Template.all.prefix(6))) { sheet = $0 }
                }
                .padding(12)
            }
            .background(BunnyBackground())
            .navigationTitle("Студия")
            .navigationDestination(item: $route) { StudioForm(video: $0.video, template: $0.template) }
            .sheet(item: $sheet) { t in
                TemplateSheet(template: t) {
                    sheet = nil
                    route = StudioRoute(template: t)
                } onClose: { sheet = nil }
            }
        }
    }
}

struct TemplateSheet: View {
    let template: Template
    var onUse: () -> Void
    var onClose: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.1), in: Circle())
                }
                Spacer()
            }
            Image(systemName: template.icon)
                .font(.system(size: 56))
                .foregroundStyle(.white)
                .frame(width: 140, height: 140)
                .background(
                    LinearGradient(colors: [Color(hex: template.from), Color(hex: template.to)], startPoint: .top, endPoint: .bottom),
                    in: RoundedRectangle(cornerRadius: 26, style: .continuous)
                )
                .shadow(color: Color(hex: 0x0A66FF).opacity(0.4), radius: 20, y: 10)

            Text(template.name).font(Theme.title(22)).foregroundStyle(.white)
            Text("Готовый стиль для генерации. Можно сразу запустить или открыть в студии.")
                .font(Theme.text(15))
                .foregroundStyle(.white.opacity(0.55))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)

            Button(action: onUse) {
                Text("Использовать")
                    .font(Theme.text(16, .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(Theme.button, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
            .buttonStyle(BunnyPressStyle())

            Button(action: onClose) {
                Text("Закрыть")
                    .font(Theme.text(16, .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .background {
            LinearGradient(colors: [Color(hex: 0x141C34).opacity(0.97), Color(hex: 0x080C1C).opacity(0.98)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

struct StudioForm: View {
    var video: Bool
    var template: Template?
    @AppStorage("pro") private var proLevel = 0
    @State private var modelIdx = 0
    @State private var aspectIdx = 0
    @State private var durationIdx = 0
    @State private var usePrompt = false
    @State private var prompt = ""
    @State private var toast = ""
    @State private var pickerItem: PhotosPickerItem?
    @State private var pickedImage: UIImage?

    private var models: [GenModel] { video ? GenModel.video : GenModel.photo }
    private var aspects: [(String, String)] {
        video
            ? [("9:16", "Вертикаль"), ("1:1", "Квадрат"), ("16:9", "Горизонталь")]
            : [("2:3", "Портрет"), ("1:1", "Квадрат"), ("3:2", "Альбом")]
    }
    private let durations = [("5 секунд", 5), ("10 секунд", 10), ("15 секунд", 15)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    HStack(spacing: 12) {
                        if let pickedImage {
                            Image(uiImage: pickedImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 52, height: 52)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Фото выбрано").font(Theme.text(16, .semibold))
                                Text("Нажмите, чтобы заменить").font(Theme.text(13)).foregroundStyle(Theme.muted)
                            }
                        } else {
                            Image(systemName: video ? "film" : "photo")
                            Text(video ? "Загрузить фото для анимации" : "Загрузить селфи или фото")
                                .font(Theme.text(16, .semibold))
                        }
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(Theme.accent)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Theme.accent.opacity(0.14), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
                .buttonStyle(BunnyPressStyle())
                .onChange(of: pickerItem) {
                    guard let pickerItem else { return }
                    Task {
                        if let data = try? await pickerItem.loadTransferable(type: Data.self),
                           let image = UIImage(data: data) {
                            pickedImage = image
                        } else {
                            toast = "Не удалось прочитать фото"
                        }
                    }
                }

                // chips template / prompt
                HStack(spacing: 8) {
                    chip("Выбрать шаблон", !usePrompt) { usePrompt = false }
                    chip("Свой промпт", usePrompt) { usePrompt = true }
                }

                if usePrompt {
                    TextField("Опишите, что сгенерировать…", text: $prompt, axis: .vertical)
                        .font(Theme.text(16))
                        .padding(14)
                        .bunnyCard(18)
                        .lineLimit(3...6)
                } else if let template {
                    HStack {
                        Image(systemName: template.icon)
                        Text(template.name).font(Theme.text(16, .medium))
                        Spacer()
                    }
                    .padding(14)
                    .bunnyCard(18)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(Template.all.prefix(8)) { t in
                                VStack {
                                    Image(systemName: t.icon)
                                    Text(t.name).font(Theme.text(12, .bold)).lineLimit(1)
                                }
                                .foregroundStyle(.white)
                                .frame(width: 100, height: 120)
                                .background(
                                    LinearGradient(colors: [Color(hex: t.from), Color(hex: t.to)], startPoint: .top, endPoint: .bottom),
                                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                                )
                            }
                        }
                    }
                }

                section("Модель") {
                    ForEach(Array(models.enumerated()), id: \.offset) { i, m in
                        Button {
                            if m.tier > proLevel {
                                toast = m.tier > 1 ? "Модель доступна в Bunny Pro Max" : "Модель доступна в Bunny Pro"
                            } else {
                                modelIdx = i
                            }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(m.name).font(Theme.text(16, .medium))
                                    Text(m.about).font(Theme.text(13)).foregroundStyle(Theme.muted)
                                }
                                Spacer()
                                if m.tier > proLevel {
                                    Image(systemName: "lock.fill").foregroundStyle(Theme.muted)
                                } else if modelIdx == i {
                                    Image(systemName: "checkmark").foregroundStyle(Theme.accent)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)
                        if i < models.count - 1 { Divider().overlay(Theme.sep).padding(.leading, 14) }
                    }
                }

                section("Соотношение") {
                    HStack(spacing: 8) {
                        ForEach(Array(aspects.enumerated()), id: \.offset) { i, a in
                            Button {
                                aspectIdx = i
                            } label: {
                                VStack(spacing: 4) {
                                    Text(a.0).font(Theme.text(15, .bold))
                                    Text(a.1).font(Theme.text(12)).opacity(0.7)
                                }
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(aspectIdx == i ? Theme.button : Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(10)
                }

                if video {
                    section("Длительность") {
                        HStack(spacing: 8) {
                            ForEach(Array(durations.enumerated()), id: \.offset) { i, d in
                                Button { durationIdx = i } label: {
                                    Text(d.0)
                                        .font(Theme.text(14, .semibold))
                                        .foregroundStyle(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(durationIdx == i ? Theme.button : Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(10)
                    }
                }

                Color.clear.frame(height: 80)
            }
            .padding(12)
        }
        .background(BunnyBackground())
        .navigationTitle(video ? "Создать видео" : "Создать фото")
        .safeAreaInset(edge: .bottom) {
            Button {
                toast = "Генерация фото и видео временно недоступна. Токены не списываются."
            } label: {
                Text("Генерация временно недоступна")
                    .font(Theme.text(16, .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(Theme.button, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
            .buttonStyle(BunnyPressStyle())
            .padding(12)
        }
        .overlay(alignment: .bottom) {
            if !toast.isEmpty {
                Text(toast)
                    .font(Theme.text(14, .medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(Color(hex: 0x1C2648).opacity(0.92), in: Capsule())
                    .padding(.bottom, 90)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { toast = "" }
                    }
            }
        }
    }

    private func chip(_ title: String, _ on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.text(14, .semibold))
                .foregroundStyle(on ? .white : Theme.muted)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(on ? Theme.button : Theme.card, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(Theme.title(17))
            VStack(spacing: 0, content: content).bunnyCard()
        }
    }
}
