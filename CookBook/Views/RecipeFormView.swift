import SwiftUI
import SwiftData
import PhotosUI
import UniformTypeIdentifiers

struct RecipeFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @AppStorage("defaultServings") private var defaultServings = 1
    let recipe: Recipe?
    var onSaved: ((Recipe) -> Void)?

    @State private var draft: RecipeDraft
    @State private var initialDraft: RecipeDraft
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var importKind: MediaKind = .video
    @State private var showsFileImporter = false
    @State private var isImporting = false
    @State private var isLoadingPhoto = false
    @State private var errorMessage: String?
    @State private var validation: RecipeValidation?
    @State private var confirmsDiscard = false
    @State private var hasAppeared = false
    @State private var importedURLs: [URL] = []

    init(recipe: Recipe? = nil, onSaved: ((Recipe) -> Void)? = nil) {
        self.recipe = recipe
        self.onSaved = onSaved
        let draft = RecipeDraft(recipe: recipe)
        _draft = State(initialValue: draft)
        _initialDraft = State(initialValue: draft)
    }

    private var isDirty: Bool { draft != initialDraft }
    private var isBusy: Bool { isImporting || isLoadingPhoto }
    private var hasPhoto: Bool { draft.imageData != nil || !draft.imageName.isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                photoSection
                Section("Nazwa przepisu") {
                    TextField("Np. Makaron z pieczarkami", text: $draft.title)
                        .accessibilityIdentifier("recipeTitle")
                    if let validation { validationMessage(validation.title?.message) }
                    TextField("Krótki opis (opcjonalnie)", text: $draft.summary, axis: .vertical)
                        .lineLimit(2...4)
                }
                informationSection
                ingredientsSection
                stepsSection
                mediaSection

                Section {
                    if let validation, !validation.isValid {
                        Label("Uzupełnij wymagane pola", systemImage: "exclamationmark.circle")
                            .font(.subheadline).foregroundStyle(.red)
                            .accessibilityIdentifier("recipeValidationSummary")
                    }
                    Button(recipe == nil ? "Zapisz przepis" : "Zapisz zmiany", action: save)
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(isBusy)
                        .accessibilityIdentifier("saveRecipe")
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(recipe == nil ? "Dodaj przepis" : "Edytuj przepis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(recipe == nil ? "Wyczyść" : "Anuluj") {
                        if isDirty { confirmsDiscard = true } else { cancel() }
                    }
                    .disabled(isBusy)
                }
            }
            .onAppear {
                guard !hasAppeared else { return }
                hasAppeared = true
                if recipe == nil { reset() }
            }
            .interactiveDismissDisabled(isDirty || isBusy)
            .onDisappear {
                if let recipe, !isDirty && !isBusy {
                    discardImports(keeping: [recipe.video?.url, recipe.audio?.url].compactMap { $0 })
                }
            }
            .onChange(of: defaultServings) { _, _ in
                if recipe == nil && !isDirty { reset() }
            }
            .onChange(of: draft) { _, _ in
                if validation != nil { validation = draft.validate() }
            }
            .task(id: selectedPhoto) { await loadPhoto() }
            .fileImporter(
                isPresented: $showsFileImporter,
                allowedContentTypes: importKind == .video ? [.movie] : [.audio],
                allowsMultipleSelection: false,
                onCompletion: importMedia
            )
            .alert("Nie udało się wykonać operacji", isPresented: Binding(
                get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: { Text(errorMessage ?? "Spróbuj ponownie.") }
            .confirmationDialog("Odrzucić niezapisane zmiany?", isPresented: $confirmsDiscard, titleVisibility: .visible) {
                Button("Odrzuć zmiany", role: .destructive, action: cancel)
                Button("Wróć do edycji", role: .cancel) { }
            }
        }
    }

    private var photoSection: some View {
        Section {
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                HStack(spacing: 12) {
                    RecipePhoto(imageName: draft.imageName, imageData: draft.imageData)
                        .frame(width: 88, height: 88)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading, spacing: 6) {
                        if hasPhoto {
                            Label("Zmień zdjęcie potrawy", systemImage: "photo").font(.subheadline.bold())
                            Text("Dotknij, aby wybrać inne zdjęcie").font(.caption).foregroundStyle(.secondary)
                        } else {
                            Label("Dodaj zdjęcie potrawy", systemImage: "plus").font(.subheadline.bold())
                            Text("Zdjęcie pojawi się na karcie przepisu").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .disabled(isBusy)
            .listRowBackground(hasPhoto ? AppTheme.surface : AppTheme.mint)
            if isLoadingPhoto { ProgressView("Wczytywanie zdjęcia…") }
            if draft.imageData != nil || !draft.imageName.isEmpty {
                Button("Usuń zdjęcie", role: .destructive) {
                    selectedPhoto = nil
                    draft.imageData = nil
                    draft.imageName = ""
                }
                .disabled(isBusy)
            }
        }
    }

    private var informationSection: some View {
        Section("Podstawowe informacje") {
            VStack(alignment: .leading, spacing: 4) {
                LabeledContent("Czas (min)") {
                    TextField("30", text: $draft.time).keyboardType(.numberPad).multilineTextAlignment(.trailing)
                        .accessibilityLabel("Czas przygotowania w minutach")
                }
                if let validation { validationMessage(validation.preparationTimeIssue?.message) }
            }
            VStack(alignment: .leading, spacing: 4) {
                LabeledContent("Liczba porcji") {
                    TextField(String(recipe?.servings ?? defaultServings), text: $draft.servings)
                        .keyboardType(.numberPad).multilineTextAlignment(.trailing)
                        .accessibilityLabel("Liczba porcji")
                        .accessibilityIdentifier("recipeServings")
                }
                if let validation { validationMessage(validation.servingCountIssue?.message) }
            }
            Picker("Kategoria", selection: $draft.category) {
                ForEach(RecipeCategory.allCases) { Text($0.rawValue).tag($0) }
            }
            Picker("Poziom trudności", selection: $draft.difficulty) {
                ForEach(Difficulty.allCases) { Text($0.rawValue).tag($0) }
            }
            Picker("Dieta", selection: $draft.diet) {
                ForEach(Diet.allCases) { Text($0.rawValue).tag($0) }
            }
        }
    }

    private var ingredientsSection: some View {
        Section {
            ForEach($draft.ingredients) { $ingredient in
                HStack(alignment: .top, spacing: 8) {
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("Nazwa składnika", text: $ingredient.name)
                        if let validation {
                            validationMessage(validation.ingredientFields[ingredient.id]?.name?.message)
                        }
                        TextField("Ilość, np. 250 g, 1/2 szt. lub do smaku", text: $ingredient.quantity)
                            .font(.subheadline)
                        if let validation {
                            validationMessage(validation.ingredientFields[ingredient.id]?.quantity?.message)
                        }
                    }
                    Button("Usuń składnik", systemImage: "minus.circle", role: .destructive) {
                        draft.ingredients.removeAll { $0.id == ingredient.id }
                    }
                    .labelStyle(.iconOnly).buttonStyle(.borderless).frame(minWidth: 44, minHeight: 44)
                }
            }
            Button("Dodaj składnik", systemImage: "plus.circle") { draft.ingredients.append(IngredientDraft()) }
        } header: {
            Text("Składniki")
        } footer: {
            VStack(alignment: .leading, spacing: 4) {
                Text("Podaj ilości dla liczby porcji wpisanej powyżej. W szczegółach składniki są przeliczane dla wybranej liczby porcji; zapisane ilości pozostają bez zmian.")
                if let validation { validationMessage(validation.ingredientsIssue?.message) }
            }
        }
    }

    private var stepsSection: some View {
        Section {
            ForEach($draft.steps) { $step in
                HStack(alignment: .top, spacing: 8) {
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("Tytuł kroku (opcjonalnie)", text: $step.title).font(.subheadline.bold())
                        TextField("Opisz kolejny krok", text: $step.instruction, axis: .vertical).lineLimit(2...6)
                        if let validation {
                            validationMessage(validation.stepFields[step.id]?.message)
                        }
                    }
                    Button("Usuń krok", systemImage: "minus.circle", role: .destructive) {
                        draft.steps.removeAll { $0.id == step.id }
                    }
                    .labelStyle(.iconOnly).buttonStyle(.borderless).frame(minWidth: 44, minHeight: 44)
                }
            }
            Button("Dodaj krok", systemImage: "plus.circle") { draft.steps.append(StepDraft()) }
        } header: {
            Text("Przygotowanie")
        } footer: {
            if let validation { validationMessage(validation.stepsIssue?.message) }
        }
    }

    private var mediaSection: some View {
        Section("Multimedia (opcjonalne)") {
            mediaAttachmentCard(
                kind: .video,
                attachment: draft.video,
                defaultAttachment: BundledRecipeMedia.attachment(for: .video)
            )
            mediaAttachmentCard(
                kind: .audio,
                attachment: draft.audio,
                defaultAttachment: BundledRecipeMedia.attachment(for: .audio)
            )
            if isImporting { ProgressView("Wczytywanie pliku...") }
        }
    }

    private func mediaAttachmentCard(
        kind: MediaKind,
        attachment: MediaAttachment?,
        defaultAttachment: MediaAttachment?
    ) -> some View {
        let visibleAttachment = attachment
        let isBundledAttachment = attachment != nil
            && attachment?.url.standardizedFileURL == defaultAttachment?.url.standardizedFileURL
        let isUsingDefault = isBundledAttachment || isSeededMediaCopy(attachment, kind: kind)
        let statusText: String
        let statusSymbol: String
        if isUsingDefault {
            statusText = "Materiał domyślny"
            statusSymbol = "shippingbox.fill"
        } else if attachment != nil {
            statusText = "Własny plik dołączony"
            statusSymbol = "checkmark.circle.fill"
        } else {
            statusText = "Nie dodano pliku"
            statusSymbol = "minus.circle"
        }

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: kind.symbol)
                    .font(.title3)
                    .foregroundStyle(visibleAttachment == nil ? AppTheme.muted : AppTheme.green)
                    .frame(width: 44, height: 44)
                    .background(
                        visibleAttachment == nil ? AppTheme.surface : AppTheme.mint,
                        in: RoundedRectangle(cornerRadius: 12)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(kind == .video ? "Film" : "Audio")
                        .font(.subheadline.weight(.semibold))
                    Label(statusText, systemImage: statusSymbol)
                    .font(.caption)
                    .foregroundStyle(visibleAttachment == nil ? AppTheme.muted : AppTheme.green)
                }

                Spacer(minLength: 4)

                Button(attachment == nil ? "Dodaj" : "Zmień") {
                    chooseMedia(kind)
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.green)
                .disabled(isBusy)
            }

            if let visibleAttachment {
                Text(visibleAttachment.fileName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .accessibilityIdentifier(kind == .video ? "recipeVideoFileName" : "recipeAudioFileName")
                if isUsingDefault {
                    Text("Domyślny plik z pakietu aplikacji.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            if attachment != nil {
                Button("Usuń załącznik", systemImage: "trash", role: .destructive) {
                    if kind == .video {
                        draft.video = nil
                    } else {
                        draft.audio = nil
                    }
                }
                .font(.caption)
                .buttonStyle(.borderless)
                .disabled(isBusy)
            }
        }
        .padding(12)
        .background(
            visibleAttachment == nil ? AppTheme.surface : AppTheme.mint.opacity(0.45),
            in: RoundedRectangle(cornerRadius: 16)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(visibleAttachment == nil ? AppTheme.border : AppTheme.green.opacity(0.4), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(kind == .video ? "recipeVideoMedia" : "recipeAudioMedia")
    }

    private func isSeededMediaCopy(_ attachment: MediaAttachment?, kind: MediaKind) -> Bool {
        guard let recipe, let attachment else { return false }
        let seededFileName = "\(recipe.id.uuidString).\(kind == .video ? "mp4" : "wav")"
        let storedPath = kind == .video ? recipe.videoPath : recipe.audioPath
        return storedPath == seededFileName && attachment.url.lastPathComponent == seededFileName
    }

    private func chooseMedia(_ kind: MediaKind) {
        importKind = kind
        showsFileImporter = true
    }

    private func importMedia(_ result: Result<[URL], Error>) {
        let kind = importKind
        Task { @MainActor in
            isImporting = true
            defer { isImporting = false }
            do {
                guard let url = try result.get().first else { return }
                let attachment = try await Task.detached(priority: .userInitiated) {
                    try MediaImporter.copyToLibrary(url, kind: kind)
                }.value
                importedURLs.append(attachment.url)
                if kind == .video { draft.video = attachment } else { draft.audio = attachment }
            } catch {
                if (error as NSError).code != NSUserCancelledError { errorMessage = error.localizedDescription }
            }
        }
    }

    private func loadPhoto() async {
        guard let selectedPhoto else { return }
        isLoadingPhoto = true
        defer { isLoadingPhoto = false }
        do {
            guard let data = try await selectedPhoto.loadTransferable(type: Data.self) else { throw MediaImportError.invalidPhoto }
            guard !Task.isCancelled else { return }
            draft.imageData = try MediaImporter.preparePhoto(data)
        } catch {
            if !Task.isCancelled { errorMessage = error.localizedDescription }
        }
    }

    @ViewBuilder
    private func validationMessage(_ message: String?) -> some View {
        if let message {
            Label(message, systemImage: "exclamationmark.circle")
                .font(.caption)
                .foregroundStyle(.red)
                .accessibilityLabel(message)
        }
    }

    private func save() {
        let errors = draft.validate()
        guard errors.isValid else {
            validation = errors
            return
        }
        let savedRecipe: Recipe
        do {
            savedRecipe = try RecipePersistence.save(draft, in: modelContext)
            validation = nil
        } catch {
            errorMessage = "Nie udało się zapisać przepisu. \(error.localizedDescription)"
            return
        }
        discardImports(keeping: [savedRecipe.video?.url, savedRecipe.audio?.url].compactMap { $0 })
        if recipe == nil { reset() } else { dismiss() }
        onSaved?(savedRecipe)
    }

    private func reset() {
        discardImports()
        draft = RecipeDraft(defaultServings: defaultServings)
        initialDraft = draft
        selectedPhoto = nil
        validation = nil
    }

    private func cancel() {
        discardImports()
        if recipe == nil { reset() } else { dismiss() }
    }

    private func discardImports(keeping retained: [URL] = []) {
        MediaImporter.removeUnused(importedURLs, keeping: Set(retained))
        importedURLs.removeAll()
    }
}
