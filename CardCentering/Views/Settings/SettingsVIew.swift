//
//  SettingsVIew.swift
//  CardCentering
//
//  Created by Lewis Williams on 24/03/2026.
//
import SwiftUI

struct SettingsView: View
{
    var body: some View
    {
        List
        {
            Section("About")
            {
                LabeledContent("App", value: "CardCentering")
                LabeledContent("MVP Focus", value: "ACE Centering Score")
            }

            Section("Help")
            {
                Text("Use straight, well-lit photos for the best results.")
                Text("This app estimates centering only, not the final overall grade.")
            }
        }
        .navigationTitle("Settings")
    }
}

#Preview
{
    NavigationStack
    {
        SettingsView()
    }
}
