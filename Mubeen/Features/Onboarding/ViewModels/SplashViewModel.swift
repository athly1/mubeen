import Foundation
import Observation

@MainActor
@Observable
final class SplashViewModel {
    let model = SplashModel()
    var isFinished = false

    func start() async {
        try? await Task.sleep(for: .seconds(model.duration))
        isFinished = true
    }
}
