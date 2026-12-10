import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct DaylaoBackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data = Data()) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        self.data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

struct ProfileView: View {
    @Environment(AppState.self) private var state
    @Environment(\.modelContext) private var context
    @Query(sort: \DailyEntry.date, order: .forward) private var entries: [DailyEntry]

    @State private var showEditProfile = false
    @State private var showPinSetup = false
    @State private var pinInput = ""
    @State private var recoveryQ = ""
    @State private var recoveryA = ""
    @State private var pinError: String?

    @State private var shareURL: URL?
    @State private var showShare = false
    @State private var showFileExporter = false
    @State private var showFileImporter = false
    @State private var backupDocument = DaylaoBackupDocument()
    @State private var toastMessage: String?

    var body: some View {
        let s = state.strings
        let accent = state.palette.accent
        let name = state.userName.isEmpty ? s.guestName : state.userName
        let bio = state.userBio.isEmpty ? s.defaultBio : state.userBio

        NavigationStack {
            Form {
                // Profile Card
                Section {
                    Button { showEditProfile = true } label: {
                        HStack(spacing: 14) {
                            if let file = state.avatarFilename, let img = AppState.loadImage(filename: file) {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 58, height: 58)
                                    .clipShape(Circle())
                            } else {
                                Circle()
                                    .fill(accent.opacity(0.15))
                                    .frame(width: 58, height: 58)
                                    .overlay(
                                        Text(String(name.prefix(1)).uppercased())
                                            .font(.title2.bold())
                                            .foregroundStyle(accent)
                                    )
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(name).font(.headline).foregroundStyle(.primary)
                                Text(bio).font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                }

                // Appearance
                Section(s.appearanceSection) {
                    Picker(s.themeMode, selection: Binding(
                        get: { state.appearance },
                        set: { state.appearance = $0 }
                    )) {
                        ForEach(DaylaoAppearance.allCases) { mode in
                            Text(mode.title(isTr: s.isTr)).tag(mode)
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text(s.colorPalette).font(.subheadline)
                        HStack(spacing: 16) {
                            ForEach(DaylaoPalette.allCases) { palette in
                                let isSel = state.palette == palette
                                Button {
                                    state.palette = palette
                                } label: {
                                    VStack(spacing: 5) {
                                        Circle()
                                            .fill(palette.accent)
                                            .frame(width: 36, height: 36)
                                            .overlay {
                                                if isSel {
                                                    Image(systemName: "checkmark")
                                                        .font(.caption.bold())
                                                        .foregroundStyle(.white)
                                                }
                                            }
                                        Text(palette.displayName(isTr: s.isTr))
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.vertical, 4)

                    Picker(s.language, selection: Binding(
                        get: { state.languageCode },
                        set: { state.languageCode = $0 }
                    )) {
                        Text("Türkçe").tag("tr")
                        Text("English").tag("en")
                    }
                }

                // Preferences & Security
                Section(s.preferencesSection) {
                    Toggle(isOn: Binding(
                        get: { state.reminderEnabled },
                        set: { enabled in
                            state.reminderEnabled = enabled
                            Task {
                                if enabled {
                                    _ = await NotificationService.scheduleDaily(at: state.reminderDate, strings: s)
                                } else {
                                    NotificationService.cancelDaily()
                                }
                            }
                        }
                    )) {
                        Label(s.dailyReminder, systemImage: "bell.badge.fill")
                    }
                    .tint(accent)

                    if state.reminderEnabled {
                        DatePicker(
                            s.reminderTime,
                            selection: Binding(
                                get: { state.reminderDate },
                                set: { newDate in
                                    state.reminderDate = newDate
                                    Task { _ = await NotificationService.scheduleDaily(at: newDate, strings: s) }
                                }
                            ),
                            displayedComponents: .hourAndMinute
                        )
                    }

                    Toggle(isOn: Binding(
                        get: { state.isLockEnabled },
                        set: { enabled in
                            if enabled {
                                pinInput = ""
                                recoveryQ = state.recoveryQuestion
                                recoveryA = ""
                                pinError = nil
                                showPinSetup = true
                            } else {
                                state.isLockEnabled = false
                            }
                        }
                    )) {
                        Label(s.faceIdPinLock, systemImage: "faceid")
                    }
                    .tint(accent)

                    Picker(selection: Binding(
                        get: { state.goalDuration },
                        set: { state.goalDuration = $0 }
                    )) {
                        ForEach([7, 14, 21, 30], id: \.self) { d in
                            Text("\(d) \(s.daysUnit)").tag(d)
                        }
                    } label: {
                        Label(s.habitGoal, systemImage: "flag.fill")
                    }
                }

                // Data & Native Files Export/Import
                Section(s.dataSection) {
                    Button {
                        exportPDF(s: s)
                    } label: {
                        Label(s.exportPdf, systemImage: "doc.richtext.fill")
                    }

                    Button {
                        prepareJSONExport()
                    } label: {
                        Label(s.exportJson, systemImage: "folder.badge.plus")
                    }

                    Button {
                        showFileImporter = true
                    } label: {
                        Label(s.importJson, systemImage: "arrow.down.doc")
                    }
                }

                Section {
                    HStack {
                        Spacer()
                        Text("Daylao for iOS • v1.2.0 Liquid Glass")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(.bottom, 76)
                }
                .listRowBackground(Color.clear)
            }
            .scrollContentBackground(.hidden)
            .background(DaylaoAmbientBackground(palette: state.palette))
            .navigationTitle(s.tabProfile)
            .sheet(isPresented: $showEditProfile) {
                OnboardingView(isEditMode: true)
            }
            .sheet(isPresented: $showPinSetup) {
                NavigationStack {
                    Form {
                        Section {
                            SecureField("1234", text: $pinInput)
                                .keyboardType(.numberPad)
                            TextField(s.recoveryQuestionPlaceholder, text: $recoveryQ)
                            TextField(s.recoveryAnswerPlaceholder, text: $recoveryA)
                            if let pinError {
                                Text(pinError).font(.footnote).foregroundStyle(.red)
                            }
                        }
                    }
                    .navigationTitle(s.createPinTitle)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button(s.cancel) { showPinSetup = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button(s.save) {
                                let digits = pinInput.filter(\.isNumber)
                                guard digits.count == 4 else {
                                    pinError = s.t("Lütfen 4 rakam gir.", "Please enter 4 digits.")
                                    return
                                }
                                state.pinCode = digits
                                state.recoveryQuestion = recoveryQ.trimmingCharacters(in: .whitespacesAndNewlines)
                                state.recoveryAnswer = recoveryA.trimmingCharacters(in: .whitespacesAndNewlines)
                                state.isLockEnabled = true
                                state.markUnlocked()
                                showPinSetup = false
                            }
                        }
                    }
                }
                .presentationDetents([.medium])
            }
            .fileExporter(
                isPresented: $showFileExporter,
                document: backupDocument,
                contentType: .json,
                defaultFilename: "Daylao_Backup"
            ) { result in
                if case .failure(let error) = result {
                    toastMessage = error.localizedDescription
                }
            }
            .fileImporter(
                isPresented: $showFileImporter,
                allowedContentTypes: [.json]
            ) { result in
                switch result {
                case .success(let url):
                    let granted = url.startAccessingSecurityScopedResource()
                    defer { if granted { url.stopAccessingSecurityScopedResource() } }
                    do {
                        let raw = try String(contentsOf: url, encoding: .utf8)
                        let count = try state.importBackupJSON(raw, context: context)
                        toastMessage = s.t("\(count) kayıt geri yüklendi!", "Restored \(count) entries!")
                    } catch {
                        toastMessage = error.localizedDescription
                    }
                case .failure(let error):
                    toastMessage = error.localizedDescription
                }
            }
            .sheet(isPresented: $showShare) {
                if let shareURL {
                    ShareSheet(items: [shareURL])
                }
            }
            .alert(toastMessage ?? "", isPresented: Binding(
                get: { toastMessage != nil },
                set: { if !$0 { toastMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    private func exportPDF(s: DaylaoStrings) {
        guard !entries.isEmpty else {
            toastMessage = s.emptyHome
            return
        }
        do {
            shareURL = try PdfExportService.buildMemoirPDF(entries: entries, userName: state.userName, strings: s)
            showShare = true
        } catch {
            toastMessage = error.localizedDescription
        }
    }

    private func prepareJSONExport() {
        do {
            let url = try state.exportBackupJSON(entries: entries)
            let data = try Data(contentsOf: url)
            backupDocument = DaylaoBackupDocument(data: data)
            showFileExporter = true
        } catch {
            toastMessage = error.localizedDescription
        }
    }
}
