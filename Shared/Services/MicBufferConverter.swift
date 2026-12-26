#if os(iOS) || os(macOS)
import AVFoundation

/// Turns microphone buffers into the format the speech model asks for.
/// `AnalyzerInput(buffer:)` stops the app for anything but 16-bit integer
/// samples (iOS 27), and the microphone delivers 48 kHz floats. The result is a
/// new buffer, so it outlives the tap callback (the engine reuses its own).
///
/// In `Shared/` so the unit tests can reach it; only the iOS voice code uses it.
///
/// `@unchecked Sendable`: only the tap calls `convert`, one buffer at a time.
final class MicBufferConverter: @unchecked Sendable {
    private let converter: AVAudioConverter

    /// nil when the microphone has no usable format, e.g. 0 Hz without a route.
    init?(from input: AVAudioFormat, to output: AVAudioFormat) {
        guard input.sampleRate > 0, input.channelCount > 0,
              let converter = AVAudioConverter(from: input, to: output) else { return nil }
        // Keeps the audio in step with the clock; costs quality in the first few samples.
        converter.primeMethod = .none
        self.converter = converter
    }

    func convert(_ buffer: AVAudioPCMBuffer) -> AVAudioPCMBuffer? {
        let ratio = converter.outputFormat.sampleRate / converter.inputFormat.sampleRate
        let capacity = AVAudioFrameCount((Double(buffer.frameLength) * ratio).rounded(.up)) + 1
        guard let output = AVAudioPCMBuffer(pcmFormat: converter.outputFormat,
                                            frameCapacity: capacity) else { return nil }
        nonisolated(unsafe) var pending: AVAudioPCMBuffer? = buffer
        let status = converter.convert(to: output, error: nil) { _, inputStatus in
            inputStatus.pointee = pending == nil ? .noDataNow : .haveData
            defer { pending = nil }
            return pending
        }
        return status == .error || output.frameLength == 0 ? nil : output
    }
}
#endif
