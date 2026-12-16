import XCTest

final class RecipeFlowUITests: XCTestCase {
    @MainActor
    private func launch() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["COOKBOOK_UI_TESTING"] = "1"
        app.launchArguments = ["-AppleLanguages", "(pl)", "-AppleLocale", "pl_PL"]
        app.launch()
        XCTAssertTrue(app.tabBars.buttons["Szukaj"].waitForExistence(timeout: 10))
        return app
    }

    @MainActor
    private func search(_ text: String, in app: XCUIApplication) {
        app.tabBars.buttons["Szukaj"].tap()
        let field = app.textFields["recipeSearch"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText(text)
    }

    @MainActor
    private func firstRecipe(in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "recipe-")).firstMatch
    }

    @MainActor
    private func firstHeart(in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "favorite-")).firstMatch
    }

    /// Scrolluje w dół, aż element da się kliknąć.
    /// List ładuje wiersze leniwie, więc coś poza ekranem może jeszcze w ogóle nie istnieć.
    @MainActor
    @discardableResult
    private func scrollUntilHittable(_ element: XCUIElement, in app: XCUIApplication, attempts: Int = 6) -> Bool {
        for _ in 0..<attempts {
            if element.exists && element.isHittable { return true }
            app.swipeUp()
        }
        return element.exists && element.isHittable
    }

    /// Ten sam label może mieć przycisk w innej zakładce, więc biorę ten widoczny.
    @MainActor
    private func hittableButton(labeled label: String, in app: XCUIApplication) -> XCUIElement? {
        let matches = app.buttons.matching(NSPredicate(format: "label == %@", label))
        return matches.allElementsBoundByIndex.first { $0.isHittable }
    }

    @MainActor
    private func ingredient(_ label: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons[label]
    }

    @MainActor
    func testFavoriteSwipeActionDoesNotOpenRecipeAndSynchronizesWithFavorites() {
        let app = launch()
        search("Curry warzywne", in: app)
        let row = firstRecipe(in: app)
        XCTAssertTrue(row.waitForExistence(timeout: 5))

        // Na liście serce jest pod swipe w prawo.
        row.swipeRight()
        let addFavorite = hittableButton(labeled: "Dodaj do ulubionych", in: app)
        XCTAssertNotNil(addFavorite, "Brak akcji serca po przesunięciu wiersza")
        addFavorite?.tap()
        // Polubienie nie powinno otwierać przepisu.
        XCTAssertTrue(app.navigationBars["Szukaj przepisów"].exists)

        // W szczegółach musi być ten sam stan, kilka kliknięć pod rząd też ma działać.
        row.tap()
        let heart = firstHeart(in: app)
        XCTAssertTrue(heart.waitForExistence(timeout: 5))
        XCTAssertEqual(heart.value as? String, "Ulubiony")
        heart.tap()
        XCTAssertEqual(heart.value as? String, "Nieulubiony")
        heart.tap()
        XCTAssertEqual(heart.value as? String, "Ulubiony")

        // Przepis jest w Ulubionych, a po odlubieniu znika z listy.
        app.tabBars.buttons["Ulubione"].tap()
        let searchField = app.textFields["recipeSearch"]
        XCTAssertTrue(searchField.waitForExistence(timeout: 5))
        searchField.tap()
        searchField.typeText("Curry warzywne")
        let favoriteRow = firstRecipe(in: app)
        XCTAssertTrue(favoriteRow.waitForExistence(timeout: 5))
        favoriteRow.swipeRight()
        let removeFavorite = hittableButton(labeled: "Usuń z ulubionych", in: app)
        XCTAssertNotNil(removeFavorite, "Brak akcji usunięcia z ulubionych")
        removeFavorite?.tap()
        XCTAssertTrue(app.staticTexts["Brak ulubionych"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testDetailServingsDoNotOverwriteDefaults() {
        let app = launch()
        app.tabBars.buttons["Ustawienia"].tap()
        app.buttons["increaseDefaultServings"].tap()
        app.buttons["increaseDefaultServings"].tap()
        XCTAssertEqual(app.staticTexts["defaultServingsValue"].label, "3")

        // Tost ma 2 kromki na 1 porcję, więc porcje sprawdzam po ilości chleba
        // (3 porcje = 6 kromek, 4 porcje = 8).
        search("Tost z awokado", in: app)
        firstRecipe(in: app).tap()
        XCTAssertTrue(scrollUntilHittable(ingredient("Chleb, 6 kromki", in: app), in: app))

        let increase = app.buttons["Zwiększ porcje"]
        XCTAssertTrue(scrollUntilHittable(increase, in: app))
        increase.tap()
        XCTAssertTrue(ingredient("Chleb, 8 kromki", in: app).waitForExistence(timeout: 5))

        // Zmiana porcji w przepisie nie może ruszyć ustawienia domyślnego.
        app.tabBars.buttons["Ustawienia"].tap()
        XCTAssertEqual(app.staticTexts["defaultServingsValue"].label, "3")

        // Po powrocie na zakładkę ma zostać to, co było.
        app.tabBars.buttons["Szukaj"].tap()
        XCTAssertTrue(ingredient("Chleb, 8 kromki", in: app).waitForExistence(timeout: 5))

        // To samo po wejściu w gotowanie i powrocie (wcześniej onAppear tu resetował porcje).
        let cook = app.buttons["Rozpocznij gotowanie"]
        XCTAssertTrue(cook.waitForExistence(timeout: 5))
        cook.tap()
        XCTAssertTrue(app.navigationBars["Gotowanie"].waitForExistence(timeout: 5))
        app.navigationBars["Gotowanie"].buttons.element(boundBy: 0).tap()
        XCTAssertTrue(ingredient("Chleb, 8 kromki", in: app).waitForExistence(timeout: 5))

        // Po ponownym otwarciu przepisu wraca do domyślnych 3 porcji.
        app.navigationBars["Przepis"].buttons.element(boundBy: 0).tap()
        firstRecipe(in: app).tap()
        XCTAssertTrue(scrollUntilHittable(ingredient("Chleb, 6 kromki", in: app), in: app))
    }

    @MainActor
    func testDefaultServingsStopAtTwelve() {
        let app = launch()
        app.tabBars.buttons["Ustawienia"].tap()
        let increase = app.buttons["increaseDefaultServings"]
        // Klikam więcej razy niż trzeba, przycisk ma się sam zablokować na 12.
        for _ in 0..<15 where increase.isEnabled {
            increase.tap()
        }
        XCTAssertEqual(app.staticTexts["defaultServingsValue"].label, "12")
        XCTAssertFalse(increase.isEnabled)
    }

    @MainActor
    func testDefaultsDoNotOverwriteAnInProgressDraft() {
        let app = launch()
        app.tabBars.buttons["Ustawienia"].tap()
        app.buttons["increaseDefaultServings"].tap()
        app.buttons["increaseDefaultServings"].tap()
        app.tabBars.buttons["Dodaj"].tap()
        let title = app.textFields["recipeTitle"]
        title.tap()
        title.typeText("Mój szkic")
        app.tabBars.buttons["Ustawienia"].tap()
        app.buttons["increaseDefaultServings"].tap()
        app.tabBars.buttons["Dodaj"].tap()
        XCTAssertEqual(app.textFields["recipeTitle"].value as? String, "Mój szkic")
        XCTAssertEqual(app.textFields["recipeServings"].value as? String, "3")
        app.buttons["Wyczyść"].tap()
        app.buttons["Odrzuć zmiany"].tap()
        XCTAssertEqual(app.textFields["recipeServings"].value as? String, "4")
    }

    @MainActor
    func testMediaOpensForEverySampleRecipeAndReopens() {
        let app = launch()
        // Media mają działać w każdym przepisie, nie tylko we wrapie, dlatego sprawdzam na toście.
        search("Tost z awokado", in: app)
        firstRecipe(in: app).tap()
        let video = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "detail-video-")).firstMatch
        let audio = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "detail-audio-")).firstMatch
        for _ in 0..<2 {
            XCTAssertTrue(scrollUntilHittable(video, in: app, attempts: 4))
            video.tap()
            XCTAssertTrue(app.descendants(matching: .any)["videoPlayer"].waitForExistence(timeout: 10))
            XCTAssertFalse(app.staticTexts["Brak filmu"].exists)
            app.buttons["Gotowe"].tap()

            XCTAssertTrue(scrollUntilHittable(audio, in: app, attempts: 4))
            audio.tap()
            XCTAssertTrue(app.staticTexts["wrap_chicken.wav"].waitForExistence(timeout: 5))
            // Audio startuje samo, więc od razu powinna być Pauza.
            let pause = app.buttons["Pauza"]
            XCTAssertTrue(pause.waitForExistence(timeout: 10))
            pause.tap()
            let play = app.buttons["Odtwórz"]
            XCTAssertTrue(play.waitForExistence(timeout: 5))
            play.tap()
            XCTAssertTrue(pause.waitForExistence(timeout: 5))
            app.buttons["Gotowe"].tap()
        }
    }

    @MainActor
    func testEmptyRecipeShowsValidationInsteadOfSaving() {
        let app = launch()
        app.tabBars.buttons["Dodaj"].tap()
        let save = app.buttons["saveRecipe"]
        for _ in 0..<8 {
            if save.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(save.isHittable)
        save.tap()
        XCTAssertTrue(app.descendants(matching: .any)["recipeValidationSummary"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.navigationBars["Dodaj przepis"].exists)
    }
}
