import SwiftUI

struct MeditationsTabView: View {
    @StateObject private var viewModel = MeditationViewModel()
    @State private var selectedMeditation: Meditation?

    var body: some View {
        NavigationView {
            ZStack {
                BWColor.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(viewModel.meditations) { meditation in
                            Button {
                                selectedMeditation = meditation
                            } label: {
                                MeditationCard(meditation: meditation)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Meditations")
            .sheet(item: $selectedMeditation) { meditation in
                MeditationDetailView(meditation: meditation)
            }
        }
    }
}

struct MeditationCard: View {
    let meditation: Meditation

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image(meditation.associatedPhoto.imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 220)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [.black.opacity(0.1), .black.opacity(0.7)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .background(Color.black.opacity(0.1))
                .cornerRadius(20)

            VStack(alignment: .leading, spacing: 8) {
                Text(meditation.title)
                    .font(.title2.weight(.semibold))
                    .foregroundColor(.white)

                Text("\(meditation.durationMinutes) min · Swimming meditation")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))

                Text(meditation.description)
                    .font(.footnote)
                    .foregroundColor(.white.opacity(0.9))
                    .lineLimit(2)

                HStack {
                    Spacer()
                    HStack(spacing: 8) {
                        Image(systemName: "eye")
                        Text("Open practice")
                    }
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(meditation.themeColor.opacity(0.9))
                    .foregroundColor(.white)
                    .cornerRadius(20)
                }
            }
            .padding()
        }
        .withVolume(radius: 12, y: 6)
    }
}

// MARK: - Detail visual meditation

struct MeditationDetailView: View {
    let meditation: Meditation
    @Environment(\.dismiss) private var dismiss
    @State private var stepIndex: Int = 0
    @State private var animateBreath: Bool = false

    // Fallbacks when JSON has no steps yet
    private var stepsCount: Int {
        max(meditation.steps.count, 1)
    }

    private var currentStepText: String {
        if let step = meditation.steps[safe: stepIndex]?.text {
            return step
        }
        // fallback: use main description as single-step practice
        return meditation.description
    }

    private var currentBreath: (inhale: Int, exhale: Int)? {
        guard let step = meditation.steps[safe: stepIndex],
              let inhale = step.inhaleSeconds,
              let exhale = step.exhaleSeconds else {
            return nil
        }
        return (inhale, exhale)
    }

    var body: some View {
        ZStack {
            Image(meditation.associatedPhoto.imageName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .ignoresSafeArea(edges: [.top, .bottom])
                .blur(radius: 14)

            Color.black.opacity(0.35)
                .ignoresSafeArea(edges: [.top, .bottom])

            VStack {
                ScrollView {
                    VStack(spacing: 16) {
                        Spacer().frame(height: 32)

                        Text(meditation.title)
                            .font(.title2.weight(.bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)

                        Text("\(meditation.durationMinutes) min visual practice")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.9))
                            .frame(maxWidth: .infinity, alignment: .center)

                        Image(meditation.associatedPhoto.imageName)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 220)
                            .clipped()
                            .cornerRadius(20)

                        // Breathing circle (only when step has inhale/exhale)
                        if let breath = currentBreath {
                            let total = Double(breath.inhale + breath.exhale)
                            Circle()
                                .strokeBorder(Color.white.opacity(0.8), lineWidth: 2)
                                .frame(width: 80, height: 80)
                                .scaleEffect(animateBreath ? 1.0 : 0.7)
                                .opacity(animateBreath ? 1.0 : 0.6)
                                .onAppear {
                                    withAnimation(.easeInOut(duration: total).repeatForever(autoreverses: true)) {
                                        animateBreath = true
                                    }
                                }
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Step \(stepIndex + 1) of \(stepsCount)")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(meditation.themeColor)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            Text(currentStepText)
                                .font(.body)
                                .foregroundColor(.primary)
                                .padding()
                                .background(.ultraThinMaterial)
                                .cornerRadius(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        Spacer().frame(height: 16)
                    }
                    .padding(.horizontal, 20)
                }
                .scrollIndicators(.hidden)
            }
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 16) {
                Button {
                    if stepIndex > 0 { stepIndex -= 1 }
                } label: {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.white.opacity(stepIndex > 0 ? 0.9 : 0.3))
                    .foregroundColor(.primary)
                    .cornerRadius(14)
                }
                .disabled(stepIndex == 0)

                Button {
                    if stepIndex < (stepsCount - 1) {
                        stepIndex += 1
                    } else {
                        dismiss()
                    }
                } label: {
                    HStack {
                        Text(stepIndex < stepsCount - 1 ? "Next" : "Close")
                        Image(systemName: "chevron.right")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(meditation.themeColor)
                    .foregroundColor(.white)
                    .cornerRadius(14)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
            .background(Color.black.opacity(0.25).ignoresSafeArea(edges: .bottom))
        }
    }
}

// MARK: - Safe index helper

private extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

