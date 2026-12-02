import SwiftUI
import SwiftData

struct FilterSheet: View {
    @Query(sort: \Recipe.createdAt, order: .reverse) private var recipes: [Recipe]
    @Environment(\.dismiss) private var dismiss
    @Binding var filter: RecipeFilter
    @State private var draft: RecipeFilter
    let query: String

    init(filter: Binding<RecipeFilter>, query: String) {
        _filter = filter
        _draft = State(initialValue: filter.wrappedValue)
        self.query = query
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Czas przygotowania") {
                    ForEach(PreparationTime.allCases) { time in
                        Button {
                            draft.time = time
                        } label: {
                            HStack {
                                Text(time.title).foregroundStyle(draft.time == time ? AppTheme.green : AppTheme.ink)
                                Spacer()
                                if draft.time == time { Image(systemName: "checkmark").foregroundStyle(AppTheme.green) }
                            }
                        }
                        .accessibilityAddTraits(draft.time == time ? [.isSelected] : [])
                    }
                }
                Section("Poziom trudności") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            FilterChip(title: "Dowolny", isSelected: draft.difficulty == nil, prominent: true) { draft.difficulty = nil }
                            ForEach(Difficulty.allCases) { difficulty in
                                FilterChip(title: difficulty.rawValue, isSelected: draft.difficulty == difficulty, prominent: true) {
                                    draft.difficulty = difficulty
                                }
                            }
                        }
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                Section("Dieta") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(Diet.allCases) { diet in
                                FilterChip(title: diet.rawValue, isSelected: draft.diet == diet, prominent: true) {
                                    draft.diet = diet
                                }
                            }
                        }
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                Section("Kategoria") {
                    Picker("Kategoria", selection: $draft.category) {
                        Text("Wszystkie kategorie").tag(Optional<RecipeCategory>.none)
                        ForEach(RecipeCategory.allCases) { Text($0.rawValue).tag(Optional($0)) }
                    }
                    .labelsHidden()
                }
                Section("Sortowanie") {
                    Picker("Kolejność", selection: $draft.sort) {
                        ForEach(RecipeSort.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .labelsHidden()
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle("Filtry")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Anuluj") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) { Button("Wyczyść") { draft = RecipeFilter() } }
            }
            .safeAreaInset(edge: .bottom) {
                Button("Pokaż wyniki (\(draft.apply(to: recipes, query: query).count))") {
                    filter = draft
                    dismiss()
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding().background(AppTheme.background)
            }
        }
    }
}
