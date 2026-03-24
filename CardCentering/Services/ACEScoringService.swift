//
//  ACEScoringService.swift
//  CardCentering
//
//  Created by Lewis Williams on 24/03/2026.
//
import Foundation

struct PairDisplay
{
    let dominant: Double
    let other: Double

    var formatted: String
    {
        "\(Self.percentString(dominant)) / \(Self.percentString(other))"
    }

    private static func percentString(_ value: Double) -> String
    {
        String(format: "%.1f", value * 100)
    }
}

struct SideCenteringSummary
{
    let horizontal: PairDisplay
    let vertical: PairDisplay

    var worstDominantRatio: Double
    {
        max(horizontal.dominant, vertical.dominant)
    }
}

enum ACEScoringService
{
    private struct Threshold
    {
        let score: Int
        let frontMax: Double
        let backMax: Double
    }

    private static let thresholds: [Threshold] =
    [
        .init(score: 10, frontMax: 0.60, backMax: 0.60),
        .init(score: 9, frontMax: 0.65, backMax: 0.70),
        .init(score: 8, frontMax: 0.70, backMax: 0.75),
        .init(score: 7, frontMax: 0.75, backMax: 0.80),
        .init(score: 6, frontMax: 0.80, backMax: 0.80),
        .init(score: 5, frontMax: 0.85, backMax: 0.85)
    ]

    static func summary(for measurement: MeasurementValues) -> SideCenteringSummary
    {
        .init(
            horizontal: pair(from: measurement.left, measurement.right),
            vertical: pair(from: measurement.top, measurement.bottom)
        )
    }

    static func estimatedScore(front: MeasurementValues, back: MeasurementValues) -> Int
    {
        let frontWorst = summary(for: front).worstDominantRatio
        let backWorst = summary(for: back).worstDominantRatio

        for threshold in thresholds
        {
            if frontWorst <= threshold.frontMax && backWorst <= threshold.backMax
            {
                return threshold.score
            }
        }

        return 4
    }

    static func scoreDescription(for score: Int) -> String
    {
        switch score
        {
            case 10: return "Excellent centering estimate"
            case 9: return "Very strong centering estimate"
            case 8: return "Strong centering estimate"
            case 7: return "Good centering estimate"
            case 6: return "Acceptable centering estimate"
            case 5: return "Borderline centering estimate"
            default: return "Off-centre estimate"
        }
    }

    private static func pair(from first: Double, _ second: Double) -> PairDisplay
    {
        let total = max(first + second, 0.0001)
        let firstRatio = first / total
        let secondRatio = second / total

        return .init(
            dominant: max(firstRatio, secondRatio),
            other: min(firstRatio, secondRatio)
        )
    }
}
