import SwiftUI
import UIKit

struct RecipePhoto: View {
    var imageName = ""
    var imageData: Data?

    init(recipe: Recipe) {
        imageName = recipe.imageName
        imageData = recipe.imageData
    }

    init(imageName: String = "", imageData: Data? = nil) {
        self.imageName = imageName
        self.imageData = imageData
    }

    private var uiImage: UIImage? {
        if let imageData, let image = UIImage(data: imageData) { return image }
        return imageName.isEmpty ? nil : UIImage(named: imageName)
    }

    var body: some View {
        GeometryReader { geometry in
            Group {
                if let uiImage {
                    Image(uiImage: uiImage).resizable().scaledToFill()
                } else {
                    ZStack {
                        AppTheme.mint
                        Image(systemName: "fork.knife")
                            .font(.title)
                            .foregroundStyle(AppTheme.green)
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .accessibilityHidden(true)
    }
}