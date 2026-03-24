//
//  CheckSession.swift
//  CardCentering
//
//  Created by Lewis Williams on 24/03/2026.
//
import SwiftUI
import PhotosUI
import Combine

struct MeasurementValues: Equatable, Codable
{
    var left: Double = 0.10
    var right: Double = 0.10
    var top: Double = 0.10
    var bottom: Double = 0.10
}

struct SavedCheck: Identifiable, Codable, Equatable
{
    let id: UUID
    let cardName: String
    let createdAt: Date
    let estimatedScore: Int

    let frontMeasurement: MeasurementValues
    let backMeasurement: MeasurementValues

    let frontImageFilename: String
    let backImageFilename: String
}

@MainActor
final class CheckSession: ObservableObject
{
    enum Side: String, CaseIterable
    {
        case front = "Front"
        case back = "Back"
    }

    @Published var frontImage: UIImage?
    @Published var backImage: UIImage?

    @Published var frontMeasurement = MeasurementValues()
    @Published var backMeasurement = MeasurementValues()

    @Published var savedChecks: [SavedCheck] = []

    @Published var frontPickerItem: PhotosPickerItem?
    {
        didSet
        {
            guard let frontPickerItem else { return }

            Task
            {
                await loadImage(from: frontPickerItem, for: .front)
            }
        }
    }

    @Published var backPickerItem: PhotosPickerItem?
    {
        didSet
        {
            guard let backPickerItem else { return }

            Task
            {
                await loadImage(from: backPickerItem, for: .back)
            }
        }
    }

    private let savedChecksKey = "saved_checks_v1"

    init()
    {
        loadSavedChecks()
    }

    var hasFrontImage: Bool { frontImage != nil }
    var hasBackImage: Bool { backImage != nil }
    var isReadyForNextStep: Bool { hasFrontImage && hasBackImage }

    func image(for side: Side) -> UIImage?
    {
        side == .front ? frontImage : backImage
    }

    func setImage(_ image: UIImage, for side: Side)
    {
        switch side
        {
            case .front: frontImage = image
            case .back: backImage = image
        }
    }

    func measurement(for side: Side) -> MeasurementValues
    {
        side == .front ? frontMeasurement : backMeasurement
    }

    func updateMeasurement(_ measurement: MeasurementValues, for side: Side)
    {
        switch side
        {
            case .front: frontMeasurement = measurement
            case .back: backMeasurement = measurement
        }
    }

    func clearImage(for side: Side)
    {
        switch side
        {
            case .front:
                frontImage = nil
                frontPickerItem = nil
                frontMeasurement = MeasurementValues()

            case .back:
                backImage = nil
                backPickerItem = nil
                backMeasurement = MeasurementValues()
        }
    }

    func resetMeasurements()
    {
        frontMeasurement = MeasurementValues()
        backMeasurement = MeasurementValues()
    }

    func reset()
    {
        frontImage = nil
        backImage = nil
        frontPickerItem = nil
        backPickerItem = nil
        frontMeasurement = MeasurementValues()
        backMeasurement = MeasurementValues()
    }

    func saveCurrentCheck(cardName: String, estimatedScore: Int) -> Bool
    {
        guard let frontImage,
              let backImage else
        {
            return false
        }

        let trimmedName = cardName.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else
        {
            return false
        }

        let id = UUID()

        let frontFilename = "\(id.uuidString)_front.jpg"
        let backFilename = "\(id.uuidString)_back.jpg"

        guard saveImage(frontImage, filename: frontFilename),
              saveImage(backImage, filename: backFilename) else
        {
            return false
        }

        let savedCheck = SavedCheck(
            id: id,
            cardName: trimmedName,
            createdAt: Date(),
            estimatedScore: estimatedScore,
            frontMeasurement: frontMeasurement,
            backMeasurement: backMeasurement,
            frontImageFilename: frontFilename,
            backImageFilename: backFilename
        )

        savedChecks.insert(savedCheck, at: 0)
        persistSavedChecks()
        return true
    }

    func deleteSavedChecks(at offsets: IndexSet)
    {
        let itemsToDelete = offsets.map { savedChecks[$0] }

        for item in itemsToDelete
        {
            deleteImageIfNeeded(filename: item.frontImageFilename)
            deleteImageIfNeeded(filename: item.backImageFilename)
        }

        savedChecks.remove(atOffsets: offsets)
        persistSavedChecks()
    }

    func frontImage(for savedCheck: SavedCheck) -> UIImage?
    {
        loadImageFromDisk(filename: savedCheck.frontImageFilename)
    }

    func backImage(for savedCheck: SavedCheck) -> UIImage?
    {
        loadImageFromDisk(filename: savedCheck.backImageFilename)
    }

    private func loadImage(from item: PhotosPickerItem, for side: Side) async
    {
        do
        {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else
            {
                return
            }

            setImage(image, for: side)
        }
        catch
        {
            print("Failed to load image for \(side.rawValue): \(error.localizedDescription)")
        }
    }

    private func persistSavedChecks()
    {
        do
        {
            let data = try JSONEncoder().encode(savedChecks)
            UserDefaults.standard.set(data, forKey: savedChecksKey)
        }
        catch
        {
            print("Failed to persist saved checks: \(error.localizedDescription)")
        }
    }

    private func loadSavedChecks()
    {
        guard let data = UserDefaults.standard.data(forKey: savedChecksKey) else
        {
            savedChecks = []
            return
        }

        do
        {
            savedChecks = try JSONDecoder().decode([SavedCheck].self, from: data)
        }
        catch
        {
            print("Failed to load saved checks: \(error.localizedDescription)")
            savedChecks = []
        }
    }

    private func saveImage(_ image: UIImage, filename: String) -> Bool
    {
        guard let data = image.jpegData(compressionQuality: 0.9) else
        {
            return false
        }

        let url = documentsDirectory().appendingPathComponent(filename)

        do
        {
            try data.write(to: url, options: .atomic)
            return true
        }
        catch
        {
            print("Failed to save image \(filename): \(error.localizedDescription)")
            return false
        }
    }

    private func loadImageFromDisk(filename: String) -> UIImage?
    {
        let url = documentsDirectory().appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    private func deleteImageIfNeeded(filename: String)
    {
        let url = documentsDirectory().appendingPathComponent(filename)

        if FileManager.default.fileExists(atPath: url.path)
        {
            try? FileManager.default.removeItem(at: url)
        }
    }

    private func documentsDirectory() -> URL
    {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
