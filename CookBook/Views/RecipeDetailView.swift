import SwiftUI
import SwiftData

struct RecipeDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var recipes: [Recipe]
    @AppStorage("defaultServings") private var defaultServings = 1
    let recipeID: UUID
    @State private var checkedIngredients: Set<UUID> = []
    @State private var selectedMedia: MediaKind?
    @State private var displayServings = 1
    @State private var errorMessage: String?
    @State private var isEditing = false
    @State private var isCooking = false
    // onAppear leci też po powrocie z gotowania albo zmianie taba, więc pilnuję, żeby ustawić porcje tylko raz.
    @State private var hasAppeared = false

    var body: some View {
        Group {
            if let recipe = recipes.first(where: { $0.id == recipeID }) {
                details(recipe)
                    .safeAreaInset(edge: .bottom) {
                        Button("Rozpocznij gotowanie") { isCooking = true }
                            .buttonStyle(PrimaryButtonStyle())
                            .padding()
                            .background(AppTheme.background)
                    }
                    .toolbar {
                        ToolbarItemGroup(placement: .topBarTrailing) {
                            Button {
                                isEditing = true
                            } label: {
                                Image(systemName: "pencil")
                            }
                            .accessibilityLabel("Edytuj przepis")
                            .accessibilityIdentifier("edit-recipe-\(recipe.id.uuidString)")
                            .tint(AppTheme.green)

                            Button {
                                do {
                                    try withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                                        try RecipePersistence.toggleFavorite(recipe, in: modelContext)
                                    }
                                } catch {
                                    errorMessage = error.localizedDescription
                                }
                            } label: {
                                Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                                    .contentTransition(.symbolEffect(.replace))
                            }
                            .accessibilityLabel(recipe.isFavorite ? "Usuń z ulubionych" : "Dodaj do ulubionych")
                            .accessibilityValue(recipe.isFavorite ? "Ulubiony" : "Nieulubiony")
                            .accessibilityHint(recipe.title)
                            .accessibilityIdentifier("favorite-\(recipe.id.uuidString)")
                            .tint(recipe.isFavorite ? .pink : .gray)
                        }
                    }
                    .sheet(item: $selectedMedia) { kind in
                        MediaPlayerView(kind: kind, attachment: mediaAttachment(for: kind, recipe: recipe))
                    }
                    .sheet(isPresented: $isEditing) {
                        RecipeFormView(recipe: recipe)
                    }
                    .navigationDestination(isPresented: $isCooking) {
                        CookingView(recipeID: recipe.id, servings: displayServings)
                    }
            } else {
                ContentUnavailableView("Przepis został usunięty", systemImage: "book.closed")
            }
        }
        .navigationTitle("Przepis")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .alert("Nie udało się zapisać zmian", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "Spróbuj ponownie")
        }
        .onAppear {
            guard !hasAppeared else { return }
            hasAppeared = true
            displayServings = ServingPreferences.normalizedDefault(defaultServings)
        }
        .onChange(of: displayServings) { _, _ in checkedIngredients.removeAll() }
    }

    private func details(_ recipe: Recipe) -> some View {
        let video = mediaAttachment(for: .video, recipe: recipe)
        let audio = mediaAttachment(for: .audio, recipe: recipe)

        return List {
            Section {
                RecipePhoto(recipe: recipe)
                    .frame(height: 228)
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                    .listRowInsets(EdgeInsets())
                VStack(alignment: .leading, spacing: 8) {
                    Text([recipe.category.rawValue, recipe.diet.rawValue].joined(separator: " · ").uppercased())
                        .font(.caption2.bold()).foregroundStyle(AppTheme.green)
                    Text(recipe.title).font(.title2.bold())
                    if !recipe.summary.isEmpty { Text(recipe.summary).font(.subheadline).foregroundStyle(.secondary) }
                }
                .padding(.vertical, 6)
                .listRowInsets(EdgeInsets(top: 12, leading: 0, bottom: 6, trailing: 0))
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            Section {
                HStack {
                    metadata("\(recipe.preparationTime) min", caption: "CZAS", symbol: "clock")
                    Divider()
                    metadata(recipe.difficulty.rawValue, caption: "POZIOM", symbol: "diamond")
                    Divider()
                    metadata("\(displayServings)", caption: "PORCJE", symbol: "person.2")
                }
                .padding(.vertical, 4)
                HStack {
                    Text("Porcje")
                    Spacer()

                    Button {
                        displayServings = max(
                            ServingPreferences.recipeRange.lowerBound,
                            displayServings - 1
                        )
                    } label: {
                        Image(systemName: "minus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(
                                displayServings <= ServingPreferences.recipeRange.lowerBound
                                    ? Color.gray : AppTheme.green
                            )
                    }
                    .disabled(displayServings <= ServingPreferences.recipeRange.lowerBound)
                    .buttonStyle(.borderless)
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityLabel("Zmniejsz porcje")

                    Text("\(displayServings)")
                        .font(.headline)
                        .monospacedDigit()
                        .frame(width: 25)
                        .contentTransition(.numericText())
                        .animation(
                            reduceMotion ? nil : .snappy(duration: 0.2),
                            value: displayServings
                        )

                    Button {
                        displayServings = min(
                            ServingPreferences.recipeRange.upperBound,
                            displayServings + 1
                        )
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(
                                displayServings >= ServingPreferences.recipeRange.upperBound
                                    ? Color.gray : AppTheme.green
                            )
                    }
                    .disabled(displayServings >= ServingPreferences.recipeRange.upperBound)
                    .buttonStyle(.borderless)
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityLabel("Zwiększ porcje")
                }
            }
            if video != nil || audio != nil {
                Section {
                    HStack(spacing: 10) {
                        if video != nil {
                            Button {
                                selectedMedia = .video
                            } label: {
                                Label("Obejrzyj film", systemImage: "play")
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .frame(maxWidth: .infinity)
                            .accessibilityIdentifier("detail-video-\(recipe.id.uuidString)")
                        }

                        if audio != nil {
                            Button {
                                selectedMedia = .audio
                            } label: {
                                Label("Instrukcja audio", systemImage: "waveform")
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                            }
                            .buttonStyle(PrimaryButtonStyle(fillColor: AppTheme.mint, foregroundColor: AppTheme.green))
                            .frame(maxWidth: .infinity)
                            .accessibilityIdentifier("detail-audio-\(recipe.id.uuidString)")
                        }
                    }
                    .listRowInsets(EdgeInsets())
                }
                .listRowBackground(Color.clear)
            }
            Section {
                ForEach(recipe.ingredients.sorted { $0.order < $1.order }) { ingredient in
                    IngredientCheckRow(
                        ingredient: ingredient, servings: displayServings,
                        baseServings: recipe.servings, checked: $checkedIngredients
                    )
                }
            } header: {
                HStack { Text("Składniki"); Spacer(); Text("\(recipe.ingredients.count) składników") }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(AppTheme.background)
    }

    private func mediaAttachment(for kind: MediaKind, recipe: Recipe) -> MediaAttachment? {
        BundledRecipeMedia.attachment(for: kind, of: recipe)
    }

    private func metadata(_ title: String, caption: String, symbol: String) -> some View {
        VStack(spacing: 5) {
            Label(title, systemImage: symbol).font(.caption.weight(.medium))
            Text(caption).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}