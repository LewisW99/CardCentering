//
//  ContentView.swift
//  CardCentering
//
//  Created by Lewis Williams on 24/03/2026.
//

import SwiftUI

struct ContentView: View
{
    var body: some View
    {
        TabView
        {
            NavigationStack
            {
                HomeView()
            }
            .tabItem
            {
                Label("Home", systemImage: "house")
            }

            NavigationStack
            {
                CheckView()
            }
            .tabItem
            {
                Label("Check", systemImage: "viewfinder")
            }

            NavigationStack
            {
                HistoryView()
            }
            .tabItem
            {
                Label("History", systemImage: "clock.arrow.circlepath")
            }

            NavigationStack
            {
                SettingsView()
            }
            .tabItem
            {
                Label("Settings", systemImage: "gearshape")
            }
        }
    }
}

#Preview
{
    ContentView()
        .environmentObject(CheckSession())
}
