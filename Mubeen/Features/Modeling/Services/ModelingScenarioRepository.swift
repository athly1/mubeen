import Foundation
import Observation

@MainActor
@Observable
final class ModelingScenarioRepository {
    let scenarios: [ModelingScenario]

    init(bundle: Bundle = .main) {
        guard let url = bundle.url(forResource: "modeling_scenarios", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let scenarios = try? JSONDecoder().decode([ModelingScenario].self, from: data) else {
            assertionFailure("modeling_scenarios.json is missing or invalid")
            self.scenarios = []
            return
        }

        self.scenarios = scenarios
    }
}
