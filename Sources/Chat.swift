import SwiftUI
import PhotosUI
import AVFoundation

struct Media: Identifiable {
    let id = UUID()
    let isVideo: Bool
    let preview: UIImage
    let frames: [Data]   // фото — один кадр, видео — четыре
}

struct RemoteMedia: Decodable {
    let id: String
    let k: String?
}

struct Message: Identifiable {
    let id = UUID()
    let isUser: Bool
    var text: String
    var media: [Media] = []
    var remote: [RemoteMedia] = []
}

private func apiRequest(_ path: String) -> URLRequest? {
    guard !Config.api.isEmpty, let url = URL(string: Config.api + path) else { return nil }
    var req = URLRequest(url: url)
    req.setValue(Config.initData, forHTTPHeaderField: "X-Init-Data")
    req.setValue("application/json", forHTTPHeaderField: "Content-Type")
    return req
}

@MainActor
final class ChatStore: ObservableObject {
    @Published var messages: [Message] = []
    @Published var busy = false
    @Published var error: String?
    private var task: Task<Void, Never>?

    private struct Saved: Decodable {
        let r: String
        let t: String?
        let m: [RemoteMedia]?
    }

    func stop() { task?.cancel() }

    func loadHistory() async {
        guard !busy, let req = apiRequest("/api/history"),
              let (data, _) = try? await URLSession.shared.data(for: req),
              let items = try? JSONDecoder().decode([Saved].self, from: data),
              !items.isEmpty, !busy else { return }
        messages = items.map { Message(isUser: $0.r == "u", text: $0.t ?? "", remote: $0.m ?? []) }
    }

    func send(_ text: String, media: [Media], name: String) {
        messages.append(Message(isUser: true, text: text, media: media))
        messages.append(Message(isUser: false, text: ""))
        let i = messages.count - 1
        busy = true
        error = nil
        task = Task {
            defer {
                busy = false
                if messages[i].text.isEmpty { messages.remove(at: i) }
            }
            do {
                guard var req = apiRequest("/api/chat") else {
                    try await Task.sleep(for: .seconds(3.2))
                    let demo = "Привет, \(name)! 👋 Это демо-ответ: сервер пока не подключён. Как только подключите бота, я буду отвечать по-настоящему, с вашей моделью и настройками."
                    for word in demo.split(separator: " ") {
                        messages[i].text += word + " "
                        try await Task.sleep(for: .milliseconds(60))
                    }
                    return
                }
                let items: [[String: Any]] = media.map { m in
                    m.isVideo
                        ? ["kind": "video", "frames": m.frames.map { $0.base64EncodedString() }]
                        : ["kind": "image", "data": m.frames[0].base64EncodedString()]
                }
                req.httpMethod = "POST"
                req.httpBody = try JSONSerialization.data(withJSONObject: ["text": text, "media": items])
                let (bytes, response) = try await URLSession.shared.bytes(for: req)
                let code = (response as? HTTPURLResponse)?.statusCode ?? 0
                guard code == 200 else {
                    let known = [402: "Недостаточно токенов 🐰 Запрос не отправлен ИИ.", 413: "Файл слишком большой",
                                 429: "Bunny ещё отвечает, подождите секунду", 400: "Не удалось отправить сообщение",
                                 502: "Сервис ответа временно недоступен, попробуйте ещё раз"]
                    error = known[code] ?? "Не удалось получить ответ (\(code))"
                    return
                }
                var data = Data()
                for try await byte in bytes {
                    data.append(byte)
                    if let s = String(data: data, encoding: .utf8) { messages[i].text = s }
                }
            } catch {
                if !Task.isCancelled { self.error = "Не удалось получить ответ" }
            }
        }
    }
}

// MARK: - Подготовка файлов
private func jpeg(_ image: UIImage, max side: CGFloat) -> Data {
    let k = min(1, side / Swift.max(image.size.width, image.size.height))
    let size = CGSize(width: image.size.width * k, height: image.size.height * k)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: size, format: format)
        .jpegData(withCompressionQuality: 0.85) { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
}

private func loadMedia(_ item: PhotosPickerItem) async -> Media? {
    guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
    if !item.supportedContentTypes.contains(where: { $0.conforms(to: .movie) }) {
        guard data.count <= 30_000_000, let image = UIImage(data: data) else { return nil }
        return Media(isVideo: false, preview: image, frames: [jpeg(image, max: 1280)])
    }
    guard data.count <= 200_000_000 else { return nil }
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mov")
    defer { try? FileManager.default.removeItem(at: url) }
    do {
        try data.write(to: url)
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        var frames: [Data] = []
        for part in [0.1, 0.35, 0.6, 0.85] {
            let shot = try await generator.image(at: CMTime(seconds: duration * part, preferredTimescale: 600)).image
            frames.append(jpeg(UIImage(cgImage: shot), max: 768))
        }
        guard let preview = UIImage(data: frames[0]) else { return nil }
        return Media(isVideo: true, preview: preview, frames: frames)
    } catch { return nil }
}

