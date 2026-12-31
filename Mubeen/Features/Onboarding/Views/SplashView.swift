import SwiftUI

struct SplashView: View {
    let model: SplashModel

    var body: some View {
        Color.white
            .overlay(alignment: .topTrailing) { topWave }
            .overlay(alignment: .bottomLeading) { bottomWave }
            .overlay { logoAndName }
            .ignoresSafeArea()
            .environment(\.layoutDirection, .leftToRight) // الموجات ثابتة في مكانها
    }

    private var logoAndName: some View {
        VStack(spacing: 0) {
            Image(model.logoImage)
                .resizable()
                .scaledToFit()
                .frame(width: 280)
                .accessibilityHidden(true)

            Text("Mubeen")
                .font(.appTitle)            // تغيّر
                .foregroundStyle(.navyInk)  // تغيّر
        }
    }

    private var topWave: some View {
        Image(model.topWaveImage)
            .resizable()
            .frame(width: 359, height: 210)
            .rotationEffect(.degrees(90))
            .frame(width: 210, height: 359)
            .offset(x: 40, y: -21)
            .accessibilityHidden(true)
    }

    private var bottomWave: some View {
        Image(model.bottomWaveImage)
            .resizable()
            .frame(width: 211, height: 336)
            .rotationEffect(.degrees(90))
            .frame(width: 336, height: 211)
            .offset(x: -27, y: 39)
            .accessibilityHidden(true)
    }
}

#Preview("English", traits: .landscapeLeft) {
    SplashView(model: SplashModel())
        .environment(\.locale, Locale(identifier: "en"))
}

#Preview("Arabic", traits: .landscapeLeft) {
    SplashView(model: SplashModel())
        .environment(\.locale, Locale(identifier: "ar"))
}
