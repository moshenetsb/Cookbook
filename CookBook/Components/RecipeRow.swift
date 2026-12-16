import SwiftUI
import SwiftData

struct RecipeRow: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let recipe: Recipe

    @State private var isEditing = false
    @State private var confirmsDelete = false
    @State private var errorMessage: String?

    var body: some View {
        HStack(spacing: 6) {
            NavigationLink {
                RecipeDetailView(recipeID: recipe.id)
            } label: {
                HStack(spacing: 14) {
                    RecipePhoto(recipe: recipe)
                        .frame(width: 104, height: 104)
                        .clipShape(RoundedRectangle(cornerRadius: 14))

                    VStack(alignment: .leading, spacing: 8) {
                        Text(recipe.category.rawValue.uppercased())
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(AppTheme.green)

                        Text(recipe.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.ink)

                        Text("\(recipe.preparationTime) min · \(recipe.difficulty.rawValue)")
                            .font(.caption)
                            .foregroundStyle(AppTheme.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.vertical, 8)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("recipe-\(recipe.id.uuidString)")
        }

        .swipeActions(edge: .leading, allowsFullSwipe: false) {
            Button {
                confirmsDelete = true
            } label: {
                Image(systemName: "trash")
            }
            .tint(.red)
            .accessibilityLabel("Usuń przepis")
            
            Button {
                isEditing = true
            } label: {
                Image(systemName: "pencil")
            }
            .tint(AppTheme.green)
            .accessibilityLabel("Edytuj przepis")
            
            Button {
                 do {
                    try withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                        try RecipePersistence.toggleFavorite(recipe, in: modelContext)
                    }
                } catch { errorMessage = error.localizedDescription }
            } label: {
                Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                    .contentTransition(.symbolEffect(.replace))
            }
            .accessibilityLabel(recipe.isFavorite ? "Usuń z ulubionych" : "Dodaj do ulubionych")
            .tint(recipe.isFavorite ? .pink : .gray)
        }

        .sheet(isPresented: $isEditing) {
            RecipeFormView(recipe: recipe)
        }

        .confirmationDialog(
            "Usunąć \"\(recipe.title)\"?",
            isPresented: $confirmsDelete,
            titleVisibility: .visible
        ) {
            Button("Usuń przepis", role: .destructive) {
                do {
                    try RecipePersistence.delete(recipe, in: modelContext)
                } catch { errorMessage = error.localizedDescription }
            }

            Button("Anuluj", role: .cancel) {}
        } message: {
            Text("Przepis zniknie również z ulubionych")
        }
        .alert("Nie udało się zapisać zmian", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "Spróbuj ponownie")
        }
    }

}