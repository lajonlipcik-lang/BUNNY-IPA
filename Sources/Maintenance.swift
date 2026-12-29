import SwiftUI

// Проверяет /api/status каждые 15 секунд, как в HTML
struct MaintenanceGate: ViewModifier {
    @State private var active = false
    @State private var notice = ""

    private struct Status: Decodable {
        let maintenance: Bool?
        let notice: String?
    }

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $active) {
                VStack(spacing: 20) {
                    BunnyMascot()
                    Text("Технические работы").font(.title.bold())
                    Text(notice.isEmpty ? "Скоро вернёмся" : notice).multilineTextAlignment(.center)
                    Button("Проверить снова") { Task { await check() } }
                        .buttonStyle(.borderedProminent)
                }
                .padding(32)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(hex: 0x07133A).ignoresSafeArea())
                .preferredColorScheme(.dark)
                .interactiveDismissDisabled()
            }
            .task {
                while !Task.isCancelled && !Config.api.isEmpty {
                    await check()
                    try? await Task.sleep(for: .seconds(15))
                }
            }
    }

    private func check() async {
        guard let url = URL(string: Config.api + "/api/status?t=\(Int(Date().timeIntervalSince1970))"),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let status = try? JSONDecoder().decode(Status.self, from: data) else { return }
        notice = status.notice ?? ""
        active = status.maintenance ?? false
    }
}
