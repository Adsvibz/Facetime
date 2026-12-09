import Foundation
import UIKit

@MainActor
final class CallQueue: ObservableObject {
    @Published var numbers: [String] = []
    @Published var currentIndex: Int = 0
    @Published var isPaused = false
    @Published var isStopped = true
    @Published var draft = ""
    @Published var statusMessage = "Paste numbers to create your queue."

    private let storageKey = "facequeue.savedNumbers"

    init() {
        numbers = UserDefaults.standard.stringArray(forKey: storageKey) ?? []
        if !numbers.isEmpty {
            isStopped = false
            statusMessage = "Queue restored."
        }
    }

    var currentNumber: String? {
        guard numbers.indices.contains(currentIndex) else { return nil }
        return numbers[currentIndex]
    }

    var completedCount: Int {
        min(currentIndex, numbers.count)
    }

    var progress: Double {
        guard !numbers.isEmpty else { return 0 }
        return Double(completedCount) / Double(numbers.count)
    }

    func importDraft() {
        let parsed = parseNumbers(draft)
        guard !parsed.isEmpty else {
            statusMessage = "No valid phone numbers found."
            return
        }
        numbers = parsed
        currentIndex = 0
        isPaused = false
        isStopped = false
        persist()
        statusMessage = "\(parsed.count) numbers added to the queue."
    }

    func appendDraft() {
        let parsed = parseNumbers(draft)
        guard !parsed.isEmpty else {
            statusMessage = "No valid phone numbers found."
            return
        }
        let existing = Set(numbers)
        let newNumbers = parsed.filter { !existing.contains($0) }
        numbers.append(contentsOf: newNumbers)
        persist()
        statusMessage = "\(newNumbers.count) new numbers added."
    }

    private func parseNumbers(_ text: String) -> [String] {
        let separators = CharacterSet.newlines.union(.init(charactersIn: ",;\t "))
        let tokens = text.components(separatedBy: separators)
        var seen = Set<String>()
        return tokens.compactMap { token in
            let cleaned = token.filter { $0.isNumber || $0 == "+" }
            guard !cleaned.isEmpty else { return nil }
            let normalized = cleaned.hasPrefix("00") ? "+" + String(cleaned.dropFirst(2)) : cleaned
            guard normalized.filter(\.isNumber).count >= 7 else { return nil }
            let value = String(normalized)
            guard seen.insert(value).inserted else { return nil }
            return value
        }
    }

    func callCurrent() {
        guard !isStopped, !isPaused, let number = currentNumber else {
            statusMessage = "Resume or start the queue before calling."
            return
        }

        // FaceTime Audio URL scheme opens an audio-only FaceTime call.
        // iOS may show a confirmation or chooser depending on device/settings.
        guard let encoded = number.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "facetime-audio://\(encoded)") else {
            statusMessage = "Could not create a FaceTime link for this number."
            return
        }

        UIApplication.shared.open(url, options: [:]) { success in
            Task { @MainActor in
                self.statusMessage = success
                    ? "Opened FaceTime for \(number). Return here and tap Next when ready."
                    : "iOS couldn't open FaceTime for this number."
            }
        }
    }

    func next() {
        guard !numbers.isEmpty else { return }
        guard !isStopped else {
            statusMessage = "Start the queue first."
            return
        }
        if currentIndex < numbers.count - 1 {
            currentIndex += 1
            statusMessage = "Ready for the next number."
        } else {
            currentIndex = numbers.count
            isStopped = true
            isPaused = false
            statusMessage = "Queue completed."
        }
    }

    func pause() {
        guard !isStopped else { return }
        isPaused = true
        statusMessage = "Queue paused."
    }

    func resume() {
        guard !numbers.isEmpty else { return }
        if currentIndex >= numbers.count {
            currentIndex = 0
        }
        isStopped = false
        isPaused = false
        statusMessage = "Queue resumed."
    }

    func stop() {
        isStopped = true
        isPaused = false
        currentIndex = 0
        statusMessage = "Queue stopped and reset to the first number."
    }

    func remove(at offsets: IndexSet) {
        let removedBeforeCurrent = offsets.filter { $0 < currentIndex }.count
        for index in offsets.sorted(by: >) {
            numbers.remove(at: index)
        }
        currentIndex = max(0, currentIndex - removedBeforeCurrent)
        if currentIndex >= numbers.count, !numbers.isEmpty {
            currentIndex = numbers.count - 1
        }
        if numbers.isEmpty {
            currentIndex = 0
            isStopped = true
        }
        persist()
    }

    func clear() {
        numbers = []
        currentIndex = 0
        isPaused = false
        isStopped = true
        persist()
        statusMessage = "Queue cleared."
    }

    private func persist() {
        UserDefaults.standard.set(numbers, forKey: storageKey)
    }
}
