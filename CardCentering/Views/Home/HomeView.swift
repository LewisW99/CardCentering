//
//  HomeView.swift
//  CardCentering
//
//  Created by Lewis Williams on 24/03/2026.
//
import SwiftUI

struct HomeView: View
{
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                Text("CardCentering")
                    .font(.largeTitle.bold())

                Text("Quickly estimate the ACE centering score of your trading cards using front and back photos.")
                    .font(.body)
                    .foregroundStyle(.secondary)

                VStack(spacing: 12)
                {
                    NavigationLink
                    {
                        CheckView()
                    }
                    label:
                    {
                        Label("Start New Check", systemImage: "plus.viewfinder")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    NavigationLink
                    {
                        HistoryView()
                    }
                    label:
                    {
                        Label("View History", systemImage: "clock")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .foregroundStyle(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }

                VStack(alignment: .leading, spacing: 10)
                {
                    Text("Tips")
                        .font(.title3.bold())

                    Text("• Use a straight top-down photo")
                    Text("• Avoid glare and heavy shadows")
                    Text("• We’ll estimate centering only, not the full final grade")
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding()
        }
        .navigationTitle("Home")
    }
}

#Preview
{
    NavigationStack
    {
        HomeView()
    }
}
