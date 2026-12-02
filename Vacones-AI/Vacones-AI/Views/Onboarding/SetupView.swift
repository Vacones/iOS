//
//  SetupView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI

/// "Configura tu rancho" Se ve cuando la cuenta
/// no tiene rancho, o desde Mi rancho para agregar otro (`canCancel`).
struct SetupView: View {
    private typealias CT = ColorTokens

    var userEmail: String
    var canCancel = false
    /// Rancho creado y, si el usuario lo eligió, la vaca para analizar ahora.
    var onFinish: (_ ranch: Ranch?, _ analyze: Cow?) -> Void
    var onCancel: () -> Void = {}
    var onLogout: () -> Void = {}
    /// Se llama al aceptar una invitación desde "Unirme a un rancho".
    var onJoined: (_ ranchId: String) -> Void = { _ in }

    @State private var viewModel = SetupViewModel()
    @State private var isShowingInvitations = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                if showsProgress {
                    progress.padding(.bottom, 20)
                }
                switch viewModel.step {
                case .choose:      chooseStep
                case .createRanch: createRanchStep
                case .join:        joinStep
                case .corral:      corralStep
                case .cow:         cowStep
                case .done:        doneStep
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(CT.background.ignoresSafeArea())
        .fullScreenCover(isPresented: $isShowingInvitations) {
            InvitationsView(onBack: { isShowingInvitations = false },
                            onAccepted: { ranchId in
                                isShowingInvitations = false
                                onJoined(ranchId)
                            })
        }
    }

    // MARK: Encabezado

