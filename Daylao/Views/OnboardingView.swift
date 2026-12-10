import PhotosUI
import SwiftUI

struct OnboardingView: View {
    @Environment(AppState.self) private var state
    @Environment(\.dismiss) private var dismiss

    let isEditMode: Bool

    @State private var name: String = ""
    @State private var bio: String = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var avatarFilename: String?

    init(isEditMode: Bool = false) {
        self.isEditMode = isEditMode
    }

    var body: some View {
        let s = state.strings
        let accent = state.palette.accent

        NavigationStack {
            Form {
                if !isEditMode {
                    Section {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Daylao")
                                .font(.system(size: 36, weight: .bold, design: .serif))
                                .foregroundStyle(accent)
                            Text(s.tagline)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 6)
                    }
                    .listRowBackground(Color.clear)
                }

                Section {
                    HStack {
                        Spacer()
                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            ZStack(alignment: .bottomTrailing) {
                                if let filename = avatarFilename,
                                   let uiImg = AppState.loadImage(filename: filename) {
                                    Image(uiImage: uiImg)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 96, height: 96)
                                        .clipShape(Circle())
                                } else {
                                    Circle()
                                        .fill(accent.opacity(0.14))
                                        .frame(width: 96, height: 96)
                                        .overlay(
                                            Image(systemName: "person.fill")
                                                .font(.system(size: 38))
                                                .foregroundStyle(accent)
                                        )
                                }

                                Circle()
                                    .fill(accent)
                                    .frame(width: 30, height: 30)
                                    .overlay(
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 13))
                                            .foregroundStyle(.white)
                                    )
                            }
                        }
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }

                Section {
                    TextField(s.yourName, text: $name)
                        .textContentType(.name)
                    TextField(s.yourBio, text: $bio)
                }

                if !isEditMode {
                    Section {
                        Picker(s.language, selection: Binding(
                            get: { state.languageCode },
                            set: { state.languageCode = $0 }
                        )) {
                            Text("Türkçe").tag("tr")
                            Text("English").tag("en")
                        }
                        .pickerStyle(.segmented)
                    }
                }

                Section {
                    Button {
                        saveProfile()
                    } label: {
                        Text(isEditMode ? s.save : s.t("Başla", "Get Started"))
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(accent)
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle(isEditMode ? s.editProfile : "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isEditMode {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(s.cancel) { dismiss() }
                    }
                }
            }
            .onAppear {
                name = state.userName
                bio = state.userBio
                avatarFilename = state.avatarFilename
            }
            .onChange(of: selectedPhoto) { _, item in
                Task {
                    if let data = try? await item?.loadTransferable(type: Data.self),
                       let saved = AppState.saveImageData(data) {
                        await MainActor.run { avatarFilename = saved }
                    }
                }
            }
        }
    }

    private func saveProfile() {
        let s = state.strings
        state.userName = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? s.guestName : name.trimmingCharacters(in: .whitespacesAndNewlines)
        state.userBio = bio.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? s.defaultBio : bio.trimmingCharacters(in: .whitespacesAndNewlines)
        state.avatarFilename = avatarFilename
        state.isSetupDone = true
        if isEditMode { dismiss() }
    }
}
