import SwiftUI

struct ContentView: View {
    @AppStorage("childVoice") private var voice: ChildVoice = .boy

    var body: some View {
        BoardView(voice: voice)
    }
}

#Preview {
    ContentView()
        .environment(AudioPlayer())
        .environment(BoardRepository.preview())
}
