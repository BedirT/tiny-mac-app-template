import SwiftUI

@main
struct TinyMacAppApp: App {
  var body: some Scene {
    WindowGroup {
      ContentView()
    }
    .windowResizability(.contentSize)
  }
}

struct ContentView: View {
  var body: some View {
    ContentUnavailableView(
      "Tiny Mac App",
      systemImage: "hammer",
      description: Text("Replace this placeholder with one focused Mac tool.")
    )
    .frame(width: 520, height: 320)
  }
}

#Preview {
  ContentView()
}
