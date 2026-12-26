import SwiftUI

struct RootView: View {
    @State private var splash = SplashViewModel()
    @State private var onboarding = OnboardingViewModel()

    var body: some View {
        ZStack {
            if !splash.isFinished {
                SplashView(model: splash.model)
                    .transition(.opacity)
            } else if !onboarding.isFinished {
                OnboardingView(viewModel: onboarding)
                    .transition(.opacity)
            } else {
                VoiceSelectionView()                 // تغيّر
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: splash.isFinished)
        .animation(.easeInOut(duration: 0.5), value: onboarding.isFinished)
        .task {
            await splash.start()
        }
    }
}

#Preview("Arabic", traits: .landscapeLeft) {
    RootView()
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
}
