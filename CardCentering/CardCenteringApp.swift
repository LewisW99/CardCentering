//
//  CardCendetingApp.swift
//  CardCentering
//
//  Created by Lewis Williams on 24/03/2026.
//
import SwiftUI

@main
struct CardCenteringApp: App
{
    @StateObject private var checkSession = CheckSession()

    var body: some Scene
    {
        WindowGroup
        {
            ContentView()
                .environmentObject(checkSession)
        }
    }
}
