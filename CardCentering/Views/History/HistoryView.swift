//
//  HistoryView.swift
//  CardCentering
//
//  Created by Lewis Williams on 24/03/2026.
//
import SwiftUI

struct HistoryView: View
{
    @EnvironmentObject private var checkSession: CheckSession

    var body: some View
    {
        Group
        {
            if checkSession.savedChecks.isEmpty
            {
                emptyState
            }
            else
            {
                historyList
            }
        }
        .navigationTitle("History")
    }
}

private extension HistoryView
{
    var emptyState: some View
    {
        VStack(spacing: 16)
        {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 56))
                .foregroundStyle(.orange)

            Text("No Saved Checks Yet")
                .font(.title2.bold())

            Text("Save a measured card and it will appear here.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    var historyList: some View
    {
        List
        {
            ForEach(checkSession.savedChecks)
            {
                savedCheck in

                NavigationLink
                {
                    SavedCheckDetailView(savedCheck: savedCheck)
                }
                label:
                {
                    SavedCheckRow(savedCheck: savedCheck)
                }
            }
            .onDelete(perform: checkSession.deleteSavedChecks)
        }
        .listStyle(.insetGrouped)
    }
}

private struct SavedCheckRow: View
{
    let savedCheck: SavedCheck

    var body: some View
    {
        HStack(spacing: 14)
        {
            RoundedRectangle(cornerRadius: 10)
                .fill(scoreColor(for: savedCheck.estimatedScore))
                .frame(width: 12)

            VStack(alignment: .leading, spacing: 6)
            {
                Text(savedCheck.cardName)
                    .font(.headline)

                Text(savedCheck.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(savedCheck.estimatedScore)")
                .font(.title3.bold())
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(scoreColor(for: savedCheck.estimatedScore))
                .clipShape(Circle())
        }
        .padding(.vertical, 4)
    }

    func scoreColor(for score: Int) -> Color
    {
        let clamped = min(max(Double(score), 1.0), 10.0)
        let progress = (clamped - 1.0) / 9.0
        let hue = 0.0 + (0.33 * progress)
        return Color(hue: hue, saturation: 0.85, brightness: 0.95)
    }
}

private struct SavedCheckDetailView: View
{
    @EnvironmentObject private var checkSession: CheckSession

    let savedCheck: SavedCheck

    private var frontSummary: SideCenteringSummary
    {
        ACEScoringService.summary(for: savedCheck.frontMeasurement)
    }

    private var backSummary: SideCenteringSummary
    {
        ACEScoringService.summary(for: savedCheck.backMeasurement)
    }

    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                headerCard
                imageSection(title: "Front", image: checkSession.frontImage(for: savedCheck))
                imageSection(title: "Back", image: checkSession.backImage(for: savedCheck))
                measurementCard
            }
            .padding()
        }
        .navigationTitle(savedCheck.cardName)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension SavedCheckDetailView
{
    var headerCard: some View
    {
        VStack(alignment: .leading, spacing: 12)
        {
            HStack
            {
                VStack(alignment: .leading, spacing: 6)
                {
                    Text(savedCheck.cardName)
                        .font(.title2.bold())

                    Text(savedCheck.createdAt.formatted(date: .abbreviated, time: .shortened))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text("\(savedCheck.estimatedScore) / 10")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(scoreColor(for: savedCheck.estimatedScore))
                    .clipShape(Capsule())
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    func imageSection(title: String, image: UIImage?) -> some View
    {
        VStack(alignment: .leading, spacing: 10)
        {
            Text(title)
                .font(.headline)

            ZStack
            {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.secondarySystemBackground))

                if let image
                {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(8)
                }
                else
                {
                    Text("Image unavailable")
                        .foregroundStyle(.secondary)
                }
            }
            .frame(height: 220)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    var measurementCard: some View
    {
        VStack(alignment: .leading, spacing: 12)
        {
            Text("Measurement Summary")
                .font(.headline)

            resultRow(title: "Front L / R", value: frontSummary.horizontal.formatted)
            resultRow(title: "Front T / B", value: frontSummary.vertical.formatted)
            resultRow(title: "Back L / R", value: backSummary.horizontal.formatted)
            resultRow(title: "Back T / B", value: backSummary.vertical.formatted)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    func resultRow(title: String, value: String) -> some View
    {
        HStack
        {
            Text(title)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .fontWeight(.semibold)
        }
    }

    func scoreColor(for score: Int) -> Color
    {
        let clamped = min(max(Double(score), 1.0), 10.0)
        let progress = (clamped - 1.0) / 9.0
        let hue = 0.0 + (0.33 * progress)
        return Color(hue: hue, saturation: 0.85, brightness: 0.95)
    }
}

#Preview
{
    NavigationStack
    {
        HistoryView()
            .environmentObject(CheckSession())
    }
}
