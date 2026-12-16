import SwiftUI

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
