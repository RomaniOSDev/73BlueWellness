import SwiftUI

struct ChallengesView: View {
    @StateObject private var viewModel = ChallengeViewModel()

    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.challenges) { challenge in
                    ChallengeRow(challenge: challenge)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Challenges")
        }
    }
}

private struct ChallengeRow: View {
    let challenge: Challenge

    private var progressFraction: Double {
        guard challenge.targetValue > 0 else { return 0 }
        return min(1.0, Double(challenge.progress) / Double(challenge.targetValue))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                if let photo = challenge.associatedPhoto {
                    Image(photo.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(BWColor.accentPrimary.opacity(0.3), lineWidth: 1))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(challenge.title)
                        .font(.headline)
                    
                    if challenge.isCompleted {
                        Text("Completed")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(BWColor.accentPrimary)
                    }
                }

                Spacer()
            }

            Text(challenge.description)
                .font(.subheadline)
                .foregroundColor(.secondary)

            ProgressView(value: progressFraction) {
                HStack {
                    Text("\(challenge.progress) / \(challenge.targetValue)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(Int(progressFraction * 100))%")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(BWColor.accentPrimary)
                }
            }
            .tint(BWColor.accentPrimary)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .withVolume(radius: 6, y: 3)
        .padding(.vertical, 4)
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
    }
}

