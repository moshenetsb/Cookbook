import SwiftUI
import SwiftData

struct RecipeDetailView: View {
    @Query private var recipes: [Recipe]
    @AppStorage("defaultServings") private var defaultServings = 1
    let recipeID: UUID
    @State private var checkedIngredients: Set<UUID> = []
    @State private var selectedMedia: MediaKind?
    @State private var selectedServings: Int?

    private var displayServings: Int {
        selectedServings ?? ServingPreferences.normalizedDefault(defaultServings)
    }

    var body: some View {
        Group {
            if let recipe = recipes.first(where: { $0.id == recipeID }) {
                details(recipe)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) { FavoriteButton(recipe: recipe) }
                    }
                    .sheet(item: $selectedMedia) { kind in
                        MediaPlayerView(kind: kind, attachment: kind == .video ? recipe.video : recipe.audio)
                    }
            } else {
                ContentUnavailableView("Przepis został usunięty", systemImage: "book.closed")
            }
        }
        .navigationTitle("Przepis")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .onAppear {
            if selectedServings == nil {
                selectedServings = ServingPreferences.normalizedDefault(defaultServings)
            }
        }
        .onChange(of: displayServings) { _, _ in checkedIngredients.removeAll() }
    }

    private func details(_ recipe: Recipe) -> some View {
        List {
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
                        .font(.subheadline)
                    Spacer()
                    HStack(spacing: 16) {
                        Button {
                            selectedServings = displayServings - 1
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(AppTheme.green)
                        }
                        .disabled(displayServings <= ServingPreferences.recipeRange.lowerBound)
                        .accessibilityLabel("Zmniejsz porcje")

                        Text("\(selectedServings)")
                            .font(.subheadline.weight(.semibold))
                            .monospacedDigit()
                            .frame(minWidth: 24)

                        Button {
                            selectedServings = displayServings + 1
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(AppTheme.green)
                        }
                        .disabled(displayServings >= ServingPreferences.recipeRange.upperBound)
                        .accessibilityLabel("Zwiększ porcje")
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("servingsStepper")
                    .accessibilityValue("\(displayServings)")
                }
            }
            Section {
                HStack(spacing: 10) {
                    Button { selectedMedia = .video } label: {
                        Label("Obejrzyj film", systemImage: "play").font(.caption.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .foregroundStyle(.white).background(AppTheme.green, in: RoundedRectangle(cornerRadius: 12))
                    }
                    Button { selectedMedia = .audio } label: {
                        Label("Instrukcja audio", systemImage: "waveform").font(.caption.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .foregroundStyle(AppTheme.green).background(AppTheme.mint, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets())
            }
            .listRowBackground(Color.clear)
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
            Section {
                NavigationLink {
                    CookingView(recipeID: recipe.id, servings: displayServings)
                } label: {
                    Text("Rozpocznij gotowanie").frame(maxWidth: .infinity, minHeight: 46)
                        .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                }
                .listRowBackground(AppTheme.green)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(AppTheme.background)
    }

    private func metadata(_ title: String, caption: String, symbol: String) -> some View {
        VStack(spacing: 5) {
            Label(title, systemImage: symbol).font(.caption.weight(.medium))
            Text(caption).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}