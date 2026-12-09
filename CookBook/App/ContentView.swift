import SwiftUI
import SwiftData

enum AppTab: Hashable {
    case home, search, favorites, add, settings
}

struct ContentView: View {
    @State private var selectedTab: AppTab = .home
    @State private var searchFilter = RecipeFilter()
    @State private var searchQuery = ""
    @State private var searchPath: [UUID] = []

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(
                onSearch: { filter in
                    searchFilter = filter
                    searchQuery = ""
                    selectedTab = .search
                },
                onSettings: { selectedTab = .settings }
            )
            .tabItem { Label("Start", systemImage: "house") }
            .tag(AppTab.home)

            SearchView(filter: $searchFilter, query: $searchQuery, path: $searchPath)
                .tabItem { Label("Szukaj", systemImage: "magnifyingglass") }
                .tag(AppTab.search)

            FavoritesView()
                .tabItem { Label("Ulubione", systemImage: "heart") }
                .tag(AppTab.favorites)

            RecipeFormView(onSaved: { recipe in
                searchFilter = RecipeFilter(sort: .newest)
                searchQuery = ""
                searchPath = [recipe.id]
                selectedTab = .search
            })
                .tabItem { Label("Dodaj", systemImage: "plus.circle") }
                .tag(AppTab.add)

            SettingsView()
                .tabItem { Label("Ustawienia", systemImage: "gearshape") }
                .tag(AppTab.settings)
        }
    }
}
