#if os(iOS) || os(macOS)
import XCTest
import AVFoundation
@testable import RoastMate

/// iOS 27 stops the app when the speech model gets anything but 16-bit integer
/// samples. Build 33's first draft passed the microphone's floats straight on.
final class MicBufferConverterTests: XCTestCase {
    private let speech = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 16_000, channels: 1, interleaved: false)!

    /// One second of a 440 Hz tone in tap-sized buffers, as a microphone sends it.
    private func convertOneSecond(rate: Double, channels: AVAudioChannelCount) throws -> [Int16] {
        let mic = try XCTUnwrap(AVAudioFormat(standardFormatWithSampleRate: rate, channels: channels))
        let converter = try XCTUnwrap(MicBufferConverter(from: mic, to: speech))
        var samples: [Int16] = []
        var sent = 0
        while sent < Int(rate) {
            let count = min(4096, Int(rate) - sent)
            let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: mic, frameCapacity: 4096))
            buffer.frameLength = AVAudioFrameCount(count)
            for channel in 0..<Int(channels) {
                for i in 0..<count {
                    buffer.floatChannelData![channel][i] = 0.5 * Float(sin(2 * .pi * 440 * Double(sent + i) / rate))
                }
            }
            sent += count
            guard let out = converter.convert(buffer) else { continue }
            XCTAssertEqual(out.format.commonFormat, .pcmFormatInt16)
            XCTAssertEqual(out.format.sampleRate, 16_000)
            samples += UnsafeBufferPointer(start: out.int16ChannelData![0], count: Int(out.frameLength))
        }
        return samples
    }

    func testMicrophoneFormatsBecome16BitSpeechAudioWithoutGaps() throws {
        for (rate, channels) in [(48_000.0, 1), (48_000.0, 2), (44_100.0, 1), (24_000.0, 1), (16_000.0, 1)] {
            let samples = try convertOneSecond(rate: rate, channels: AVAudioChannelCount(channels))
            let label = "\(rate) Hz, \(channels) ch"
            XCTAssertEqual(Double(samples.count), 16_000, accuracy: 100, label)
            XCTAssertEqual(Double(samples.map { abs(Int($0)) }.max() ?? 0), 16_384, accuracy: 700, label)
            let crossings = zip(samples, samples.dropFirst()).filter { ($0 < 0) != ($1 < 0) }.count
            XCTAssertEqual(Double(crossings), 880, accuracy: 12, "a dropped or repeated buffer changes the tone: \(label)")
        }
    }
}
#endif
