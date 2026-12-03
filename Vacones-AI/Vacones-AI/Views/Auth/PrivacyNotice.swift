//
//  PrivacyNotice.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI

/// Aviso de privacidad integral de Vacones. Se acepta al crear la cuenta.
enum PrivacyNotice {
    static let title = "Aviso de privacidad integral — Vacones"
    static let lastUpdated = "Última actualización: 1 de diciembre de 2026"

    static let text = """
    1. Responsable

    El responsable del tratamiento de sus datos personales es el equipo de desarrollo de la aplicación Vacones, integrado por las siguientes personas físicas: Jacob Espejel Guiza, Sebastián Osorio Arteaga, Ximena Pérez Escalante, Aron Cortez Villafuerte y José Eduardo Pérez Abundiz. Lo representa Sebastián Osorio Arteaga. El proyecto es académico y se desarrolla en el Tecnológico de Monterrey, Campus Querétaro.

    - Domicilio para oír y recibir notificaciones: Epigmenio González 500, San Pablo, 76130 Santiago de Querétaro, Qro
    - Correo de contacto para privacidad: sebastian.oso03@gmail.com

    2. Datos personales que tratamos

    - Datos de identificación y contacto: nombre completo y correo electrónico.
    - Datos de autenticación: contraseña, que se guarda cifrada de forma irreversible, de modo que nadie, ni siquiera el equipo, puede conocerla.
    - Datos de uso de la cuenta:
      - Ranchos a los que pertenece y su rol (propietario, encargado, trabajador u observador);
      - Invitaciones enviadas y recibidas;
      - Fecha y hora de los análisis que realiza o confirma;
      - Si las fotos se tomaron con la cámara o se eligieron de la galería;
      - Notas que escriba.
    - Datos técnicos: Dirección IP.

    No tratamos datos personales sensibles.

    La aplicación también trata información que no es personal: los datos de las vacas (arete, nombre, raza, fecha de nacimiento, peso, corral y lactancias), las fotografías de las vacas y el BCS estimado.

    Le pedimos que no fotografíe a personas y que no escriba datos personales en las notas.

    3. Finalidades

    Finalidades necesarias para prestar el servicio:

    1. Crear y administrar su cuenta, e iniciar sesión.
    2. Asociarlo a los ranchos a los que pertenece y gestionar las invitaciones.
    3. Recibir las fotografías de las vacas, estimar su condición corporal (BCS) y guardar el historial de cada vaca, indicando quién realizó y confirmó cada análisis.
    4. Mantener la seguridad del servicio: limitar intentos de acceso, detectar fallas y atender incidentes.
    5. Atender sus solicitudes de derechos ARCO.

    Finalidades secundarias, que no son necesarias para el servicio:

    6. Usar las fotografías de las vacas y los BCS guardados para evaluar, mejorar y volver a entrenar el modelo de estimación.
    7. Elaborar estadísticas y reportes académicos sin datos que lo identifiquen.

    Si no desea que sus datos se usen para las finalidades 6 y 7, escriba a sebastian.oso03@gmail.com con el asunto «Negativa de finalidades secundarias». Su negativa no afecta el uso de la aplicación.

    4. Con quién compartimos sus datos

    - Otros usuarios de su rancho: pueden ver su nombre, su correo y su rol.
    - Proveedores de infraestructura: sus datos se alojan con proveedores que los tratan solo por nuestra cuenta y siguiendo nuestras instrucciones:
      - Railway Corporation: servidor de la aplicación (Virginia), base de datos (California) y almacenamiento de fotografías (Virginia), en Estados Unidos;
      - Amazon Web Services: procesamiento de las fotografías con el modelo, en Estados Unidos (Virginia).

      Por eso, sus datos se almacenan y procesan fuera de México.
    - Sin otras transferencias: no vendemos ni transferimos sus datos a terceros para sus propios fines. Solo los compartiríamos si lo exige una autoridad competente.
    - Datos de vacas no identificables: las fotografías y los BCS sin datos de usuarios pueden compartirse con el CAETEC, con los profesores del curso y Socioformador de la UAQ para fines académicos.

    5. Cuánto tiempo conservamos sus datos

    - Datos de su cuenta (nombre, correo, contraseña, ranchos, rol e invitaciones): mientras su cuenta esté activa. Si solicita su cancelación, se bloquean y se eliminan o anonimizan en un máximo de 90 días.
    - Registro de quién hizo cada análisis y notas: mientras su cuenta esté activa. Al cancelarla, los análisis se conservan en el historial del rancho sin vincularse a usted.
    - Fotografías de las vacas y BCS: se conservan como historial de cada vaca mientras el rancho use la aplicación. Para mejorar y volver a entrenar el modelo, se usan sin ningún dato que lo identifique. Las fotografías en las que aparezcan personas se eliminan o se recortan antes de usarlas.
    - Registros técnicos del servidor: durante el tiempo que los conserve el proveedor de infraestructura.
    - Al terminar el proyecto académico (junio de 2027): si la aplicación deja de operar, eliminaremos o anonimizaremos los datos de las cuentas en un máximo de 90 días. Si sigue operando, por ejemplo al publicarse en tiendas de aplicaciones, actualizaremos este aviso y se lo notificaremos en la aplicación.

    6. Derechos ARCO y revocación del consentimiento

    Usted puede acceder a sus datos, rectificarlos, cancelarlos u oponerse a su tratamiento. También puede revocar su consentimiento y limitar el uso de sus datos.

    - Desde la aplicación: puede consultar y corregir su nombre y correo, y cambiar su contraseña.
    - Por correo, para todo lo demás (incluida la eliminación de su cuenta): escriba a sebastian.oso03@gmail.com con:
      - Su nombre y el correo de su cuenta;
      - El derecho que desea ejercer y una descripción clara de lo que solicita;
      - Cualquier documento que ayude a localizar sus datos.

    Para proteger su cuenta, la solicitud debe enviarse desde el correo registrado. Le responderemos en un máximo de 20 días hábiles y, si procede, la haremos efectiva dentro de los 15 días hábiles siguientes.

    Al cancelar su cuenta, se eliminan o anonimizan su nombre, su correo y su contraseña. Los análisis y BCS de las vacas pueden conservarse en el historial del rancho sin vincularse a usted.

    7. Medidas de seguridad

    Usamos las siguientes medidas:

    - Conexiones cifradas (HTTPS);
    - Contraseñas guardadas con un algoritmo de cifrado irreversible (Argon2id);
    - Sesiones que vencen a las 8 horas, guardadas cifradas en su teléfono;
    - Almacenamiento privado de fotografías;
    - Control de acceso por rancho y por rol;
    - Límite de intentos de inicio de sesión.

    La aplicación solo solicita acceso a la cámara y a las fotos que usted elija. No solicita su ubicación ni sus contactos.

    8. Tecnologías de rastreo

    La aplicación no usa cookies de marketing, publicidad ni herramientas de analítica o de rastreo.

    9. Cambios al aviso

    Cualquier cambio a este aviso se publicará en la aplicación, con la fecha de actualización.

    10. Autoridad

    Si considera que se vulneró su derecho a la protección de datos, puede acudir a la Secretaría Anticorrupción y Buen Gobierno, la autoridad en la materia.

    Consentimiento

    Al crear su cuenta, usted acepta el tratamiento de sus datos en los términos de este aviso.
    """
}

