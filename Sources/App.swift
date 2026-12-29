import SwiftUI

@main
struct BunnyApp: App {
    @StateObject private var session = SessionStore()
    @StateObject private var chat = ChatStore()

    init() { Theme.registerFonts() }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(session)
                .environmentObject(chat)
                .modifier(MaintenanceGate())
                .bunnyToast()
                .preferredColorScheme(.dark)
                .task {
                    await session.checkAccess()
                    await session.pullMe()
                    while !Task.isCancelled {
                        try? await Task.sleep(for: .seconds(15))
                        if !Task.isCancelled {
                            await session.checkAccess()
                            await session.pullMe()
                        }
                    }
                }
                .overlay {
                    if let gift = session.tokenGift {
                        TokenGiftOverlay(amount: gift.amount, balance: gift.balance) {
                            session.tokenGift = nil
                        }
                    }
                    if let gift = session.planGift {
                        PlanGiftOverlay(level: gift.level, days: gift.days, until: gift.until) {
                            session.planGift = nil
                        }
                    }
                    if let err = session.error {
                        ErrorView(
                            error: err,
                            onHome: { session.error = nil },
                            onRetry: {
                                session.error = nil
                                Task {
                                    await session.checkAccess()
                                    await session.pullMe()
                                }
                            },
                            onPro: {
                                session.error = nil
                            }
                        )
                        .environmentObject(session)
                    }
                }
        }
    }
}
