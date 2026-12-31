import SwiftUI
import Observation

@MainActor
@Observable
final class OnboardingViewModel {
    let pages = [
        OnboardingPage(
            title: "More than a picture",
            message: "Mubeen is a talking communication board that helps express ideas, feelings and needs"
        ),
        OnboardingPage(
            title: "The board supports communication and does not hold back speech",
            message: "Studies suggest that AAC does not delay speech and may even help it develop"
        )
    ]

    /// كم ثانية تطلع كل صفحة. غيّري الرقم من هنا.
    private let secondsPerPage = 3.0

    private static let seenKey = "hasSeenOnboarding"

    var currentPage = 0
    /// محفوظة على الجهاز: إذا خلصت الصفحات مرة، ما تطلع مرة ثانية.
    private(set) var isFinished = UserDefaults.standard.bool(forKey: OnboardingViewModel.seenKey)

    /// يروح للصفحة اللي بعدها، أو يبدأ التطبيق إذا كانت آخر صفحة.
    private func goNext() {
        if currentPage < pages.count - 1 {
            withAnimation(.easeInOut) { currentPage += 1 }
        } else {
            finish()
        }
    }

    /// ينتظر وقت الصفحة، ثم ينتقل لحاله.
    func waitThenContinue() async {
        do {
            try await Task.sleep(for: .seconds(secondsPerPage))
        } catch {
            return // الصفحة انسكرت قبل ما يخلص الوقت
        }
        goNext()
    }

    private func finish() {
        UserDefaults.standard.set(true, forKey: Self.seenKey)
        isFinished = true
    }
}
