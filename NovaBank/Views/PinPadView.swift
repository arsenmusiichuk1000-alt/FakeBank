import SwiftUI

struct PinPadView: View {
    @EnvironmentObject private var secret: SecretStore
    @Environment(\.dismiss) private var dismiss

    @State private var pin = ""
    @State private var errorMessage: String?
    @State private var shakeTrigger = 0

    private let pinLength = 4

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.08, blue: 0.13),
                    Color(red: 0.02, green: 0.03, blue: 0.06)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Text("Скасувати")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }
                .padding(.top, 12)

                Spacer(minLength: 0)

                VStack(spacing: 10) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(Color.vaultMint)
                    Text("Секретний код")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                    Text("Введи 4-значний PIN")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.55))
                }

                HStack(spacing: 18) {
                    ForEach(0..<pinLength, id: \.self) { index in
                        Circle()
                            .fill(index < pin.count ? Color.vaultMint : Color.white.opacity(0.10))
                            .frame(width: 16, height: 16)
                            .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1))
                    }
                }
                .modifier(ShakeEffect(animatableData: CGFloat(shakeTrigger)))
                .animation(.linear(duration: 0.4), value: shakeTrigger)

                Text(errorMessage ?? " ")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Color(red: 1.0, green: 0.42, blue: 0.42))
                    .frame(height: 18)

                keypad
                    .padding(.top, 4)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 24)
        }
    }

    private var keypad: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 24), count: 3),
            spacing: 18
        ) {
            ForEach(1...9, id: \.self) { number in
                digitButton("\(number)")
            }

            Color.clear
                .frame(width: 74, height: 74)

            digitButton("0")

            Button {
                deleteLastDigit()
            } label: {
                Image(systemName: "delete.left.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .frame(width: 74, height: 74)
            }
            .buttonStyle(.plain)
        }
    }

    private func digitButton(_ digit: String) -> some View {
        Button {
            appendDigit(digit)
        } label: {
            Text(digit)
                .font(.system(size: 30, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 74, height: 74)
                .background(Circle().fill(Color.white.opacity(0.09)))
                .overlay(Circle().stroke(Color.white.opacity(0.08), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func appendDigit(_ digit: String) {
        guard pin.count < pinLength else { return }

        errorMessage = nil
        let candidate = pin + digit
        pin = candidate
        Haptics.impact(.light)

        if candidate.count == pinLength {
            checkPin(candidate)
        }
    }

    private func deleteLastDigit() {
        guard !pin.isEmpty else { return }
        pin.removeLast()
        Haptics.impact(.light)
    }

    private func checkPin(_ candidate: String) {
        if secret.verify(candidate) {
            Haptics.notify(.success)
            secret.isUnlocked = true
            dismiss()
        } else {
            Haptics.notify(.error)
            errorMessage = "Невірний код. Спробуй ще раз."
            shakeTrigger += 1
            pin = ""
        }
    }
}
