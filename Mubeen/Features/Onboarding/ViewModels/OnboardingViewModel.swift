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

    var currentPage = 0
    var isFinished = false

    func next() {
        if currentPage < pages.count - 1 { currentPage += 1 }
    }

    func previous() {
        if currentPage > 0 { currentPage -= 1 }
    }

    func tryBoard() {
        isFinished = true
    }
}
