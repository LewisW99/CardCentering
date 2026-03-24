//
//  CenteringMeasurementView.swift
//  CardCentering
//
//  Created by Lewis Williams on 24/03/2026.
//
import SwiftUI

struct CenteringMeasurementView: View
{
    @EnvironmentObject private var checkSession: CheckSession

    @State private var cardName = ""
    @State private var showSaveSuccess = false

    private var frontSummary: SideCenteringSummary
    {
        ACEScoringService.summary(for: checkSession.frontMeasurement)
    }

    private var backSummary: SideCenteringSummary
    {
        ACEScoringService.summary(for: checkSession.backMeasurement)
    }

    private var estimatedScore: Int
    {
        ACEScoringService.estimatedScore(front: checkSession.frontMeasurement, back: checkSession.backMeasurement)
    }

    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 24)
            {
                summaryCard
                saveCardSection
                measurementSection(for: .front)
                measurementSection(for: .back)
            }
            .padding()
        }
        .navigationTitle("Measure")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Saved", isPresented: $showSaveSuccess)
        {
            Button("OK", role: .cancel) { }
        }
        message:
        {
            Text("Your check has been saved to History.")
        }
    }
}

private extension CenteringMeasurementView
{
    var summaryCard: some View
    {
        VStack(alignment: .leading, spacing: 14)
        {
            HStack(alignment: .center)
            {
                VStack(alignment: .leading, spacing: 6)
                {
                    Text("Estimated ACE Centering Score")
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    Text("\(estimatedScore) / 10")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundStyle(scoreColor(for: estimatedScore))
                }

                Spacer()

                Circle()
                    .fill(scoreColor(for: estimatedScore))
                    .frame(width: 28, height: 28)
            }

            Text(ACEScoringService.scoreDescription(for: estimatedScore))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Divider()

            resultRow(title: "Front L / R Ratio", value: frontSummary.horizontal.formatted)
            resultRow(title: "Front T / B Ratio", value: frontSummary.vertical.formatted)
            resultRow(title: "Back L / R Ratio", value: backSummary.horizontal.formatted)
            resultRow(title: "Back T / B Ratio", value: backSummary.vertical.formatted)

            Divider()

            thicknessRow(title: "Front Thicknesses", measurement: checkSession.frontMeasurement)
            thicknessRow(title: "Back Thicknesses", measurement: checkSession.backMeasurement)

            Button(role: .destructive)
            {
                checkSession.resetMeasurements()
            }
            label:
            {
                Label("Reset Measurements", systemImage: "arrow.counterclockwise")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.12))
                    .foregroundStyle(.red)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    var saveCardSection: some View
    {
        VStack(alignment: .leading, spacing: 14)
        {
            Text("Save to History")
                .font(.title3.bold())

            TextField("Enter card name", text: $cardName)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .padding()
                .background(Color(.tertiarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14))

            Button
            {
                let didSave = checkSession.saveCurrentCheck(cardName: cardName, estimatedScore: estimatedScore)

                if didSave
                {
                    cardName = ""
                    showSaveSuccess = true
                }
            }
            label:
            {
                Label("Save Check", systemImage: "tray.and.arrow.down.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(canSave ? Color.blue : Color.gray.opacity(0.35))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .disabled(!canSave)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    var canSave: Bool
    {
        !cardName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        checkSession.hasFrontImage &&
        checkSession.hasBackImage
    }

    func measurementSection(for side: CheckSession.Side) -> some View
    {
        let image = checkSession.image(for: side)

        return VStack(alignment: .leading, spacing: 16)
        {
            Text("\(side.rawValue) Measurement")
                .font(.title3.bold())

            if let image
            {
                MeasurementEditorCard(
                    title: side.rawValue,
                    image: image,
                    measurement: binding(for: side)
                )
            }
            else
            {
                Text("No \(side.rawValue.lowercased()) image available.")
                    .foregroundStyle(.secondary)
            }
        }
    }

    func binding(for side: CheckSession.Side) -> Binding<MeasurementValues>
    {
        Binding
        {
            checkSession.measurement(for: side)
        }
        set:
        {
            newValue in
            checkSession.updateMeasurement(newValue, for: side)
        }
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

    func thicknessRow(title: String, measurement: MeasurementValues) -> some View
    {
        HStack(alignment: .top)
        {
            Text(title)
                .foregroundStyle(.secondary)

            Spacer()

            VStack(alignment: .trailing, spacing: 4)
            {
                Text("L \(percent(measurement.left))  R \(percent(measurement.right))")
                Text("T \(percent(measurement.top))  B \(percent(measurement.bottom))")
            }
            .font(.caption.monospacedDigit())
            .fontWeight(.semibold)
        }
    }

    func percent(_ value: Double) -> String
    {
        String(format: "%.1f%%", value * 100)
    }

    func scoreColor(for score: Int) -> Color
    {
        let clamped = min(max(Double(score), 1.0), 10.0)
        let progress = (clamped - 1.0) / 9.0
        let hue = 0.0 + (0.33 * progress)
        return Color(hue: hue, saturation: 0.85, brightness: 0.95)
    }
}

private struct MeasurementEditorCard: View
{
    let title: String
    let image: UIImage
    @Binding var measurement: MeasurementValues

    @State private var leftStart: Double?
    @State private var rightStart: Double?
    @State private var topStart: Double?
    @State private var bottomStart: Double?

    var body: some View
    {
        VStack(alignment: .leading, spacing: 16)
        {
            overlayPreview
            liveReadout
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

private extension MeasurementEditorCard
{
    var overlayPreview: some View
    {
        GeometryReader
        {
            geometry in

            let width = geometry.size.width
            let height = geometry.size.height

            let innerX = width * measurement.left
            let innerY = height * measurement.top
            let innerWidth = width * max(0.1, 1.0 - measurement.left - measurement.right)
            let innerHeight = height * max(0.1, 1.0 - measurement.top - measurement.bottom)
            let rightX = innerX + innerWidth
            let bottomY = innerY + innerHeight

            ZStack
            {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: width, height: height)
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                Color.black.opacity(0.32)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .mask(
                        ZStack
                        {
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color.white)

                            RoundedRectangle(cornerRadius: 12)
                                .frame(width: innerWidth, height: innerHeight)
                                .position(x: innerX + innerWidth / 2, y: innerY + innerHeight / 2)
                                .blendMode(.destinationOut)
                        }
                        .compositingGroup()
                    )

                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.white.opacity(0.9), lineWidth: 3)

                // Inner border lines the user drags directly
                Rectangle()
                    .fill(Color.green)
                    .frame(width: 3, height: innerHeight)
                    .position(x: innerX, y: innerY + innerHeight / 2)

                Rectangle()
                    .fill(Color.green)
                    .frame(width: 3, height: innerHeight)
                    .position(x: rightX, y: innerY + innerHeight / 2)

                Rectangle()
                    .fill(Color.green)
                    .frame(width: innerWidth, height: 3)
                    .position(x: innerX + innerWidth / 2, y: innerY)

                Rectangle()
                    .fill(Color.green)
                    .frame(width: innerWidth, height: 3)
                    .position(x: innerX + innerWidth / 2, y: bottomY)

                // Touch zones for dragging - invisible but large
                Color.clear
                    .contentShape(Rectangle())
                    .frame(width: 44, height: max(innerHeight + 40, 80))
                    .position(x: innerX, y: innerY + innerHeight / 2)
                    .gesture(
                        DragGesture()
                            .onChanged
                            {
                                value in
                                if leftStart == nil { leftStart = measurement.left }

                                let start = leftStart ?? measurement.left
                                let proposed = start + (value.translation.width / width)
                                measurement.left = clampedBorderValue(for: proposed, opposing: measurement.right)
                            }
                            .onEnded
                            {
                                _ in
                                leftStart = nil
                            }
                    )

                Color.clear
                    .contentShape(Rectangle())
                    .frame(width: 44, height: max(innerHeight + 40, 80))
                    .position(x: rightX, y: innerY + innerHeight / 2)
                    .gesture(
                        DragGesture()
                            .onChanged
                            {
                                value in
                                if rightStart == nil { rightStart = measurement.right }

                                let start = rightStart ?? measurement.right
                                let proposed = start - (value.translation.width / width)
                                measurement.right = clampedBorderValue(for: proposed, opposing: measurement.left)
                            }
                            .onEnded
                            {
                                _ in
                                rightStart = nil
                            }
                    )

                Color.clear
                    .contentShape(Rectangle())
                    .frame(width: max(innerWidth + 40, 80), height: 44)
                    .position(x: innerX + innerWidth / 2, y: innerY)
                    .gesture(
                        DragGesture()
                            .onChanged
                            {
                                value in
                                if topStart == nil { topStart = measurement.top }

                                let start = topStart ?? measurement.top
                                let proposed = start + (value.translation.height / height)
                                measurement.top = clampedBorderValue(for: proposed, opposing: measurement.bottom)
                            }
                            .onEnded
                            {
                                _ in
                                topStart = nil
                            }
                    )

                Color.clear
                    .contentShape(Rectangle())
                    .frame(width: max(innerWidth + 40, 80), height: 44)
                    .position(x: innerX + innerWidth / 2, y: bottomY)
                    .gesture(
                        DragGesture()
                            .onChanged
                            {
                                value in
                                if bottomStart == nil { bottomStart = measurement.bottom }

                                let start = bottomStart ?? measurement.bottom
                                let proposed = start - (value.translation.height / height)
                                measurement.bottom = clampedBorderValue(for: proposed, opposing: measurement.top)
                            }
                            .onEnded
                            {
                                _ in
                                bottomStart = nil
                            }
                    )

                VStack
                {
                    HStack
                    {
                        Text(title)
                            .font(.headline)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.black.opacity(0.55))
                            .foregroundStyle(.white)
                            .clipShape(Capsule())

                        Spacer()
                    }

                    Spacer()
                }
                .padding(12)
            }
        }
        .frame(height: 420)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    var liveReadout: some View
    {
        let summary = ACEScoringService.summary(for: measurement)

        return VStack(alignment: .leading, spacing: 10)
        {
            Text("Live Readout")
                .font(.headline)

            HStack
            {
                readoutPill(title: "L / R Ratio", value: summary.horizontal.formatted)
                readoutPill(title: "T / B Ratio", value: summary.vertical.formatted)
            }

            HStack
            {
                readoutPill(title: "Left Thickness", value: percent(measurement.left))
                readoutPill(title: "Right Thickness", value: percent(measurement.right))
            }

            HStack
            {
                readoutPill(title: "Top Thickness", value: percent(measurement.top))
                readoutPill(title: "Bottom Thickness", value: percent(measurement.bottom))
            }

            Text("Drag the green border lines directly.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    func readoutPill(title: String, value: String) -> some View
    {
        VStack(alignment: .leading, spacing: 4)
        {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.headline)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    func percent(_ value: Double) -> String
    {
        String(format: "%.1f%%", value * 100)
    }

    func clampedBorderValue(for proposed: Double, opposing: Double) -> Double
    {
        let maxValue = min(0.35, 0.90 - opposing)
        return min(max(proposed, 0.02), maxValue)
    }
}

#Preview
{
    let session = CheckSession()
    session.frontImage = UIImage(systemName: "photo")
    session.backImage = UIImage(systemName: "photo")

    return NavigationStack
    {
        CenteringMeasurementView()
            .environmentObject(session)
    }
}
