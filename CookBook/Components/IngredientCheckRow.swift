import SwiftUI
import SwiftData

struct IngredientCheckRow: View {
    let ingredient: Ingredient
    let servings: Int
    let baseServings: Int
    @Binding var checked: Set<UUID>

    private var isChecked: Bool { checked.contains(ingredient.id) }

    var body: some View {
        Button {
            if isChecked { checked.remove(ingredient.id) } else { checked.insert(ingredient.id) }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle").foregroundStyle(AppTheme.green)
                Text(ingredient.name).strikethrough(isChecked).foregroundStyle(AppTheme.ink)
                Spacer(minLength: 4)
                Text(ingredient.quantity(for: servings, baseServings: baseServings)).foregroundStyle(.secondary)
            }
            .font(.subheadline)
            .frame(minHeight: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(ingredient.name), \(ingredient.quantity(for: servings, baseServings: baseServings))")
        .accessibilityValue(isChecked ? "Zaznaczony" : "Niezaznaczony")
    }
}
