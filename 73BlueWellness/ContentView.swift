//
//  ContentView.swift
//  73BlueWellness
//
//  Created by Роман Главацкий on 28.01.2026.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Int = 0
    @AppStorage("isOnboardingCompleted") private var isOnboardingCompleted: Bool = false

    var body: some View {
        if !isOnboardingCompleted {
            OnboardingView(isOnboardingCompleted: $isOnboardingCompleted)
        } else {
            TabView(selection: $selectedTab) {
                HomeTabView(selectedTab: $selectedTab)
// ... existing code ...
                .tabItem {
                    Image(systemName: "sparkles")
                    Text("Home")
                }
                .tag(0)

            WorkoutTabView()
                .tabItem {
                    Image(systemName: "drop.fill")
                    Text("Swimming")
                }
                .tag(1)

            MeditationsTabView()
                .tabItem {
                    Image(systemName: "headphones")
                    Text("Meditations")
                }
                .tag(2)

            ArticlesTabView()
                .tabItem {
                    Image(systemName: "book.pages")
                    Text("Articles")
                }
                .tag(3)

            DiaryTabView()
                .tabItem {
                    Image(systemName: "moon.stars.fill")
                    Text("Diary")
                }
                .tag(4)
        }
            .accentColor(BWColor.accentPrimary)
        }
    }
}

#Preview {
    ContentView()
}

