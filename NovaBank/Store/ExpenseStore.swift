import Foundation
import Combine

final class ExpenseStore: ObservableObject {
    @Published private(set) var expenses: [Expense] = []

    private let fileURL: URL

    init() {
        let fileManager = FileManager.default
        let base = (try? fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? fileManager.temporaryDirectory

        let directory = base.appendingPathComponent("NovaBankVault", isDirectory: true)
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)

        fileURL = directory.appendingPathComponent("expenses.json")
        load()
    }

    func add(_ expense: Expense) {
        expenses.append(expense)
        sortExpenses()
        save()
    }

    func delete(_ expense: Expense) {
        expenses.removeAll { $0.id == expense.id }
        save()
    }

    func delete(at offsets: IndexSet, from list: [Expense]) {
        let ids = Set(offsets.map { list[$0].id })
        expenses.removeAll { ids.contains($0.id) }
        save()
    }

    func expenses(inMonthOf date: Date) -> [Expense] {
        let calendar = Calendar.current
        return expenses.filter { calendar.isDate($0.date, equalTo: date, toGranularity: .month) }
    }

    private func sortExpenses() {
        expenses.sort { $0.date > $1.date }
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        guard let stored = try? decoder.decode([Expense].self, from: data) else { return }
        expenses = stored
        sortExpenses()
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        guard let data = try? encoder.encode(expenses) else { return }
        try? data.write(to: fileURL, options: [.atomic])
    }
}
