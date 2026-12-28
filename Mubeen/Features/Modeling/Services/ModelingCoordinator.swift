import Foundation
import Observation

@MainActor
@Observable
final class ModelingCoordinator {
    private(set) var activeScenario: ModelingScenario?

    func start(_ scenario: ModelingScenario) {
        activeScenario = scenario
    }

    func finish() {
        activeScenario = nil
    }
}