    private var header: some View {
        HStack(spacing: 10) {
            if [.createRanch, .join].contains(viewModel.step) || (viewModel.step == .choose && canCancel) {
                Button {
                    if !viewModel.back() { onCancel() }
                } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(CT.textHeading)
                        .frame(width: 26, height: 26)
                }
                .buttonStyle(.plain)
                .disabled(viewModel.working)
                .accessibilityLabel("Regresar")
            }
            Text("VACONES AI")
                .font(.system(size: 15, weight: .black))
                .foregroundStyle(CT.textHeading)
            Spacer()
            if viewModel.step == .choose && !canCancel {
                Button("Cerrar sesión", action: onLogout)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(CT.textMuted)
            }
        }
        .frame(minHeight: 40)
        .padding(.bottom, 18)
    }

    private var showsProgress: Bool {
        switch viewModel.step {
        case .createRanch, .corral, .cow, .done: true
        default: false
        }
    }

    private var progress: some View {
        let current: Int = switch viewModel.step {
        case .createRanch: 0
        case .corral: 1
        case .cow: 2
        default: 3
        }
        return HStack(spacing: 0) {
            ForEach(Array(["Rancho", "Corral", "Vaca"].enumerated()), id: \.offset) { index, label in
                let done = index < current
                let active = index == current
                ZStack {
                    Circle().fill(done || active ? CT.actionPrimary : CT.borderDefault)
                    Text(done ? "✓" : "\(index + 1)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(done || active ? .white : CT.textMuted)
                }
                .frame(width: 26, height: 26)
                Text(label)
                    .font(.system(size: 12, weight: active ? .bold : .regular))
                    .foregroundStyle(active ? CT.textHeading : CT.textMuted)
                    .padding(.horizontal, 6)
                if index < 2 {
                    Rectangle()
                        .fill(done ? CT.actionPrimary : CT.borderDefault)
                        .frame(height: 2)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func stepHeader(_ systemImage: String, _ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            PageIcon(name: systemImage, size: 32)
                .foregroundStyle(CT.actionPrimary)
                .frame(width: 64, height: 64)
                .background(CT.surfaceBrand, in: Circle())
            Text(title)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(CT.textHeading)
                .padding(.top, 14)
            Text(subtitle)
                .font(.system(size: 13))
                .foregroundStyle(CT.textMuted)
                .lineSpacing(3)
                .padding(.top, 6)
        }
        .padding(.bottom, 18)
    }

    private func setupCard<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) { content() }
            .cardStyle(padding: 16, cornerRadius: 16)
    }

    @ViewBuilder private var errorText: some View {
        if let error = viewModel.errorMessage {
            Text(error)
                .font(.system(size: 12))
                .foregroundStyle(ColorPrimitives.errorRed)
                .padding(.top, 10)
        }
    }

    private func skipButton(to step: SetupViewModel.Step) -> some View {
        Button("Omitir por ahora") { viewModel.go(to: step) }
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(CT.textMuted)
            .disabled(viewModel.working)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
    }

    // MARK: Pasos

    private var chooseStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            stepHeader("asset:CaetecTractor", canCancel ? "Agregar otro rancho" : "Configura tu rancho",
                       "Tus vacas, corrales y análisis se guardan dentro de un rancho. Elige cómo quieres empezar.")
            ChoiceCard(icon: "asset:CaetecTractor", title: "Crear un rancho",
                       message: "Soy dueño o encargado y voy a registrar el rancho, sus corrales y sus vacas.") {
                viewModel.go(to: .createRanch)
            }
            ChoiceCard(icon: "person.2.badge.plus", title: "Unirme a un rancho",
                       message: "Alguien de mi equipo puede invitarme con el correo de mi cuenta.") {
                viewModel.go(to: .join)
            }
        }
    }

    private var createRanchStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            stepHeader("asset:CaetecTractor", "¿Cómo se llama tu rancho?",
                       "Quedarás como dueño. Después podrás invitar a tu equipo desde Ajustes.")
            setupCard {
                FormTextField(label: "Nombre del rancho", prompt: "Ej. Rancho El Roble", text: $viewModel.ranchName)
                    .textInputAutocapitalization(.words)
                    .disabled(viewModel.working)
                errorText
                Button(viewModel.working ? "Creando…" : "Crear rancho") {
                    Task { await viewModel.createRanch() }
                }
                .buttonStyle(PrimaryButtonStyle(height: 50))
                .disabled(viewModel.working || Validation.trimmed(viewModel.ranchName).isEmpty)
                .padding(.top, 14)
            }
        }
    }

    private var joinStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            stepHeader("person.2.badge.plus", "Únete a tu equipo",
                       "Pide al propietario o encargado que te invite con el correo de tu cuenta.")
            setupCard {
                Text("Tu correo")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(CT.textHeading)
                Text("Comparte este correo con tu equipo:")
                    .font(.system(size: 12))
                    .foregroundStyle(CT.textMuted)
                    .padding(.top, 6)
                Text(userEmail)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(CT.textHeading)
                    .textSelection(.enabled)
                    .padding(.vertical, 6)
                Button("Ver mis invitaciones") { isShowingInvitations = true }
                    .buttonStyle(.vaconesOutlined)
                    .padding(.top, 10)
            }
        }
    }

    private var corralStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            stepHeader("square.grid.2x2", "Crea tu primer corral",
                       "Los corrales te ayudan a encontrar a cada vaca y a filtrar tu ganado. Puedes agregar más después.")
            setupCard {
                FormTextField(label: "Nombre del corral", prompt: "Ej. Corral 1 o Vacas en ordeña",
                              text: $viewModel.corralName)
                    .disabled(viewModel.working)
                errorText
                Button(viewModel.working ? "Guardando…" : "Crear corral") {
                    Task { await viewModel.createCorral() }
                }
                .buttonStyle(PrimaryButtonStyle(height: 50))
                .disabled(viewModel.working || Validation.trimmed(viewModel.corralName).isEmpty)
                .padding(.top, 14)
                skipButton(to: .cow)
            }
        }
    }

    private var cowStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            stepHeader("pawprint", "Registra tu primera vaca",
                       "Con el arete identificas a la vaca en cada análisis. Los demás datos se pueden llenar después en su ficha.")
            setupCard {
                FormTextField(label: "Arete o número *", prompt: "Ej. MX-104", text: $viewModel.cowEarTag)
                    .textInputAutocapitalization(.characters)
                    .disabled(viewModel.working)
                FormTextField(label: "Nombre (opcional)", prompt: "Ej. Margarita", text: $viewModel.cowName)
                    .textInputAutocapitalization(.words)
                    .disabled(viewModel.working)
                    .padding(.top, 10)
                if let corral = viewModel.corral {
                    Text("Quedará en \(corral.name).")
                        .font(.system(size: 12))
                        .foregroundStyle(CT.textMuted)
                        .padding(.top, 8)
                }
                errorText
                Button(viewModel.working ? "Guardando…" : "Registrar vaca") {
                    Task { await viewModel.createCow() }
                }
                .buttonStyle(PrimaryButtonStyle(height: 50))
                .disabled(viewModel.working || Validation.trimmed(viewModel.cowEarTag).isEmpty)
                .padding(.top, 14)
                skipButton(to: .done)
            }
        }
    }

    private var doneStep: some View {
        VStack(spacing: 0) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 64))
                .foregroundStyle(CT.actionPrimary)
            Text("Tu rancho está listo")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(CT.textHeading)
                .padding(.top, 12)
            Text("Así quedó tu configuración:")
                .font(.system(size: 13))
                .foregroundStyle(CT.textMuted)
                .padding(.top, 6)

            setupCard {
                summaryRow("Rancho", viewModel.ranch?.name)
                summaryRow("Corral", viewModel.corral?.name)
                summaryRow("Vaca", viewModel.cow?.displayName)
            }
            .padding(.top, 18)

            Group {
                if let cow = viewModel.cow {
                    Button("Analizar a \(cow.displayName) ahora") { onFinish(viewModel.ranch, cow) }
                        .buttonStyle(PrimaryButtonStyle(height: 50))
                    Button("Ir al inicio") { onFinish(viewModel.ranch, nil) }
                        .buttonStyle(.vaconesOutlined)
                        .padding(.top, 8)
                } else {
                    Button("Ir al inicio") { onFinish(viewModel.ranch, nil) }
                        .buttonStyle(PrimaryButtonStyle(height: 50))
                }
            }
            .padding(.top, 18)
        }
        .frame(maxWidth: .infinity)
    }

    private func summaryRow(_ label: String, _ value: String?) -> some View {
        HStack(spacing: 10) {
            Text(value != nil ? "✓" : "○")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(value != nil ? CT.actionPrimary : CT.textMuted)
                .frame(width: 16)
            Text(label)
                .font(.system(size: 13))
                .foregroundStyle(CT.textMuted)
                .frame(width: 60, alignment: .leading)
            Text(value ?? "Lo puedes agregar después")
                .font(.system(size: 13, weight: value != nil ? .semibold : .regular))
                .foregroundStyle(value != nil ? CT.textHeading : CT.textMuted)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
    }
}

/// Tarjeta de opción grande con ícono verde ("Crear un rancho", "Unirme a un rancho").
struct ChoiceCard: View {
    private typealias CT = ColorTokens

    var icon: String
    var title: String
    var message: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                PageIcon(name: icon, size: 26)
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(CT.actionPrimary, in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                    Text(message)
                        .font(.system(size: 12))
                        .foregroundStyle(CT.textMuted)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .cardStyle(padding: 16, cornerRadius: 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SetupView(userEmail: "carlos@rancho.mx", onFinish: { _, _ in })
}