/// Hoja con el aviso de privacidad completo.
struct PrivacyNoticeView: View {
    private typealias CT = ColorTokens

    /// Si se da, muestra el botón "Acepto" al final.
    var onAccept: (() -> Void)? = nil

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text(PrivacyNotice.title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                    Text(PrivacyNotice.lastUpdated)
                        .font(.system(size: 12))
                        .foregroundStyle(CT.textMuted)
                        .padding(.bottom, 8)
                    ForEach(Array(blocks.enumerated()), id: \.offset) { _, line in
                        lineView(line)
                    }
                    if let onAccept {
                        Button("Acepto el aviso de privacidad") {
                            onAccept()
                            dismiss()
                        }
                        .buttonStyle(.vaconesPrimary)
                        .padding(.top, 16)
                    }
                }
                .textSelection(.enabled)
                .padding(20)
            }
            .background(CT.background.ignoresSafeArea())
            .navigationTitle("Aviso de privacidad")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Cerrar") { dismiss() }
                        .foregroundStyle(CT.actionPrimary)
                }
            }
        }
    }

    private var blocks: [String] {
        PrivacyNotice.text.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    /// Los títulos de sección ("3. Finalidades", "Consentimiento") van en negritas.
    private func isHeading(_ line: String) -> Bool {
        if line == "Consentimiento" { return true }
        guard let match = line.firstMatch(of: /^\d+\. (.+)$/) else { return false }
        let rest = match.1
        return !rest.hasSuffix(".") && rest.count < 50
    }

    @ViewBuilder private func lineView(_ line: String) -> some View {
        let indent = line.prefix(while: { $0 == " " }).count
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if isHeading(trimmed) {
            Text(trimmed)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(CT.textHeading)
                .padding(.top, 10)
        } else if trimmed.hasPrefix("- ") {
            HStack(alignment: .top, spacing: 6) {
                Text(indent > 0 ? "◦" : "•")
                Text(String(trimmed.dropFirst(2)))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.system(size: 14))
            .foregroundStyle(CT.textHeading)
            .padding(.leading, indent > 0 ? 18 : 0)
        } else {
            Text(trimmed)
                .font(.system(size: 14))
                .foregroundStyle(CT.textHeading)
                .padding(.leading, indent > 0 ? 18 : 0)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    PrivacyNoticeView(onAccept: {})
}
