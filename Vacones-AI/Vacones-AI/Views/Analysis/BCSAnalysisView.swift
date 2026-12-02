//
//  BCSAnalysisView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import PhotosUI
import SwiftUI

/// Analizar:  elegir la vaca,
/// cámara en vivo o galería, tres fotos, análisis con IA, resultado y guardar en la ficha.
struct BCSAnalysisView: View {
    private typealias CT = ColorTokens

    @Environment(MainNavigator.self) private var navigator
    @Environment(AppSession.self) private var session
    @State private var viewModel: BCSAnalysisViewModel
    @State private var camera = LiveCameraController()
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var isPickingPhotos = false
    @State private var isCreatingCow = false
    @State private var isShowingGuide = false
    @AppStorage("captureGuideSeen") private var captureGuideSeen = false

    init(ranch: Ranch, cow: Cow? = nil) {
        _viewModel = State(initialValue: BCSAnalysisViewModel(ranch: ranch, cow: cow))
    }

    var body: some View {
        VStack(spacing: 0) {
            BackTitleBar(title: viewModel.prediction == nil ? "Escanear Vaca" : "Diagnóstico Corporal IA",
                         subtitle: "CAETEC" + (viewModel.selectedCow?.corralName.map { " • \($0)" } ?? ""),
                         height: 57, onBack: navigator.goHome)
            if case .analyzing = viewModel.phase {
                AnalysisProgressView(cowName: viewModel.selectedCow?.displayName ?? "Tu vaca")
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            Color.clear.frame(height: 0).id("top")
                            if let response = viewModel.prediction {
                                resultContent(response)
                            } else {
                                captureContent
                            }
                        }
                        .padding(.top, 12)
                        .padding(.bottom, 20)
                    }
                    .onChange(of: viewModel.prediction?.analysis.id) { _, _ in proxy.scrollTo("top") }
                }
            }
        }
        .background(CT.backgroundCool.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task { await viewModel.loadCows() }
        .onAppear {
            takePendingCow()
            if !captureGuideSeen { isShowingGuide = true }
            if navigator.selection == .analyze && viewModel.source == .camera { camera.start() }
        }
        .onChange(of: navigator.pendingScanCow) { _, _ in takePendingCow() }
        .onChange(of: navigator.selection) { _, tab in
            if tab == .analyze && viewModel.source == .camera { camera.start() } else { camera.stop() }
        }
        .onChange(of: viewModel.source) { _, source in
            if source == .camera { camera.start() } else { camera.stop() }
        }
        .onDisappear { camera.stop() }
        .photosPicker(isPresented: $isPickingPhotos, selection: $pickerItems,
                      maxSelectionCount: max(1, viewModel.remainingPhotos), matching: .images)
        .onChange(of: pickerItems) { _, items in Task { await importPhotos(items) } }
        .sheet(isPresented: $isCreatingCow) {
            CowFormSheet(corrals: viewModel.corrals, isSaving: viewModel.isCreatingCow,
                         errorMessage: viewModel.cowFormError,
                         onSave: { form in await viewModel.createCow(form) },
                         onCreateCorral: { name in await viewModel.createCorral(named: name) })
        }
        .alert("Guía de captura", isPresented: $isShowingGuide) {
            Button("Entendido") { captureGuideSeen = true }
        } message: {
            Text(CaptureGuide.text)
        }
        .alert("Análisis guardado", isPresented: $viewModel.showsSaveConfirmation) {
            Button("Entendido") {}
        } message: {
            Text("El resultado se guardó correctamente en la ficha de \(viewModel.selectedCow?.displayName ?? "la vaca"). Puedes consultarlo en Mi Ganado o en Historial.")
        }
    }

    private func takePendingCow() {
        guard let cow = navigator.pendingScanCow else { return }
        navigator.pendingScanCow = nil
        viewModel.prepare(for: cow)
    }

    // MARK: Captura

    @ViewBuilder private var captureContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            if session.ranches.count > 1 {
                Menu {
                    ForEach(session.ranches) { ranch in
                        Button(ranch.name) { session.select(ranch.id) }
                    }
                } label: {
                    Text("Rancho: \(viewModel.ranch.name) ▾")
                        .font(.system(size: 12))
                        .foregroundStyle(CT.actionPrimary)
                        .padding(.vertical, 7)
                }
            }
            cowSelector
            sourceTabs.padding(.top, 10)
            preview.padding(.top, 11)
            controls.padding(.top, 11)
            PhotoReviewStrip(photos: viewModel.photos, isEnabled: !viewModel.isBusy) { index in
                viewModel.removePhoto(at: index)
            }
            .padding(.top, 11)
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.system(size: 12))
                    .foregroundStyle(ColorPrimitives.errorRed)
                    .padding(.top, 9)
            }
            Text(viewModel.missingRequirement ?? "Todo listo para analizar.")
                .font(.system(size: 11))
                .foregroundStyle(viewModel.missingRequirement == nil ? CT.actionPrimary : CT.textMuted)
                .padding(.top, 9)
                .padding(.bottom, 8)
            Button("Analizar condición corporal") {
                Task { await viewModel.analyze() }
            }
            .buttonStyle(PrimaryButtonStyle(height: 40, cornerRadius: 20, font: .system(size: 14, weight: .medium)))
            .disabled(viewModel.isBusy)
            RecommendationsCard { isShowingGuide = true }
                .padding(.top, 14)
        }
        .padding(.horizontal, 12)
    }

    private var cowSelector: some View {
        HStack(spacing: 0) {
            Image(systemName: "tag")
                .font(.system(size: 18))
                .foregroundStyle(CT.actionPrimary)
            Menu {
                ForEach(viewModel.cows) { cow in
                    Button("\(cow.displayName) · \(cow.earTag)") { viewModel.selectedCowId = cow.id }
                }
            } label: {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Asignar a vaca:")
                        .font(.system(size: 10))
                        .foregroundStyle(CT.textMuted)
                    Text(viewModel.selectedCow.map { "\($0.displayName) #\($0.earTag)" }
                         ?? (viewModel.cows.isEmpty
                             ? (viewModel.isLoadingCows ? "Cargando vacas…" : "No hay vacas activas")
                             : "Seleccionar vaca ▾"))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(CT.textHeading)
                        .lineLimit(1)
                }
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .disabled(viewModel.cows.isEmpty || viewModel.isBusy)
            Button("+ Nuevo") { isCreatingCow = true }
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(CT.actionPrimary)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(Color(hex: 0xEAF5EC), in: Capsule())
                .disabled(viewModel.isBusy)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(CT.surface, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(CT.borderDefault, lineWidth: 1))
    }

    private var sourceTabs: some View {
        HStack(spacing: 0) {
            sourceTab("▣ Cámara en vivo", .camera) { viewModel.source = .camera }
            sourceTab("▧ Subir de galería", .gallery) {
                viewModel.source = .gallery
                isPickingPhotos = true
            }
        }
        .padding(3)
        .background(Color(hex: 0xE7ECF4), in: Capsule())
    }

    private func sourceTab(_ label: String, _ source: CaptureSource, action: @escaping () -> Void) -> some View {
        let selected = viewModel.source == source
        return Button(action: action) {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(selected ? .white : Color(hex: 0x48524A))
                .frame(maxWidth: .infinity)
                .frame(height: 30)
                .background(selected ? CT.actionPrimary : .clear, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var preview: some View {
        ZStack {
            Color(hex: 0x14241C)
            if viewModel.source == .gallery {
                if let last = viewModel.photos.last {
                    Image(uiImage: last).resizable().scaledToFill()
                    CameraGuidesOverlay()
                    CameraOverlayLabel(text: "Vista previa · \(viewModel.photos.count) de 3", fontSize: 11)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.top, 12)
                } else {
                    VStack(spacing: 0) {
                        Image(systemName: "photo.on.rectangle")
                            .font(.system(size: 34))
                            .foregroundStyle(Color(hex: 0x9AF4B9))
                        Text("Elige tres fotos de la misma vaca")
                            .font(.system(size: 14))
                            .foregroundStyle(.white)
                            .padding(16)
                    }
                }
            } else if camera.permission != .granted {
                Button(camera.permission == .denied ? "Permite la cámara en Ajustes" : "Permitir cámara") {
                    if camera.permission == .denied {
                        if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                    } else {
                        Task { await camera.requestPermission() }
                    }
                }
                .font(.system(size: 14))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(CT.actionPrimary, in: RoundedRectangle(cornerRadius: 8))
            } else if !camera.isAvailable {
                Text("La cámara no está disponible en este dispositivo. Usa Subir de galería.")
                    .font(.system(size: 13))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(24)
            } else {
                LiveCameraPreview(session: camera.session)
                CameraGuidesOverlay()
                VStack {
                    CameraOverlayLabel(text: "Cámara en vivo")
                    Spacer()
                    CameraOverlayLabel(text: "Grupa visible")
                }
                .padding(.vertical, 12)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 430)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color(hex: 0x244D2D), lineWidth: 2))
    }

    private var controls: some View {
        let enabled = !viewModel.isBusy
        return HStack {
            Button {
                viewModel.source = .gallery
                isPickingPhotos = true
            } label: {
                VStack(spacing: 2) {
                    Image(systemName: "photo.on.rectangle").font(.system(size: 20)).foregroundStyle(CT.actionPrimary)
                    Text("Galería").font(.system(size: 10)).foregroundStyle(CT.textHeading)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.plain)
            .disabled(!enabled)
            .accessibilityLabel("Elegir fotos de galería")

            Button(action: shutter) {
                Image(systemName: viewModel.source == .gallery ? "photo.on.rectangle" : "camera.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(.white)
                    .frame(width: 62, height: 62)
                    .background(CT.actionPrimary, in: Circle())
                    .overlay(Circle().strokeBorder(CT.focusRing, lineWidth: 4))
            }
            .buttonStyle(.plain)
            .disabled(!enabled || camera.isTakingPhoto || viewModel.remainingPhotos == 0)
            .accessibilityLabel(viewModel.source == .gallery ? "Elegir fotos" : "Capturar foto")

            Button { camera.switchLens() } label: {
                VStack(spacing: 2) {
                    Image(systemName: "arrow.triangle.2.circlepath.camera").font(.system(size: 20))
                        .foregroundStyle(CT.actionPrimary)
                    Text("Lente").font(.system(size: 10)).foregroundStyle(CT.textHeading)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.plain)
            .disabled(!enabled || viewModel.source != .camera)
            .accessibilityLabel("Cambiar lente")
        }
        .padding(.horizontal, 14)
        .frame(height: 78)
        .background(CT.surface, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(CT.borderDefault, lineWidth: 1))
    }

    private func shutter() {
        if viewModel.source == .gallery {
            isPickingPhotos = true
        } else if camera.permission != .granted {
            Task { await camera.requestPermission() }
        } else if !camera.isAvailable {
            viewModel.showError("La cámara no está disponible. Elige las fotos de la galería.")
        } else {
            camera.capture { image in
                if let image {
                    viewModel.addPhoto(image, from: .camera)
                } else {
                    viewModel.showError("No se pudo capturar la foto. Intenta de nuevo.")
                }
            }
        }
    }

    private func importPhotos(_ items: [PhotosPickerItem]) async {
        guard !items.isEmpty else { return }
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                viewModel.addPhoto(image, from: .gallery)
            }
        }
        pickerItems = []
    }

    // MARK: Resultado

    @ViewBuilder private func resultContent(_ response: PredictionResponse) -> some View {
        let bcs = response.prediction.bcs
        let thin = bcs.map { response.prediction.alertaFlaca == true || $0 <= BCSLevel.lowThreshold } ?? false
        let label = bcs == nil ? "No evaluable" : (thin ? "Posible vaca flaca"
                                                  : (bcs! >= BCSLevel.modelUpperLimit ? "Condición alta" : "En rango"))
        let color: Color = bcs == nil ? CT.textMuted : (thin ? Color(hex: 0xB64242)
                                                       : (bcs! >= BCSLevel.modelUpperLimit ? Color(hex: 0xB66528) : CT.actionPrimary))
        let warning = Color(hex: 0xB66528)
        let used = response.prediction.nFotosUsadas ?? viewModel.photos.count
        let rejected = response.prediction.fotosRechazadas?.count ?? 0

        VStack(alignment: .leading, spacing: 0) {
            if let error = viewModel.errorMessage {
                Text(error).font(.system(size: 12)).foregroundStyle(ColorPrimitives.errorRed).padding(.bottom, 8)
            }
            Text("Diagnóstico Corporal IA")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(CT.textHeading)
            Text("Resultado del análisis · \(String(response.analysis.id.prefix(8)))")
                .font(.system(size: 11))
                .foregroundStyle(CT.textMuted)

            ZStack {
                Color(hex: 0x26332B)
                if let first = viewModel.photos.first {
                    Image(uiImage: first).resizable().scaledToFill()
                } else {
                    Text("Fotografía del análisis").font(.system(size: 13)).foregroundStyle(.white)
                }
                CameraGuidesOverlay()
            }
            .frame(maxWidth: .infinity)
            .frame(height: 335)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(alignment: .topLeading) {
                Label("Fotografía analizada", systemImage: "camera")
                    .font(.system(size: 10))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Color(hex: 0x174F30, opacity: 0.8), in: Capsule())
                    .padding(11)
            }
            .padding(.top, 11)

            HStack(spacing: 7) {
                Image(systemName: "checkmark.circle")
                    .font(.system(size: 18))
                    .foregroundStyle(CT.actionPrimary)
                VStack(alignment: .leading, spacing: 1) {
                    Text(bcs == nil ? "No se obtuvo una puntuación" : "Análisis completado")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(bcs == nil ? warning : CT.actionPrimary)
                    Text("DINOv2 + Ridge · \(used) de 3 fotos utilizadas")
                        .font(.system(size: 10))
                        .foregroundStyle(CT.textMuted)
                }
                Spacer(minLength: 4)
                Text(bcs == nil ? "Revisar fotos" : (rejected == 0 ? "Procesado" : "\(rejected) omitidas"))
                    .font(.system(size: 10))
                    .foregroundStyle(bcs == nil ? warning : CT.actionPrimary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(bcs == nil ? Color(hex: 0xFFF0D8) : Color(hex: 0xDBF7E7), in: Capsule())
            }
            .padding(11)
            .background(CT.surface, in: RoundedRectangle(cornerRadius: 11))
            .overlay(RoundedRectangle(cornerRadius: 11).strokeBorder(CT.borderDefault, lineWidth: 1))
            .padding(.top, 8)

            scoreCard(bcs: bcs, label: label, color: color, thin: thin, message: response.prediction.error
                      ?? response.analysis.abstentionReason)
                .padding(.top, 10)

            CowResultCard(cow: viewModel.selectedCow, lactationDays: viewModel.lactationDays,
                          isLoadingLactation: viewModel.isLoadingLactation)
                .padding(.top, 10)

            if bcs != nil && !viewModel.isSaved {
                FormTextField(label: "Notas para la ficha (opcional)", text: $viewModel.notes, axis: .vertical)
                    .padding(.top, 10)
            }

            VStack(spacing: 8) {
                if bcs != nil {
                    Button {
                        Task { await viewModel.confirm() }
                    } label: {
                        Label(viewModel.isSaved ? "Guardado en Ficha de Ganado"
                              : (viewModel.isSaving ? "Guardando en la ficha…" : "Guardar en Ficha de Ganado"),
                              systemImage: "square.and.arrow.down")
                    }
                    .buttonStyle(PrimaryButtonStyle(height: 40, cornerRadius: 20, font: .system(size: 14, weight: .medium)))
                    .disabled(viewModel.isSaving || viewModel.isSaved)
                }
                Button {
                    viewModel.reset()
                    pickerItems = []
                } label: {
                    Label("Realizar Nuevo Análisis", systemImage: "camera")
                }
                .buttonStyle(.vaconesOutlined)
                .disabled(viewModel.isSaving)
            }
            .padding(.top, 14)
        }
        .padding(.horizontal, 13)
    }

    private func scoreCard(bcs: Double?, label: String, color: Color, thin: Bool, message: String?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Puntuación de Condición\nCorporal (BCS)")
                    .font(.system(size: 11))
                    .foregroundStyle(CT.textHeading)
                Spacer()
                Text("● \(label)")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(color.opacity(0.1), in: Capsule())
            }
            HStack(alignment: .lastTextBaseline, spacing: 0) {
                Text(bcs.map(DisplayFormat.bcs) ?? "Sin puntuación")
                    .font(.system(size: bcs == nil ? 21 : 34, weight: .bold))
                    .foregroundStyle(color)
                if bcs != nil {
                    Text(" / 5.0").font(.system(size: 15)).foregroundStyle(CT.textMuted)
                }
            }
            .padding(.top, 5)
            Text(bcs.map { "Valor probable entre \(DisplayFormat.bcs($0 - 0.25)) y \(DisplayFormat.bcs($0 + 0.25)). El modelo se equivoca en promedio 0.20 puntos." }
                 ?? (message ?? "Las fotos no permitieron calcular el BCS."))
                .font(.system(size: 11))
                .foregroundStyle(CT.textMuted)
            if thin {
                Text("Esta vaca podría estar flaca. Revisa su alimentación y confirma con el veterinario.")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color(hex: 0xB64242))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(Color(hex: 0xB64242).opacity(0.08), in: RoundedRectangle(cornerRadius: 9))
                    .padding(.top, 10)
            }
            Text("Escala de condición corporal")
                .font(.system(size: 10))
                .foregroundStyle(CT.textHeading)
                .padding(.top, 15)
            BCSScaleBar(bcs: bcs).padding(.top, 6)
            HStack(alignment: .top) {
                scaleLabel("1.0\nMuy baja")
                Spacer()
                scaleLabel("2.0\nBaja")
                Spacer()
                scaleLabel("3.0\nModerada", highlighted: true)
                Spacer()
                scaleLabel("4.0\nAlta")
                Spacer()
                scaleLabel("5.0\nMuy alta")
            }
            .padding(.top, 7)
        }
        .padding(14)
        .background(CT.surface, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(CT.borderDefault, lineWidth: 1))
    }

    private func scaleLabel(_ text: String, highlighted: Bool = false) -> some View {
        Text(text)
            .font(.system(size: 9))
            .foregroundStyle(highlighted ? CT.actionPrimary : CT.textMuted)
    }
}

/// Texto de "Guía de captura" (`CaptureGuideDialog` de Android).
enum CaptureGuide {
    static let text = """
    Para obtener un análisis claro:

    1. Selecciona la vaca correcta antes de comenzar.
    2. Encuadra la grupa completa desde atrás, sin cortar la columna, las ancas ni los isquiones.
    3. Busca luz uniforme y evita sombras, lodo u objetos que tapen al animal.
    4. Toma tres fotos nítidas de la misma vaca y después pulsa Analizar.
    """
}
