import SwiftUI

struct VaultView: View {
    @EnvironmentObject private var store: ExpenseStore
    @EnvironmentObject private var secret: SecretStore

    @State private var showAdd = false
    @State private var showChangePIN = false

    private var monthExpenses: [Expense] {
        store.expenses(inMonthOf: Date())
    }

    private var monthTotal: Decimal {
        monthExpenses.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.vaultBackground.ignoresSafeArea()

                VStack(spacing: 14) {
                    summaryCard
                        .padding(.horizontal, 20)
                        .padding(.top, 8)

                    if store.expenses.isEmpty {
                        emptyState
                    } else {
                        expensesList
                    }
                }
            }
            .navigationTitle("Витрати")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.vaultBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            secret.isUnlocked = false
                        }
                    } label: {
                        Label("Закрити", systemImage: "lock.fill")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showChangePIN = true
                    } label: {
                        Image(systemName: "key.fill")
                    }
                    .accessibilityLabel("Змінити PIN")
                }
            }
            .sheet(isPresented: $showAdd) {
                AddExpenseView()
            }
            .sheet(isPresented: $showChangePIN) {
                ChangePinView()
            }
        }
        .tint(.vaultMint)
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Витрати за цей місяць")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.55))
                    Text(Money.format(monthTotal))
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }

                Spacer(minLength: 12)

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Записів")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.55))
                    Text("\(store.expenses.count)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.vaultMint)
                }
            }

            Button {
                showAdd = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                    Text("Додати витрату")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(Color(red: 0.02, green: 0.10, blue: 0.08))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.vaultMint)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.vaultCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "tray")
                .font(.system(size: 38, weight: .regular))
                .foregroundStyle(.white.opacity(0.3))
            Text("Витрат ще немає")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.85))
            Text("Натисни «Додати витрату», щоб зробити перший запис.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.5))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var expensesList: some View {
        List {
            ForEach(store.expenses) { expense in
                ExpenseRow(expense: expense)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            store.delete(expense)
                        } label: {
                            Label("Видалити", systemImage: "trash")
                        }
                    }
            }
            .onDelete { offsets in
                store.delete(at: offsets, from: store.expenses)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
}

private struct ExpenseRow: View {
    let expense: Expense

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "uk_UA")
        formatter.dateFormat = "d MMMM, HH:mm"
        return formatter
    }()

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: expense.category.icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.vaultMint)
                .frame(width: 42, height: 42)
                .background(Circle().fill(Color.vaultMint.opacity(0.12)))

            VStack(alignment: .leading, spacing: 3) {
                Text(expense.category.rawValue)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                if !expense.note.isEmpty {
                    Text(expense.note)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                        .lineLimit(2)
                }
                Text(Self.dateFormatter.string(from: expense.date))
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.45))
            }

            Spacer(minLength: 8)

            Text(Money.format(expense.amount))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.vaultCard.opacity(0.9))
        )
    }
}
