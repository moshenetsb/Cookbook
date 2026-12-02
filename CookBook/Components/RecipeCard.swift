import SwiftUI
import SwiftData

struct FavoriteButton: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let recipe: Recipe
    @State private var errorMessage: String?
    @State private var animationTrigger = 0

    var body: some View {
        Button {
            do {
                try RecipePersistence.toggleFavorite(recipe, in: modelContext)
                animationTrigger += 1
            } catch {
                errorMessage = error.localizedDescription
            }
        } label: {
            Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                .symbolEffectsRemoved(reduceMotion)
                .font(.headline)
                .foregroundStyle(recipe.isFavorite ? .white : AppTheme.green)
                .frame(width: 32, height: 30)
                .background(recipe.isFavorite ? AppTheme.green : AppTheme.mint, in: RoundedRectangle(cornerRadius: 9))
                .symbolEffect(.bounce, value: animationTrigger)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(recipe.isFavorite ? "Usuń z ulubionych" : "Dodaj do ulubionych")
        .accessibilityValue(recipe.isFavorite ? "Ulubiony" : "Nieulubiony")
        .accessibilityHint(recipe.title)
        .accessibilityIdentifier("favorite-\(recipe.id.uuidString)")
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

struct RecipeCard: View {
    let recipe: Recipe

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            RecipePhoto(recipe: recipe)
                .frame(height: 90)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            Text(recipe.title).font(.caption.weight(.semibold)).foregroundStyle(AppTheme.ink)
            Text("\(recipe.preparationTime) min · \(recipe.difficulty.rawValue)")
                .font(.caption2).foregroundStyle(AppTheme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}
