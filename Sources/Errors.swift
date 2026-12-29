import SwiftUI

enum BunnyError: String, CaseIterable, Identifiable {
    case badRequest = "400"
    case unauthorized = "401"
    case forbidden = "403"
    case notFound = "404"
    case timeout = "408"
    case teapot = "418"
    case tooMany = "429"
    case internalErr = "500"
    case badGateway = "502"
    case unavailable = "503"
    case gatewayTimeout = "504"
    case version = "505"
    case offline = "offline"
    case blocked = "blocked"
    case maintenance = "maintenance"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .badRequest: return "Заяц не понял запрос"
        case .unauthorized: return "Нужно войти"
        case .forbidden: return "Сюда нельзя"
        case .notFound: return "Тут пусто"
        case .timeout: return "Время вышло"
        case .teapot: return "Я — чайник"
        case .tooMany: return "Слишком много запросов"
        case .internalErr: return "Внутренняя ошибка"
        case .badGateway: return "Плохой шлюз"
        case .unavailable: return "Сервис недоступен"
        case .gatewayTimeout: return "Шлюз не ответил"
        case .version: return "Версия не поддерживается"
        case .offline: return "Нет сети"
        case .blocked: return "Доступ ограничен"
        case .maintenance: return "Технические работы"
        }
    }

    var message: String {
        switch self {
        case .badRequest: return "Что-то не так с отправленными данными. Проверьте их и попробуйте ещё раз."
        case .unauthorized: return "Заяц-охранник вас не узнал. Откройте Bunny заново через Telegram."
        case .forbidden: return "У вас нет доступа к этому разделу. Возможно, он открывается с Bunny Pro."
        case .notFound: return "Мы обыскали все норы, но такой страницы не нашли. Возможно, ссылка устарела."
        case .timeout: return "Сервер слишком долго не отвечал. Попробуйте ещё раз."
        case .teapot: return "Заяц отказывается варить кофе: он чайник. Да, это настоящий код 418."
        case .tooMany: return "Заяц запыхался. Передохните минутку, и продолжим."
        case .internalErr: return "Что-то сломалось на нашей стороне. Заяц уже чинит, попробуйте позже."
        case .badGateway: return "Соседний сервер ответил что-то странное. Заяц перегрыз провод, но уже сращивает."
        case .unavailable: return "Сервис перегружен, и заяц задремал. Загляните чуть позже."
        case .gatewayTimeout: return "Ответ шёл так долго, что заяц зевнул и достал песочные часы."
        case .version: return "Приложение и сервер говорят на разных версиях. Обновите приложение."
        case .offline: return "Заяц замёрз без интернета. Проверьте подключение, и всё заработает."
        case .blocked: return "Доступ к аккаунту временно закрыт. Если это ошибка, обратитесь в поддержку."
        case .maintenance: return "Заяц надел каску и улучшает Bunny. Обычно это занимает около 15 минут."
        }
    }

    var codeLabel: String {
        switch self {
        case .offline: return "NO CONNECTION"
        case .blocked: return "ACCESS RESTRICTED"
        case .maintenance: return "UNDER MAINTENANCE"
        case .teapot: return "I'M A TEAPOT"
        default: return rawValue
        }
    }

    var color: Color {
        switch self {
        case .forbidden, .blocked, .internalErr, .badGateway: return Color(hex: 0xFF5C6C)
        case .tooMany: return Color(hex: 0xFF9F1A)
        case .notFound, .offline: return Color(hex: 0x5CB6FF)
        case .teapot: return Color(hex: 0x35D07F)
        case .maintenance: return Color(hex: 0xFFC83D)
        case .version: return Color(hex: 0xB48CFF)
        default: return Color(hex: 0xFFB340)
        }
    }
}

struct ErrorView: View {
    let error: BunnyError
    var onHome: () -> Void
    var onRetry: () -> Void
    var onPro: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            BunnyMascot(size: 130)
            VStack(spacing: 4) {
                Text(error.rawValue == "offline" ? "OFF" : (error == .maintenance ? "⚙" : error.rawValue))
                    .font(Theme.title(20))
                    .foregroundStyle(error.color)
                Text(error.codeLabel)
                    .font(Theme.text(12, .bold))
                    .foregroundStyle(Theme.muted)
                    .tracking(1)
            }
            Text(error.title)
                .font(Theme.title(23))
                .multilineTextAlignment(.center)
            Text(error.message)
                .font(Theme.text(15))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            if error == .forbidden {
                Button("Посмотреть Pro", action: { onPro?() })
                    .font(Theme.text(16, .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(Theme.button, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .padding(.horizontal, 24)
            }

            if error != .maintenance && error != .blocked {
                Button("На главную", action: onHome)
                    .font(Theme.text(16, .semibold))
                    .foregroundStyle(Theme.accent)
            }

            Button(error == .blocked || error == .maintenance ? "Проверить снова" : "Попробовать снова", action: onRetry)
                .font(Theme.text(16, .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(Theme.button, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .padding(.horizontal, 24)

            Text("Код: \(error.rawValue)")
                .font(Theme.text(12))
                .foregroundStyle(Theme.muted)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(BunnyBackground())
    }
}
