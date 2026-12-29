import AVFoundation
import Foundation

@MainActor
public final class SpeechService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var meterTimer: Timer?
    private var tempRecordingURL: URL?

    @Published public var isSpeaking: Bool = false
    @Published public var isRecording: Bool = false
    @Published public var isPlayingRecording: Bool = false
    @Published public var hasRecording: Bool = false
    @Published public var micPermissionDenied: Bool = false
    @Published public var waveformLevels: [Float] = Array(repeating: 0.15, count: 28)
    @Published public var recordingDuration: TimeInterval = 0
    public var onUtteranceFinished: (() -> Void)?

    public override init() {
        super.init()
        synthesizer.delegate = self
    }

    public func speak(_ text: String, language: String = "en-US", rateMultiplier: Double = 1.0, onFinished: (() -> Void)? = nil) {
        stopSpeaking()
        self.onUtteranceFinished = onFinished
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        let baseRate = Double(AVSpeechUtteranceDefaultSpeechRate)
        utterance.rate = Float(min(max(baseRate * rateMultiplier, 0.35), 0.65))
        isSpeaking = true
        synthesizer.speak(utterance)
    }

    public func stopSpeaking() {
        onUtteranceFinished = nil
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }

    public nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            let cb = self.onUtteranceFinished
            self.onUtteranceFinished = nil
            cb?()
        }
    }

    public func startRecording() {
        stopSpeaking()
        stopPlayback()
        let status = AVCaptureDevice.authorizationStatus(for: .audio)
        switch status {
        case .denied, .restricted:
            micPermissionDenied = true
            return
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .audio) { [weak self] granted in
                Task { @MainActor in
                    guard let self else { return }
                    if granted {
                        self.beginRecordingSession()
                    } else {
                        self.micPermissionDenied = true
                    }
                }
            }
        case .authorized:
            micPermissionDenied = false
            beginRecordingSession()
        @unknown default:
            return
        }
    }

    private func beginRecordingSession() {
        cleanupTempRecording()
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("septem_shadow_\(UUID().uuidString).m4a")
        tempRecordingURL = url
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 22050,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.medium.rawValue
        ]
        do {
            recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder?.isMeteringEnabled = true
            recorder?.record()
            isRecording = true
            hasRecording = false
            recordingDuration = 0
            waveformLevels = Array(repeating: 0.12, count: 28)
            meterTimer?.invalidate()
            meterTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
                Task { @MainActor in
                    guard let self, let rec = self.recorder, rec.isRecording else { return }
                    rec.updateMeters()
                    let db = rec.averagePower(forChannel: 0)
                    let norm = max(0.08, min(1.0, (db + 52) / 52))
                    self.waveformLevels.removeFirst()
                    self.waveformLevels.append(norm)
                    self.recordingDuration = rec.currentTime
                }
            }
        } catch {
            isRecording = false
        }
    }

    public func stopRecording() {
        meterTimer?.invalidate()
        meterTimer = nil
        recorder?.stop()
        recorder = nil
        isRecording = false
        hasRecording = tempRecordingURL.map { FileManager.default.fileExists(atPath: $0.path) } ?? false
    }

    public func playRecording() {
        guard let url = tempRecordingURL, FileManager.default.fileExists(atPath: url.path) else { return }
        stopSpeaking()
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.play()
            isPlayingRecording = true
            DispatchQueue.main.asyncAfter(deadline: .now() + (player?.duration ?? 0.5) + 0.1) { [weak self] in
                self?.isPlayingRecording = false
            }
        } catch {
            isPlayingRecording = false
        }
    }

    public func stopPlayback() {
        player?.stop()
        player = nil
        isPlayingRecording = false
    }

    public func stopAllAndCleanup() {
        stopSpeaking()
        if isRecording { stopRecording() }
        stopPlayback()
        cleanupTempRecording()
    }

    private func cleanupTempRecording() {
        if let url = tempRecordingURL {
            try? FileManager.default.removeItem(at: url)
            tempRecordingURL = nil
        }
        hasRecording = false
    }
}
