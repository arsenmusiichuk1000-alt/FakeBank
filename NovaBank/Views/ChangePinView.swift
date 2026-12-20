import SwiftUI

struct ChangePinView: View {
    @EnvironmentObject private var secret: SecretStore
    @Environment(\.dismiss) private var dismiss

    @State private var newPIN = ""
    @State private var confirmPIN = ""
    @State private var errorMessage: String?

    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case new
        case confirm
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("Новий PIN", text: newPINBinding)
                        .keyboardType(.numberPad)
                        .textContentType(.oneTimeCode)
                        .focused($focusedField, equals: .new)

                    SecureField("Повтори PIN", text: confirmPINBinding)
                        .keyboardType(.numberPad)
                        .textContentType(.oneTimeCode)
                        .focused($focusedField, equals: .confirm)
                } header: {
                    Text("Новий 4-значний код")
                } footer: {
                    Text("PIN зберігається лише на цьому пристрої у вигляді хешу.")
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Зміна PIN")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") {
                        save()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                focusedField = .new
            }
        }
        .tint(.vaultMint)
    }

    private var newPINBinding: Binding<String> {
        Binding(
            get: { newPIN },
            set: { newPIN = Self.sanitize($0) }
        )
    }

    private var confirmPINBinding: Binding<String> {
        Binding(
            get: { confirmPIN },
            set: { confirmPIN = Self.sanitize($0) }
        )
    }

    private static func sanitize(_ value: String) -> String {
        String(value.filter(\.isNumber).prefix(4))
    }

    private func save() {
        guard newPIN.count == 4 else {
            errorMessage = "PIN має містити рівно 4 цифри."
            return
        }
        guard newPIN == confirmPIN else {
            errorMessage = "Коди не збігаються."
            return
        }

        secret.setPIN(newPIN)
        Haptics.notify(.success)
        dismiss()
    }
}
