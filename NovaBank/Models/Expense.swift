import Foundation

struct Expense: Identifiable, Codable, Equatable {
    let id: UUID
    var amount: Decimal
    var category: ExpenseCategory
    var note: String
    var date: Date

    init(id: UUID = UUID(), amount: Decimal, category: ExpenseCategory, note: String = "", date: Date = Date()) {
        self.id = id
        self.amount = amount
        self.category = category
        self.note = note
        self.date = date
    }
}

enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    case food = "Їжа"
    case transport = "Транспорт"
    case entertainment = "Розваги"
    case health = "Здоров'я"
    case shopping = "Покупки"
    case bills = "Комуналка"
    case other = "Інше"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .entertainment: return "popcorn.fill"
        case .health: return "cross.case.fill"
        case .shopping: return "bag.fill"
        case .bills: return "bolt.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}
