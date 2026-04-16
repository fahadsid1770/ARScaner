import SwiftUI
import UIKit
import Combine
import RealityKit
import Foundation

struct ScannerView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var library: ScanLibrary
    @State private var session = ObjectCaptureSession()
    @State private var currentScanID: String?
    @State private var currentFolder: URL?
    @State private var isProcessing = false
    @State private var progress: Double = 0.0
    @State private var passCount = 0
    @State private var capturedFrames = 0
    @State private var frameTimer: Timer?
    @State private var showNamePrompt = false
    @State private var pendingScan: ScanModel?
    @State private var newScanName = ""
    @State private var errorMessage: String?
    @State private var showError = false

    var body: some View {
        ZStack {
            ObjectCaptureView(session: session).ignoresSafeArea()
            VStack {
                topBar
                Spacer()
                bottomControls
            }
        }
        .onChange(of: session.state) { _, newState in handleStateChange(newState) }
        .alert("Error", isPresented: $showError) {
            Button("Reset") { resetSession() }
        } message: { Text(errorMessage ?? "An unknown error occurred.") }
        .sheet(isPresented: $showNamePrompt) { NamePromptSheet(name: $newScanName, onSave: savePendingScan) }
    }

    private var topBar: some View {
        HStack(alignment: .top) {
            Spacer()
            if session.state == .capturing {
                HStack(spacing: 5) {
                    Image(systemName: "photo.stack.fill").font(.caption)
                    Text("\(capturedFrames) frames").font(.caption).monospacedDigit()
                }.foregroundStyle(.white).padding(.horizontal, 12).padding(.vertical, 6)
                    .background(Capsule().fill(.black.opacity(0.55)))
            }
            Spacer()
            if session.state != .initializing && !isProcessing {
                OverlayButton(icon: "xmark.circle.fill") { resetSession() }
            }
        }.padding(.top, 60).padding(.horizontal, 20)
    }

    @ViewBuilder
    private var bottomControls: some View {
        VStack(spacing: 12) {
            if isProcessing {
                processingCard
            } else {
                switch session.state {
                case .initializing:
                    QualityBadge(quality: settings.captureQuality.rawValue, time: settings.captureQuality.estimatedTime)
                    ScanButton(label: "Start Session", color: .blue) { startSession() }
                    tipsCard
                case .ready:
                    ScanButton(label: "Detect Object", color: .orange) {
                        _ = session.startDetecting()
                        triggerHaptic(.medium)
                    }
                case .detecting:
                    InfoLabel(text: "Center the object inside the bounding box")
                    ScanButton(label: "Begin Capturing", color: .green) {
                        session.startCapturing()
                        triggerHaptic(.heavy)
                    }
                case .capturing:
                    if session.userCompletedScanPass {
                        multiPassControls
                    } else {
                        CaptureProgressStrip(capturedFrames: capturedFrames)
                        InfoLabel(text: "Walk slowly around the object...")
                    }
                default: EmptyView()
                }
            }
        }.padding(.bottom, 40).padding(.horizontal, 20)
    }

    private var multiPassControls: some View {
        VStack(spacing: 10) {
            InfoLabel(text: "Pass \(passCount) complete!")
            HStack(spacing: 14) {
                ScanButton(label: "Add Pass", color: .orange) {
                    session.beginNewScanPass()
                    passCount += 1
                    capturedFrames = 0
                    triggerHaptic(.medium)
                }
                ScanButton(label: "Finish & Build", color: .red) {
                    session.finish()
                    triggerHaptic(.heavy)
                }
            }
        }
    }

    private var processingCard: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                ProgressView().tint(.white)
                Text("Building model... \(Int(progress * 100))%").foregroundStyle(.white).bold()
            }
            ProgressView(value: progress).tint(.blue).frame(maxWidth: 300)
            Text("Keep the app open").font(.caption).foregroundStyle(.white.opacity(0.65))
        }.padding(18).background(RoundedRectangle(cornerRadius: 18).fill(.black.opacity(0.72))).padding(.horizontal, 24)
    }

    private var tipsCard: some View {
        let tips: [(String, String)] = [
            ("light.max", "Use bright, even lighting"),
            ("arrow.triangle.2.circlepath", "Orbit the object slowly"),
            ("cube.transparent", "Choose textured surfaces"),
            ("ruler", "Stay 30-60 cm away"),
            ("hand.raised", "Keep the object still"),
            ("repeat", "Use multiple passes for better results")
        ]
        return VStack(alignment: .leading, spacing: 12) {
            Text("Scanning Tips").font(.headline).foregroundStyle(.white)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(tips, id: \.0) { icon, text in
                        VStack(spacing: 8) {
                            Image(systemName: icon).font(.title2).foregroundStyle(.blue)
                            Text(text).font(.caption).foregroundStyle(.white.opacity(0.8)).multilineTextAlignment(.center)
                        }.frame(width: 80)
                    }
                }.padding(.horizontal, 8)
            }
        }.padding(16).background(RoundedRectangle(cornerRadius: 16).fill(.black.opacity(0.6))).padding(.horizontal, 20)
    }

    private func startSession() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let scanID = UUID().uuidString
        let dir = docs.appendingPathComponent("Scans/\(scanID)", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            currentScanID = scanID
            currentFolder = dir
            passCount = 1
            capturedFrames = 0
            session.start(imagesDirectory: dir)
            triggerHaptic(.light)
        } catch { triggerError("Failed to start: \(error.localizedDescription)") }
    }

    private func resetSession() {
        session.cancel()
        frameTimer?.invalidate()
        if let folder = currentFolder { try? FileManager.default.removeItem(at: folder) }
        session = ObjectCaptureSession()
        currentFolder = nil
        currentScanID = nil
        isProcessing = false
        progress = 0
        capturedFrames = 0
        passCount = 0
    }

    private func handleStateChange(_ state: ObjectCaptureSession.CaptureState) {
        switch state {
        case .capturing: startFrameCounter()
        case .completed:
            stopFrameCounter()
            if let id = currentScanID, let folder = currentFolder { buildModel(scanID: id, folder: folder) }
        case .failed(let error): stopFrameCounter(); triggerError(error.localizedDescription)
        default: break
        }
    }

    private func startFrameCounter() {
        frameTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            guard let folder = self.currentFolder else { return }
            let count = (try? FileManager.default.contentsOfDirectory(atPath: folder.path).filter { $0.hasSuffix(".heic") || $0.hasSuffix(".jpg") }.count) ?? 0
            Task { @MainActor in self.capturedFrames = count }
        }
    }

    private func stopFrameCounter() { frameTimer?.invalidate(); frameTimer = nil }

    private func buildModel(scanID: String, folder: URL) {
        isProcessing = true
        UIApplication.shared.isIdleTimerDisabled = true
        let outputURL = folder.appendingPathComponent("model.usdz")
        Task {
            do {
                let photoSession = try PhotogrammetrySession(input: folder, configuration: settings.captureQuality.sessionConfiguration)
                let request = PhotogrammetrySession.Request.modelFile(url: outputURL)
                try photoSession.process(requests: [request])
                for try await output in photoSession.outputs {
                    switch output {
                    case .requestProgress(_, let fraction): await MainActor.run { self.progress = fraction }
                    case .requestComplete:
                        let attrs = try? FileManager.default.attributesOfItem(atPath: outputURL.path)
                        let size = attrs?[.size] as? Int64 ?? 0
                        let model = ScanModel(id: scanID, name: "", dateCreated: Date(), fileSize: size, passCount: passCount)
                        await MainActor.run {
                            UIApplication.shared.isIdleTimerDisabled = false
                            self.isProcessing = false; self.progress = 0
                            self.pendingScan = model; self.newScanName = ""
                            self.showNamePrompt = true; self.session = ObjectCaptureSession()
                            self.triggerHaptic(.heavy)
                        }
                    case .requestError(_, let err):
                        await MainActor.run { UIApplication.shared.isIdleTimerDisabled = false; self.isProcessing = false; self.triggerError("Processing failed: \(err.localizedDescription)") }
                    default: break
                    }
                }
            } catch { await MainActor.run { UIApplication.shared.isIdleTimerDisabled = false; self.isProcessing = false; self.triggerError("Reconstruction error: \(error.localizedDescription)") } }
        }
    }

    private func savePendingScan() {
        guard var scan = pendingScan else { return }
        scan.name = newScanName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Scan \(library.scans.count + 1)" : newScanName
        library.addScan(scan)
        pendingScan = nil; newScanName = ""; showNamePrompt = false
    }

    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        guard settings.hapticsEnabled else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    private func triggerError(_ msg: String) { errorMessage = msg; showError = true }
}