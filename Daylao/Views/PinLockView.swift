import LocalAuthentication
import SwiftUI

struct PinLockView: View {
    @Environment(AppState.self) private var state
    @State private var entered = ""
    @State private var errorMessage: String?
    @State private var showForgotSheet = false
    @State private var recoveryInput = ""
    @State private var recoveryError: String?
    @State private var shakeTrigger = 0

    private let rows = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"],
        ["bio", "0", "back"]
    ]

    var body: some View {
        let s = state.strings
        let accent = state.palette.accent

        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(accent.opacity(0.14))
                    .frame(width: 72, height: 72)
                Image(systemName: "lock.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(accent)
            }

            Text(s.unlockTitle)
                .font(.title2.bold())

            HStack(spacing: 18) {
                ForEach(0..<4, id: \.self) { index in
                    Circle()
                        .fill(index < entered.count ? accent : Color.clear)
                        .overlay(
                            Circle().stroke(
                                index < entered.count ? accent : Color.secondary.opacity(0.4),
                                lineWidth: 2
                            )
                        )
                        .frame(width: 15, height: 15)
                        .animation(.snappy(duration: 0.16), value: entered.count)
                }
            }
            .sensoryFeedback(.error, trigger: shakeTrigger)

            Text(errorMessage ?? " ")
                .font(.footnote)
                .foregroundStyle(.red)
                .frame(height: 18)

            VStack(spacing: 14) {
                ForEach(rows, id: \.self) { row in
                    HStack(spacing: 26) {
                        ForEach(row, id: \.self) { key in
                            keypadButton(key, accent: accent)
                        }
                    }
                }
            }
            .padding(.top, 8)

            Button(s.forgotPin) {
                recoveryInput = ""
                recoveryError = nil
                showForgotSheet = true
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(accent)
            .padding(.top, 6)

            Spacer()
        }
        .padding(.horizontal, 28)
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .task {
            if BiometricService.isAvailable {
                await triggerBiometric()
            }
        }
        .sheet(isPresented: $showForgotSheet) {
            NavigationStack {
                Form {
                    Section {
                        Text(
                            state.recoveryQuestion.isEmpty
                                ? s.t("Kurtarma sorusu ayarlanmamış. Kilidi sıfırlayabilirsin.",
                                      "No recovery question was set. You can reset the lock.")
                                : state.recoveryQuestion
                        )
                        .font(.headline)

                        if !state.recoveryQuestion.isEmpty {
                            TextField(s.recoveryAnswerPlaceholder, text: $recoveryInput)
                                .textInputAutocapitalization(.never)
                        }

                        if let recoveryError {
                            Text(recoveryError)
                                .font(.footnote)
                                .foregroundStyle(.red)
                        }
                    }
                }
                .navigationTitle(s.forgotPin)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(s.cancel) { showForgotSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(s.t("Sıfırla", "Reset")) {
                            if state.verifyRecovery(recoveryInput) {
                                state.resetPin()
                                showForgotSheet = false
                            } else {
                                recoveryError = s.wrongRecovery
                            }
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }

    @ViewBuilder
    private func keypadButton(_ key: String, accent: Color) -> some View {
        if key == "bio" {
            if BiometricService.isAvailable {
                Button {
                    Task { await triggerBiometric() }
                } label: {
                    Image(systemName: BiometricService.biometryType == .faceID ? "faceid" : "touchid")
                        .font(.system(size: 26))
                        .foregroundStyle(accent)
                        .frame(width: 74, height: 74)
                }
            } else {
                Color.clear.frame(width: 74, height: 74)
            }
        } else if key == "back" {
            Button {
                if !entered.isEmpty { entered.removeLast() }
            } label: {
                Image(systemName: "delete.left")
                    .font(.system(size: 22))
                    .foregroundStyle(.primary)
                    .frame(width: 74, height: 74)
            }
        } else {
            Button {
                handleDigit(key)
            } label: {
                Text(key)
                    .font(.system(size: 26, weight: .medium, design: .rounded))
                    .foregroundStyle(.primary)
                    .frame(width: 74, height: 74)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private func handleDigit(_ digit: String) {
        guard entered.count < 4 else { return }
        entered.append(digit)
        errorMessage = nil

        if entered.count == 4 {
            if state.verifyPin(entered) {
                state.markUnlocked()
            } else {
                entered = ""
                errorMessage = state.strings.wrongPin
                shakeTrigger += 1
            }
        }
    }

    private func triggerBiometric() async {
        let ok = await BiometricService.authenticate(reason: state.strings.unlockTitle)
        if ok {
            await MainActor.run { state.markUnlocked() }
        }
    }
}
