import SwiftUI
import Foundation

struct ContentView: View {
    @EnvironmentObject private var queue: CallQueue

    private var canCall: Bool {
        !queue.isStopped && !queue.isPaused && queue.currentNumber != nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header
                    inputCard
                    currentCard
                    controls
                    queueList
                    status
                }
                .padding()
            }
            .background(Color(red: 0.035, green: 0.045, blue: 0.07))
            .navigationBarHidden(true)
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("FACEQUEUE")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .tracking(2.5)
                    .foregroundStyle(.cyan)
                Text("FaceTime Auto Queue")
                    .font(.system(size: 27, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            Spacer()
            Image(systemName: "phone.arrow.up.right.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 17))
        }
        .padding(.top, 10)
    }

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ADD PHONE NUMBERS")
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(.secondary)

            TextEditor(text: $queue.draft)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 105)
                .padding(10)
                .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
                .overlay(alignment: .topLeading) {
                    if queue.draft.isEmpty {
                        Text("+201234567890\n+966501234567\nOne number per line, or paste a list")
                            .foregroundStyle(.white.opacity(0.3))
                            .font(.subheadline)
                            .padding(.leading, 15)
                            .padding(.top, 18)
                            .allowsHitTesting(false)
                    }
                }

            HStack(spacing: 10) {
                Button {
                    queue.importDraft()
                } label: {
                    Label("Replace queue", systemImage: "arrow.down.doc.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())

                Button {
                    queue.appendDraft()
                } label: {
                    Label("Add more", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SecondaryButtonStyle())
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 22))
    }

    private var currentCard: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Text("CURRENT CONTACT")
                    .font(.caption.weight(.bold))
                    .tracking(1.1)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(queue.numbers.isEmpty ? "0 / 0" : "\(min(queue.currentIndex + 1, queue.numbers.count)) / \(queue.numbers.count)")
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.cyan)
            }

            Text(queue.currentNumber ?? "No number selected")
                .font(.system(size: 23, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .opacity(queue.currentNumber == nil ? 0.5 : 1)
                .minimumScaleFactor(0.7)
                .lineLimit(1)

            ProgressView(value: queue.progress)
                .tint(.cyan)

            Button {
                queue.callCurrent()
            } label: {
                Label("Open FaceTime", systemImage: "video.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(!canCall)
            .opacity(canCall ? 1 : 0.45)
        }
        .padding(18)
        .background(
            LinearGradient(colors: [Color.cyan.opacity(0.16), Color.blue.opacity(0.08)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 22)
        )
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.cyan.opacity(0.2), lineWidth: 1))
    }

    private var controls: some View {
        HStack(spacing: 10) {
            Button {
                queue.next()
            } label: {
                Label("Next", systemImage: "forward.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle())
            .disabled(queue.numbers.isEmpty || queue.isStopped)

            Button {
                queue.isPaused ? queue.resume() : queue.pause()
            } label: {
                Label(queue.isPaused ? "Resume" : "Pause",
                      systemImage: queue.isPaused ? "play.fill" : "pause.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle())
            .disabled(queue.numbers.isEmpty || queue.isStopped)

            Button {
                queue.stop()
            } label: {
                Image(systemName: "stop.fill")
                    .frame(width: 52, height: 48)
            }
            .buttonStyle(DestructiveButtonStyle())
            .disabled(queue.numbers.isEmpty)
        }
    }

    private var queueList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("CALL QUEUE")
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Clear") { queue.clear() }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.red.opacity(0.9))
                    .disabled(queue.numbers.isEmpty)
            }

            if queue.numbers.isEmpty {
                Text("Your numbers will appear here.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 22)
            } else {
                ForEach(Array(queue.numbers.enumerated()), id: \.offset) { index, number in
                    HStack(spacing: 12) {
                        Text(String(format: "%02d", index + 1))
                            .font(.caption.monospacedDigit().weight(.bold))
                            .foregroundStyle(.secondary)
                            .frame(width: 30, height: 30)
                            .background(Color.white.opacity(0.07), in: Circle())

                        Text(number)
                            .font(.system(.subheadline, design: .rounded).weight(.medium))
                            .foregroundStyle(.white)
                        Spacer()
                        if index < queue.currentIndex {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                        } else if index == queue.currentIndex {
                            Text("CURRENT")
                                .font(.system(size: 9, weight: .bold))
                                .tracking(0.8)
                                .foregroundStyle(.cyan)
                        } else {
                            Circle().fill(Color.white.opacity(0.18)).frame(width: 7, height: 7)
                        }
                    }
                    .padding(.vertical, 5)
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 22))
    }

    private var status: some View {
        Text(queue.statusMessage)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color.black)
            .background(Color.cyan, in: RoundedRectangle(cornerRadius: 14))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.vertical, 15)
            .background(Color.white.opacity(configuration.isPressed ? 0.13 : 0.075),
                        in: RoundedRectangle(cornerRadius: 14))
    }
}

struct DestructiveButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.white)
            .background(Color.red.opacity(configuration.isPressed ? 0.8 : 0.65),
                        in: RoundedRectangle(cornerRadius: 14))
    }
}
