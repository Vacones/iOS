//
//  AuthTemplate.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

/// Logo, "VACONES AI" y el lema, como `BrandHeader` de Android.
struct BrandHeader: View {
    private typealias CT = ColorTokens

    var body: some View {
        VStack(spacing: 0) {
            Image("VaconesFigmaLogo")
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: 70, height: 70)
                .accessibilityLabel("Logo de Vacones")
            Text("VACONES AI")
                .font(.system(size: 27, weight: .heavy))
                .foregroundStyle(CT.textBrandStrong)
                .padding(.top, 16)
            Text("Plataforma Inteligente de Condición Corporal Bovina")
                .font(.system(size: 13))
                .foregroundStyle(CT.textMuted)
                .multilineTextAlignment(.center)
                .padding(.top, 7)
        }
    }
}

/// Plantilla de Iniciar Sesión: encabezado de marca, tarjeta blanca con el formulario
/// y un pie con el enlace a crear cuenta (igual que `LoginScreen` de Android).
struct AuthTemplate<Form: View, Footer: View>: View {
    private typealias CT = ColorTokens

    @ViewBuilder var form: () -> Form
    @ViewBuilder var footer: () -> Footer

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 0) {
                    BrandHeader()
                    VStack(alignment: .leading, spacing: 0) {
                        form()
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(CT.surface, in: RoundedRectangle(cornerRadius: 22))
                    .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(CT.borderDefault, lineWidth: 1))
                    .padding(.top, 30)
                    footer()
                        .padding(.top, 25)
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 36)
                .frame(minHeight: geo.size.height)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(CT.background.ignoresSafeArea())
    }
}

#Preview {
    AuthTemplate {
        FormTextField(label: "Correo Electrónico", prompt: "veterinario@rancho.com", text: .constant(""))
        Button("Iniciar Sesión") {}.buttonStyle(.vaconesLogin)
    } footer: {
        Text("¿No tienes cuenta?")
    }
}
