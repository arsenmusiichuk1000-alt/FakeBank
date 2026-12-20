import SwiftUI

struct ShakeEffect: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = 10 * sin(animatableData * .pi * 5)
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}
