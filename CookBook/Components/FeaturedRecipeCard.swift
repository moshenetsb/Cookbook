import SwiftUI

struct FeaturedRecipeCard: View {
    let recipe: Recipe

    var body: some View {
        RecipePhoto(recipe: recipe)
            .frame(height: 246)
            .overlay {
                LinearGradient(colors: [.clear, Color(red: 0.12, green: 0.16, blue: 0.11).opacity(0.95)], startPoint: .center, endPoint: .bottom)
            }
            .overlay(alignment: .topLeading) {
                Text("PRZEPIS DNIA").font(.caption2.bold()).foregroundStyle(AppTheme.green)
                    .padding(8).background(.white.opacity(0.95), in: Capsule()).padding(16)
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(recipe.title).font(.title2.bold())
                    Text("\(recipe.preparationTime) min · \(recipe.difficulty.rawValue) · \(recipe.diet.rawValue)")
                        .font(.caption)
                }
                .foregroundStyle(.white).padding(16)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}
