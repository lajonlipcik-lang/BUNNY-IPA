import SwiftUI

// MARK: - Скиллы (SKC из HTML)
struct Skill: Identifiable {
    let id, icon, title, about, category: String
    static let all: [Skill] = [
        .init(id: "digest", icon: "envelope", title: "Утренний дайджест", about: "Новости, погода и планы к 8:00", category: "Продуктивность"),
        .init(id: "motiv", icon: "lightbulb", title: "Ежедневная мотивация", about: "Короткий заряд на день", category: "Продуктивность"),
        .init(id: "week", icon: "calendar", title: "Планировщик недели", about: "Расставит дела по дням", category: "Продуктивность"),
        .init(id: "mail", icon: "envelope.open", title: "Разбор почты", about: "Выделит важное и набросает ответы", category: "Работа"),
        .init(id: "meet", icon: "bell", title: "Напоминания о встречах", about: "Подтянет события из календаря", category: "Работа"),
        .init(id: "sum", icon: "bubble.left", title: "Саммари чата", about: "Итоги обсуждений за день", category: "Работа"),
        .init(id: "post", icon: "pencil", title: "Пост для канала", about: "Черновик в вашем стиле", category: "Контент"),
        .init(id: "plan", icon: "list.bullet", title: "Контент-план", about: "Идеи и график публикаций", category: "Контент")
    ]
}

struct SkillsView: View {
    @AppStorage("skills") private var saved = "digest,motiv"
    @State private var query = ""
    @State private var category = "Все"

    private var list: [Skill] {
        Skill.all.filter {
            (category == "Все" || $0.category == category) &&
            (query.isEmpty || "\($0.title) \($0.about)".localizedCaseInsensitiveContains(query))
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Chips(items: ["Все", "Продуктивность", "Работа", "Контент"], selection: $category)
                VStack(spacing: 0) {
                    ForEach(list) { skill in
                        Button {
                            toggle(skill.id)
                            ToastCenter.shared.show(isOn(skill.id) ? "Скилл добавлен" : "Скилл убран")
                        } label: {
                            IconRow(icon: skill.icon, title: skill.title, subtitle: skill.about,
                                    trailing: isOn(skill.id) ? "checkmark" : "plus")
                        }
                        .buttonStyle(.plain)
                        if skill.id != list.last?.id {
                            Divider().overlay(Theme.sep).padding(.leading, 60)
                        }
                    }
                }
                .bunnyCard()
                if list.isEmpty {
                    Text("Ничего не найдено").foregroundStyle(Theme.muted).padding(.top, 24)
                }
            }
            .padding(12)
        }
        .background(BunnyBackground())
        .searchable(text: $query, prompt: "Найти скилл")
        .navigationTitle("Скиллы")
    }

    private func isOn(_ id: String) -> Bool {
        saved.split(separator: ",").contains(Substring(id))
    }

    private func toggle(_ id: String) {
        var set = Set(saved.split(separator: ",").map(String.init))
        if set.remove(id) == nil { set.insert(id) }
        saved = set.sorted().joined(separator: ",")
    }
}