// MARK: - Экран чата
struct ChatView: View {
    @EnvironmentObject private var chat: ChatStore
    @AppStorage("name") private var name = ""
    @State private var input = ""
    @State private var picked: [PhotosPickerItem] = []
    @State private var attached: [Media] = []
    @State private var loading = false

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(chat.messages) { Bubble(message: $0) }
            }
            .padding(12)
        }
        .defaultScrollAnchor(.bottom)
        .scrollDismissesKeyboard(.interactively)
        .background(Color(hex: 0x04060C).ignoresSafeArea())
        .safeAreaInset(edge: .bottom) { bar }
        .navigationTitle("Чат")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .task { await chat.loadHistory() }
        .onChange(of: picked) {
            let items = picked
            guard !items.isEmpty else { return }
            picked = []
            loading = true
            Task {
                for item in items where attached.count < 4 {
                    if let media = await loadMedia(item) { attached.append(media) }
                    else { chat.error = "Не удалось прочитать файл или он слишком большой" }
                }
                loading = false
            }
        }
    }

    private var bar: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let error = chat.error {
                Text(error).font(.footnote).padding(10).liquidGlass(cornerRadius: 14)
                    .onTapGesture { chat.error = nil }
            }
            if !attached.isEmpty {
                HStack(spacing: 8) {
                    ForEach(attached) { media in
                        Thumb(media: media, side: 56)
                            .overlay(alignment: .topTrailing) {
                                Button { attached.removeAll { $0.id == media.id } } label: {
                                    Image(systemName: "xmark.circle.fill")
                                }
                            }
                    }
                }
            }
            HStack(alignment: .bottom, spacing: 8) {
                PhotosPicker(selection: $picked, maxSelectionCount: max(1, 4 - attached.count),
                             matching: .any(of: [.images, .videos])) {
                    Group {
                        if loading { ProgressView() } else { Image(systemName: "paperclip") }
                    }
                    .frame(width: 44, height: 44)
                    .liquidGlass(cornerRadius: 22)
                }
                .disabled(attached.count >= 4)
                TextField("Сообщение", text: $input, axis: .vertical)
                    .lineLimit(1...5)
                    .padding(11)
                    .liquidGlass(cornerRadius: 22)
                Button(action: send) {
                    Image(systemName: chat.busy ? "stop.fill" : "paperplane.fill")
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Color(hex: 0x0A66FF), in: Circle())
                }
                .disabled(loading && !chat.busy)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private func send() {
        if chat.busy { chat.stop(); return }
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty || !attached.isEmpty else { return }
        chat.send(text, media: attached, name: name.isEmpty ? "друг" : name)
        input = ""
        attached = []
    }
}

struct Thumb: View {
    let media: Media
    let side: CGFloat
    var body: some View {
        Image(uiImage: media.preview)
            .resizable()
            .scaledToFill()
            .frame(width: side, height: side)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay { if media.isVideo { Image(systemName: "play.fill").foregroundStyle(.white) } }
    }
}

struct RemoteThumb: View {
    let item: RemoteMedia
    @State private var image: UIImage?
    var body: some View {
        ZStack {
            Color.white.opacity(0.12)
            if let image { Image(uiImage: image).resizable().scaledToFill() }
            if item.k == "video" { Image(systemName: "play.fill") }
        }
        .frame(width: 110, height: 110)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .task {
            guard let req = apiRequest("/api/media/" + item.id),
                  let (data, _) = try? await URLSession.shared.data(for: req) else { return }
            image = UIImage(data: data)
        }
    }
}

struct Bubble: View {
    let message: Message
    @State private var start = Date()

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !message.media.isEmpty || !message.remote.isEmpty {
                LazyVGrid(columns: [GridItem(.fixed(110)), GridItem(.fixed(110))], spacing: 4) {
                    ForEach(message.media) { Thumb(media: $0, side: 110) }
                    ForEach(message.remote, id: \.id) { RemoteThumb(item: $0) }
                }
                .fixedSize()
            }
            if !message.isUser && message.text.isEmpty {
                TimelineView(.periodic(from: start, by: 1)) { context in
                    let s = max(0, Int(context.date.timeIntervalSince(start)))
                    Text("Думаю  " + (s < 60 ? "\(s)с" : String(format: "%dм %02dс", s / 60, s % 60)))
                        .foregroundStyle(.secondary)
                }
            } else if !message.text.isEmpty {
                Text(message.text).textSelection(.enabled)
            }
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 9)
        .background(Color(hex: message.isUser ? 0x0A66FF : 0x0E1424),
                    in: UnevenRoundedRectangle(topLeadingRadius: 18,
                        bottomLeadingRadius: message.isUser ? 18 : 6,
                        bottomTrailingRadius: message.isUser ? 6 : 18,
                        topTrailingRadius: 18))
        .padding(message.isUser ? .leading : .trailing, 48)
        .frame(maxWidth: .infinity, alignment: message.isUser ? .trailing : .leading)
    }
}
