//
//  ContentView.swift
//  HapticPlayground
//
//  Created by Ameen Azeez on 07/02/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var container = AppContainer()

    var body: some View {
        TabView {
            UIKitPresetsView(viewModel: container.uikitViewModel)
                .tabItem {
                    Label("UIKit", systemImage: "hand.tap")
                }

            CoreHapticsLabView(viewModel: container.coreViewModel)
                .tabItem {
                    Label("Core", systemImage: "waveform.path")
                }

            SwiftUIHapticsView()
                .tabItem {
                    Label("SwiftUI", systemImage: "swift")
                }
        }
    }
}

#Preview {
    ContentView()
}
