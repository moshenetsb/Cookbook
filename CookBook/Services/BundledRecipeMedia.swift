import Foundation


// Wspólne wideo i audio (wrap_chicken) wbudowane w apkę.
enum BundledRecipeMedia {
    /// Fallback: jak przepis ma własny plik, to go biorę, a jak nie, to wrap_chicken z bundle.
    /// Dzięki temu media działają w każdym przepisie, też w nowych i w starej bazie.
    static func attachment(for kind: MediaKind, of recipe: Recipe, bundle: Bundle = .main) -> MediaAttachment? {
        let own = kind == .video ? recipe.video : recipe.audio
        return own ?? attachment(for: kind, bundle: bundle)
    }

    nonisolated static func attachment(for kind: MediaKind, bundle: Bundle = .main) -> MediaAttachment? {
        let ext = kind == .video ? "mp4" : "wav"
        let url = bundle.url(forResource: "wrap_chicken", withExtension: ext)
            ?? bundle.url(forResource: "wrap_chicken", withExtension: ext, subdirectory: "Resources")
        guard let url else { return nil }
        return MediaAttachment(kind: kind, fileName: "wrap_chicken.\(ext)", url: url)
    }
}
