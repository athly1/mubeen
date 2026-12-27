import SwiftUI

struct ContentView: View {
    @AppStorage("boardCharacter") private var character: BoardCharacter = .boy

    var body: some View {
        BoardView(character: character)
    }
}

#Preview {
    ContentView()
        .environment(AudioPlayer())
}
