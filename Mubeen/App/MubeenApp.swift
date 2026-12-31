import SwiftData
import SwiftUI
import TipKit

@main struct MubeenApp: App {
    // The caregiver's changes and added words. Sync is off: they stay on this iPad.
    private let modelContainer: ModelContainer
    // Created once at launch and shared with every screen through the environment.
    @State private var boardRepository: BoardRepository
    @State private var audioPlayer = AudioPlayer()
    @State private var voiceRecorder = VoiceRecorder()
    // The practice scenarios in ParentMode's communication guide.
    @State private var modelingCoordinator = ModelingCoordinator()
    @State private var modelingScenarios = ModelingScenarioRepository()

    init() {
        try? Tips.configure([.displayFrequency(.immediate)])
        do {
            modelContainer = try ModelContainer(
                for: WordChange.self, AddedWord.self,
                configurations: ModelConfiguration(cloudKitDatabase: .none)
            )
        } catch {
            // Without storage the caregiver's work can't be saved; stop rather than lose it silently.
            fatalError("Could not create the SwiftData store: \(error)")
        }
        _boardRepository = State(initialValue: BoardRepository(context: modelContainer.mainContext))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.light)
                .environment(boardRepository)
                .environment(audioPlayer)
                .environment(voiceRecorder)
                .environment(modelingCoordinator)
                .environment(modelingScenarios)
        }
        .modelContainer(modelContainer)
    }
}
