import SwiftUI

struct AddExpenseView: View {
    @EnvironmentObject private var store: ExpenseStore
    @Environment(\.dismiss) private var dismiss

    @State private var amountText = ""
    @State private var category: ExpenseCategory = .food
    @State private var note = ""
    @State private var date = Date()

    @FocusState private var amountFocused: Bool

    private var parsedAmount: Decimal? {
        let normalized = amountText
            .replacingOccurrences(of: ",", with: ".")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard
            !normalized.isEmpty,
            let value = Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX")),
            value > 0
        else {
            return nil
        }
        return value
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Сума") {
                    HStack(spacing: 8) {
                        Text("₴")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(Color.vaultMint)
                        TextField("0,00", text: $amountText)
                            .keyboardType(.decimalPad)
                            .font(.title3.weight(.semibold))
                            .focused($amountFocused)
                    }
                }

                Section("Категорія") {
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 92), spacing: 8)],
                        spacing: 8
                    ) {
                        ForEach(ExpenseCategory.allCases) { item in
                            categoryButton(item)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Деталі") {
                    TextField("Коментар (необов'язково)", text: $note)
                    DatePicker(
                        "Дата",
                        selection: $date,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }
            }
            .navigationTitle("Нова витрата")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Додати") {
                        save()
                    }
                    .fontWeight(.semibold)
                    .disabled(parsedAmount == nil)
                }
            }
            .onAppear {
                amountFocused = true
            }
        }
        .tint(.vaultMint)
    }

    private func categoryButton(_ item: ExpenseCategory) -> some View {
        let isSelected = category == item

        return Button {
            category = item
            Haptics.impact(.light)
        } label: {
            VStack(spacing: 6) {
                Image(systemName: item.icon)
                    .font(.system(size: 16, weight: .semibold))
                Text(item.rawValue)
                    .font(.caption.weight(.medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .padding(.horizontal, 4)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? Color.vaultMint.opacity(0.22) : Color.secondary.opacity(0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isSelected ? Color.vaultMint : Color.clear, lineWidth: 1.5)
            )
            .foregroundStyle(isSelected ? Color.vaultMint : Color.primary)
        }
        .buttonStyle(.plain)
    }

    private func save() {
        guard let amount = parsedAmount else { return }

        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let expense = Expense(
            amount: amount,
            category: category,
            note: trimmedNote,
            date: date
        )

        store.add(expense)
        Haptics.notify(.success)
        dismiss()
    }
}
