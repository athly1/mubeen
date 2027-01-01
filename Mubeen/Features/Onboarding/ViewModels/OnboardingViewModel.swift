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
    private let secondsPerPage = 4.0
    /// كم ثانية بآخر صفحة قبل ما يطلع الزر.
    private let secondsBeforeButton = 3.0

    private static let seenKey = "hasSeenOnboarding"

    var currentPage = 0
    /// The "Try the board" button shows only after the last page has had time to be read.
    private(set) var isShowingButton = false
    /// محفوظة على الجهاز: إذا خلصت الصفحات مرة، ما تطلع مرة ثانية.
    private(set) var isFinished = UserDefaults.standard.bool(forKey: OnboardingViewModel.seenKey)

    /// ينتظر وقت الصفحة، ثم ينتقل للي بعدها. بآخر صفحة يطلع الزر بدل ما ينتقل.
    func waitThenContinue() async {
        let isLastPage = currentPage == pages.count - 1
        do {
            try await Task.sleep(for: .seconds(isLastPage ? secondsBeforeButton : secondsPerPage))
        } catch {
            return // الصفحة انسكرت قبل ما يخلص الوقت
        }
        withAnimation(.easeInOut) {
            if currentPage < pages.count - 1 {
                currentPage += 1
            } else {
                isShowingButton = true
            }
        }
    }

    func tryBoard() {
        UserDefaults.standard.set(true, forKey: Self.seenKey)
        isFinished = true
    }
}
