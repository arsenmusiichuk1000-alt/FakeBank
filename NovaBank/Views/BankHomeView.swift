import SwiftUI

struct BankHomeView: View {
    @State private var tapCount = 0
    @State private var lastTapDate: Date?
    @State private var showPinPad = false
    @State private var showDemoNotice = false
    @State private var hideBalance = false

    private let requiredTaps = 7
    private let tapWindow: TimeInterval = 2.5

    private let quickActions: [QuickAction] = [
        QuickAction(title: "Переказ", icon: "arrow.left.arrow.right"),
        QuickAction(title: "Поповнити", icon: "plus.circle.fill"),
        QuickAction(title: "Історія", icon: "clock.arrow.circlepath"),
        QuickAction(title: "Ще", icon: "square.grid.2x2.fill")
    ]

    private let demoTransactions: [DemoTransaction] = [
        DemoTransaction(title: "Кава", subtitle: "Сьогодні, 09:14", amount: "−68,00 ₴", icon: "cup.and.saucer.fill", isIncome: false),
        DemoTransaction(title: "Зарплата", subtitle: "Вчора, 18:02", amount: "+28 000,00 ₴", icon: "arrow.down.left", isIncome: true),
        DemoTransaction(title: "Сільпо", subtitle: "Вчора, 19:45", amount: "−1 243,60 ₴", icon: "cart.fill", isIncome: false),
        DemoTransaction(title: "Комуналка", subtitle: "12 числа", amount: "−2 150,00 ₴", icon: "bolt.fill", isIncome: false)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        header
                        balanceCard
                        quickActionsRow
                        recentSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(isPresented: $showPinPad) {
                PinPadView()
            }
            .alert("Демо-режим", isPresented: $showDemoNotice) {
                Button("Зрозуміло", role: .cancel) {}
            } message: {
                Text("Це декоративний інтерфейс. Він не підключений до жодного банку, а баланс і операції вигадані.")
            }
        }
    }

    private var background: some View {
        LinearGradient(
            colors: [
                Color(red: 0.04, green: 0.07, blue: 0.12),
                Color(red: 0.02, green: 0.03, blue: 0.06)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var header: some View {
        HStack {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.vaultMint)
                        .frame(width: 34, height: 34)
                    Image(systemName: "building.columns.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color(red: 0.02, green: 0.12, blue: 0.10))
                }
                Text("NovaBank")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                registerSecretTap()
            }

            Spacer()

            Button {
                showDemoNotice = true
            } label: {
                Image(systemName: "bell.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.white.opacity(0.08)))
            }
            .buttonStyle(.plain)
        }
    }

    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Загальний баланс")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
                Spacer()
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        hideBalance.toggle()
                    }
                } label: {
                    Image(systemName: hideBalance ? "eye.slash.fill" : "eye.fill")
                        .foregroundStyle(.white.opacity(0.8))
                }
                .buttonStyle(.plain)
            }

            Text(hideBalance ? "₴ ••••••" : "₴ 24 580,50")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Spacer(minLength: 0)

            HStack {
                Text("•••• 4821")
                    .font(.system(.subheadline, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                Text("NOVA")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .italic()
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .padding(22)
        .frame(height: 190)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.07, green: 0.42, blue: 0.36),
                            Color(red: 0.03, green: 0.20, blue: 0.25),
                            Color(red: 0.05, green: 0.09, blue: 0.22)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.35), radius: 18, y: 10)
    }

    private var quickActionsRow: some View {
        HStack(spacing: 12) {
            ForEach(quickActions) { action in
                Button {
                    showDemoNotice = true
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: action.icon)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Color.vaultMint)
                            .frame(width: 52, height: 52)
                            .background(Circle().fill(Color.white.opacity(0.07)))
                            .overlay(Circle().stroke(Color.white.opacity(0.06), lineWidth: 1))
                        Text(action.title)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.white.opacity(0.85))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Останні операції")
                .font(.headline)
                .foregroundStyle(.white)

            VStack(spacing: 4) {
                ForEach(demoTransactions) { item in
                    HStack(spacing: 12) {
                        Image(systemName: item.icon)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(item.isIncome ? Color.vaultMint : Color.white.opacity(0.85))
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Color.white.opacity(0.07)))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                            Text(item.subtitle)
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.55))
                        }

                        Spacer()

                        Text(item.amount)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(item.isIncome ? Color.vaultMint : Color.white)
                    }
                    .padding(.vertical, 8)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.white.opacity(0.045))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
            )
        }
    }

    private func registerSecretTap() {
        let now = Date()

        if let last = lastTapDate, now.timeIntervalSince(last) <= tapWindow {
            tapCount += 1
        } else {
            tapCount = 1
        }

        lastTapDate = now
        Haptics.impact(.soft)

        if tapCount >= requiredTaps {
            tapCount = 0
            lastTapDate = nil
            Haptics.notify(.success)
            showPinPad = true
        }
    }
}

private struct QuickAction: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
}

private struct DemoTransaction: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let amount: String
    let icon: String
    let isIncome: Bool
}
