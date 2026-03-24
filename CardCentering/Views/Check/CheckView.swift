//
//  CheckView.swift
//  CardCentering
//
//  Created by Lewis Williams on 24/03/2026.
//
import SwiftUI
import PhotosUI

struct CheckView: View
{
    @EnvironmentObject private var checkSession: CheckSession

    @State private var activeCameraSide: CheckSession.Side?
    @State private var showingCamera = false

    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 24)
            {
                headerSection
                workflowSection
                captureSection
                previewSection
                nextStepSection
            }
            .padding()
        }
        .navigationTitle("Check")
        .sheet(isPresented: $showingCamera)
        {
            if let activeCameraSide
            {
                CameraPicker
                {
                    image in
                    checkSession.setImage(image, for: activeCameraSide)
                    showingCamera = false
                }
                onCancel:
                {
                    showingCamera = false
                }
                .ignoresSafeArea()
            }
        }
    }
}

private extension CheckView
{
    var headerSection: some View
    {
        VStack(alignment: .leading, spacing: 10)
        {
            Text("New Centering Check")
                .font(.largeTitle.bold())

            Text("Add a clean front and back image first. Then manually drag the visible inner borders to estimate the ACE centering score.")
                .foregroundStyle(.secondary)
        }
    }

    var workflowSection: some View
    {
        VStack(alignment: .leading, spacing: 16)
        {
            Text("Workflow")
                .font(.title3.bold())

            workflowStep(
                number: 1,
                title: "Add Front Photo",
                subtitle: "Use camera or library",
                isComplete: checkSession.hasFrontImage
            )

            workflowStep(
                number: 2,
                title: "Add Back Photo",
                subtitle: "Use camera or library",
                isComplete: checkSession.hasBackImage
            )

            workflowStep(
                number: 3,
                title: "Drag Borders",
                subtitle: "Move the inner frame edges directly",
                isComplete: checkSession.isReadyForNextStep
            )
        }
    }

    var captureSection: some View
    {
        VStack(alignment: .leading, spacing: 16)
        {
            Text("Capture")
                .font(.title3.bold())

            sideActionCard(for: .front)
            sideActionCard(for: .back)

            Button(role: .destructive)
            {
                checkSession.reset()
            }
            label:
            {
                Label("Reset Entire Check", systemImage: "trash")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.12))
                    .foregroundStyle(.red)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .disabled(!checkSession.hasFrontImage && !checkSession.hasBackImage)
        }
    }

    var previewSection: some View
    {
        VStack(alignment: .leading, spacing: 16)
        {
            Text("Preview")
                .font(.title3.bold())

            imageCard(title: "Front", image: checkSession.frontImage)
            imageCard(title: "Back", image: checkSession.backImage)
        }
    }

    var nextStepSection: some View
    {
        VStack(alignment: .leading, spacing: 14)
        {
            Text("Next Step")
                .font(.title3.bold())

            statusRow(title: "Front photo added", isComplete: checkSession.hasFrontImage)
            statusRow(title: "Back photo added", isComplete: checkSession.hasBackImage)

            NavigationLink
            {
                CenteringMeasurementView()
            }
            label:
            {
                Label("Measure Centering", systemImage: "slider.horizontal.3")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(checkSession.isReadyForNextStep ? Color.green : Color.gray.opacity(0.35))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .disabled(!checkSession.isReadyForNextStep)

            if !checkSession.isReadyForNextStep
            {
                Text("Add both sides first to unlock the border-drag measurement screen.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    func sideActionCard(for side: CheckSession.Side) -> some View
    {
        let imageExists = checkSession.image(for: side) != nil
        let pickerBinding = side == .front ? $checkSession.frontPickerItem : $checkSession.backPickerItem

        return VStack(alignment: .leading, spacing: 12)
        {
            HStack
            {
                VStack(alignment: .leading, spacing: 4)
                {
                    Text("\(side.rawValue) Image")
                        .font(.headline)

                    Text(imageExists ? "Photo added and ready to measure" : "No photo added yet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: imageExists ? "checkmark.circle.fill" : "circle.dashed")
                    .font(.title3)
                    .foregroundStyle(imageExists ? .green : .secondary)
            }

            HStack(spacing: 12)
            {
                Button
                {
                    activeCameraSide = side
                    showingCamera = true
                }
                label:
                {
                    Label("Camera", systemImage: "camera")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                PhotosPicker(selection: pickerBinding, matching: .images, photoLibrary: .shared())
                {
                    Label("Library", systemImage: "photo.on.rectangle")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.indigo)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }

            if imageExists
            {
                Button(role: .destructive)
                {
                    checkSession.clearImage(for: side)
                }
                label:
                {
                    Label("Remove \(side.rawValue)", systemImage: "trash")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.red.opacity(0.10))
                        .foregroundStyle(.red)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    func workflowStep(number: Int, title: String, subtitle: String, isComplete: Bool) -> some View
    {
        HStack(alignment: .top, spacing: 14)
        {
            ZStack
            {
                Circle()
                    .fill(isComplete ? Color.green : Color.blue.opacity(0.15))
                    .frame(width: 34, height: 34)

                if isComplete
                {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.white)
                        .font(.headline)
                }
                else
                {
                    Text("\(number)")
                        .font(.headline)
                        .foregroundStyle(.blue)
                }
            }

            VStack(alignment: .leading, spacing: 4)
            {
                Text(title)
                    .font(.headline)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    func imageCard(title: String, image: UIImage?) -> some View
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
                    VStack(spacing: 8)
                    {
                        Image(systemName: "photo")
                            .font(.system(size: 36))
                            .foregroundStyle(.secondary)

                        Text("No \(title.lowercased()) image selected")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(height: 220)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    func statusRow(title: String, isComplete: Bool) -> some View
    {
        HStack(spacing: 10)
        {
            Image(systemName: isComplete ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isComplete ? .green : .secondary)

            Text(title)
                .foregroundStyle(.primary)
        }
    }
}

#Preview
{
    NavigationStack
    {
        CheckView()
            .environmentObject(CheckSession())
    }
}
