import Foundation
import SwiftData

enum RecipeSeeder {
    static let completionKey = "sampleRecipesSeededV1"
    static let wrapVideoKey = "wrapChickenBundledVideoV1"
    static let wrapAudioKey = "wrapChickenBundledAudioV1"

    static func seedIfNeeded(
        in modelContext: ModelContext,
        defaults: UserDefaults = .standard,
        copySeededVideo: Bool = true
    ) throws {
        guard !defaults.bool(forKey: completionKey) else {
            try attachWrapVideo(in: modelContext, defaults: defaults)
            try attachWrapAudio(in: modelContext, defaults: defaults)
            return
        }
        if try modelContext.fetchCount(FetchDescriptor<Recipe>()) == 0 {
            try seedSampleRecipes(in: modelContext, copyVideo: copySeededVideo)
        }
        defaults.set(true, forKey: completionKey)
        try attachWrapVideo(in: modelContext, defaults: defaults)
        try attachWrapAudio(in: modelContext, defaults: defaults)
    }

    private static func seedSampleRecipes(in context: ModelContext, copyVideo: Bool) throws {
        guard let bundledVideo = BundledRecipeMedia.attachment(for: .video) else {
            throw RecipeSeedError.missingBundledVideo
        }

        let recipes = SampleRecipes.make()
        var copiedVideoURLs: [URL] = []
        do {
            for recipe in recipes {
                let video: MediaAttachment
                if copyVideo {
                    video = try MediaImporter.copyToLibrary(
                        bundledVideo.url,
                        kind: .video,
                        id: recipe.id
                    )
                    copiedVideoURLs.append(video.url)
                } else {
                    video = bundledVideo
                }
                recipe.video = video
                context.insert(recipe)
            }
            try context.save()
        } catch {
            context.rollback()
            MediaImporter.removeUnused(copiedVideoURLs, keeping: [])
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

    var errorDescription: String? {
        "Brakuje pliku wrap_chicken.mp4 w pakiecie aplikacji."
    }
}
