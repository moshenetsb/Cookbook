import SwiftUI
import SwiftData

struct SearchView: View {
    @Query(sort: \Recipe.createdAt, order: .reverse) private var recipes: [Recipe]
    @Binding var filter: RecipeFilter
    @Binding var query: String
    @Binding var path: [UUID]
    @State private var showsFilters = false

    private var results: [Recipe] { filter.apply(to: recipes, query: query) }

    var body: some View {
        NavigationStack(path: $path) {
            List {
                VStack(alignment: .leading, spacing: 12) {
                    SearchField(text: $query)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(title: "Filtry · \(filter.activeCount)") { showsFilters = true }
                            FilterChip(title: "Do 30 min", isSelected: filter.time == .thirty, prominent: true) {
                                filter.time = filter.time == .thirty ? .any : .thirty
                            }
                            FilterChip(title: "Łatwe", isSelected: filter.difficulty == .easy, prominent: true) {
                                filter.difficulty = filter.difficulty == .easy ? nil : .easy
                            }
                        }
                    }
                    HStack {
                        Text("Znaleziono przepisów: \(results.count)").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Menu {
                            Picker("Sortowanie", selection: $filter.sort) {
                                ForEach(RecipeSort.allCases) { Text($0.rawValue).tag($0) }
                            }
                        } label: {
                            Label(filter.sort.rawValue, systemImage: "arrow.up.arrow.down").font(.caption)
                        }
                    }
                }
                .listRowSeparator(.hidden)
                .listRowBackground(AppTheme.background)

                if results.isEmpty {
                    ContentUnavailableView {
                        Label("Brak wyników", systemImage: "magnifyingglass")
                    } description: {
                        Text("Zmień zapytanie lub wyczyść filtry")
                    } actions: {
                        Button("Wyczyść wyszukiwanie i filtry") { query = ""; filter = RecipeFilter() }
                    }
                    .listRowSeparator(.hidden)
                }
                ForEach(results) { RecipeRow(recipe: $0) }
                    .listRowBackground(AppTheme.background)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle("Szukaj przepisów")
            .navigationDestination(for: UUID.self) { recipeID in
                RecipeDetailView(recipeID: recipeID)
            }
            .sheet(isPresented: $showsFilters) { FilterSheet(filter: $filter, query: query) }
            .scrollDismissesKeyboard(.interactively)
        }
    }
}