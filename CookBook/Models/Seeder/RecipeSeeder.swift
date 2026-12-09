import Foundation
import SwiftData

enum RecipeSeeder {
    static let completionKey = "sampleRecipesSeededV1"
    static let wrapVideoKey = "wrapChickenBundledVideoV1"
    static let wrapAudioKey = "wrapChickenBundledAudioV1"

    static func seedIfNeeded(
        in modelContext: ModelContext,
        defaults: UserDefaults = .standard,
        copySeededMedia: Bool = false
    ) throws {
        guard !defaults.bool(forKey: completionKey) else {
            try attachWrapVideo(in: modelContext, defaults: defaults)
            try attachWrapAudio(in: modelContext, defaults: defaults)
            return
        }
        if try modelContext.fetchCount(FetchDescriptor<Recipe>()) == 0 {
            try seedSampleRecipes(in: modelContext, copyMedia: copySeededMedia)
        }
        defaults.set(true, forKey: completionKey)
        try attachWrapVideo(in: modelContext, defaults: defaults)
        try attachWrapAudio(in: modelContext, defaults: defaults)
    }

    private static func seedSampleRecipes(in context: ModelContext, copyMedia: Bool) throws {
        guard let bundledVideo = BundledRecipeMedia.attachment(for: .video) else {
            throw RecipeSeedError.missingBundledVideo
        }
        guard let bundledAudio = BundledRecipeMedia.attachment(for: .audio) else {
            throw RecipeSeedError.missingBundledAudio
        }

        let recipes = SampleRecipes.make()
        var copiedMediaURLs: [URL] = []
        do {
            for recipe in recipes {
                if copyMedia {
                    let video = try MediaImporter.copyToLibrary(
                        bundledVideo.url,
                        kind: .video,
                        id: recipe.id
                    )
                    copiedMediaURLs.append(video.url)
                    let audio = try MediaImporter.copyToLibrary(
                        bundledAudio.url,
                        kind: .audio,
                        id: recipe.id
                    )
                    copiedMediaURLs.append(audio.url)
                    recipe.video = video
                    recipe.audio = audio
                } else {
                    recipe.video = bundledVideo
                    recipe.audio = bundledAudio
                }
                context.insert(recipe)
            }
            try context.save()
        } catch {
            context.rollback()
            MediaImporter.removeUnused(copiedMediaURLs, keeping: [])
            throw error
        }
    }

    private static func attachWrapVideo(in context: ModelContext, defaults: UserDefaults) throws {
        guard !defaults.bool(forKey: wrapVideoKey) else { return }
        guard let url = Bundle.main.url(forResource: "wrap_chicken", withExtension: "mp4") else { return }
        let descriptor = FetchDescriptor<Recipe>(predicate: #Predicate { $0.imageName == "recipe_chicken_wrap" })
        let recipes = try context.fetch(descriptor)
        for recipe in recipes where recipe.videoPath == nil {
            recipe.video = MediaAttachment(kind: .video, fileName: "Wrap z kurczakiem.mp4", url: url)
        }
        do {
            try context.save()
            defaults.set(true, forKey: wrapVideoKey)
        } catch {
            context.rollback()
            throw error
        }
    }

    private static func attachWrapAudio(in context: ModelContext, defaults: UserDefaults) throws {
        guard !defaults.bool(forKey: wrapAudioKey) else { return }
        guard let url = Bundle.main.url(forResource: "wrap_chicken", withExtension: "wav") else { return }
        let descriptor = FetchDescriptor<Recipe>(predicate: #Predicate { $0.imageName == "recipe_chicken_wrap" })
        let recipes = try context.fetch(descriptor)
        for recipe in recipes where recipe.audioPath == nil {
            recipe.audio = MediaAttachment(kind: .audio, fileName: "Instrukcja — wrap z kurczakiem.wav", url: url)
        }
        do {
            try context.save()
            defaults.set(true, forKey: wrapAudioKey)
        } catch {
            context.rollback()
            throw error
        }
    }
}

private enum RecipeSeedError: LocalizedError {
    case missingBundledVideo
    case missingBundledAudio

    var errorDescription: String? {
        switch self {
        case .missingBundledVideo:
            return "Brakuje pliku wrap_chicken.mp4 w pakiecie aplikacji."
        case .missingBundledAudio:
            return "Brakuje pliku wrap_chicken.wav w pakiecie aplikacji."
        }
    }
}
