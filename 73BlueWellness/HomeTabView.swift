import SwiftUI

struct HomeTabView: View {
    @Binding var selectedTab: Int

    private var dailyPhoto: GirlPhoto {
        GirlPhoto.allCases.randomElement() ?? .girl1
    }

    private var dailyAffirmation: String {
        [
            "Water welcomes every version of you.",
            "Every lap is a soft conversation with your body.",
            "You do not have to be fast to belong in the lane.",
            "Blue moments today will feed your calm tomorrow.",
            "You are allowed to rest, float and simply breathe."
        ].randomElement() ?? "Blue is a place to come home to yourself."
    }

    @State private var showingSettings = false

    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                ZStack {
                    // ... existing code ...
                    // Background image with blur
                    Image(dailyPhoto.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .ignoresSafeArea()
                        .blur(radius: 18)

                    Color.black.opacity(0.35)
                        .ignoresSafeArea()

                    ScrollView {
                        VStack(spacing: 24) {
                            // App title
                            HStack {
                                Spacer()
                                VStack(spacing: 8) {
                                    Text("Blue Wellness")
                                        .font(.largeTitle.weight(.bold))
                                        .foregroundColor(.white)
                                    Text("Swim for body and soul")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.9))
                                }
                                Spacer()
                                Button {
                                    showingSettings = true
                                } label: {
                                    Image(systemName: "gearshape.fill")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                        .padding(10)
                                        .background(Circle().fill(Color.white.opacity(0.12)))
                                }
                            }
                            .padding(.top, 32)
                            .frame(maxWidth: .infinity)

                            // Hero card with photo & affirmation
                            ZStack(alignment: .bottomLeading) {
                                Image(dailyPhoto.imageName)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 260)
                                    .frame(maxWidth: geometry.size.width - 40)
                                    .clipped()
                                    .cornerRadius(24)

                                LinearGradient(
                                    colors: [.clear, Color.black.opacity(0.6)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .cornerRadius(24)

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Today's blue moment")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.white.opacity(0.8))

                                Text(dailyAffirmation)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding()
                        }
                        .frame(maxWidth: geometry.size.width - 40)
                        .withVolume(radius: 15, y: 8)

                        // Quick actions
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Where do you want to dive today?")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.white.opacity(0.9))

                                VStack(spacing: 12) {
                                    HomeQuickActionButton(
                                        title: "Track a swim",
                                        subtitle: "Drops, distance, mood",
                                        icon: "drop.fill",
                                        color: BWColor.accentPrimary
                                    ) {
                                        selectedTab = 1
                                    }

                                    HomeQuickActionButton(
                                        title: "Start a meditation",
                                        subtitle: "Visual calm before or after water",
                                        icon: "sparkles.tv",
                                        color: BWColor.accentSecondary
                                    ) {
                                        selectedTab = 2
                                    }

                                    HomeQuickActionButton(
                                        title: "Read an article",
                                        subtitle: "Learn technique, health and stories",
                                        icon: "book.pages",
                                        color: Color.white.opacity(0.9)
                                    ) {
                                        selectedTab = 3
                                    }

                                    HomeQuickActionButton(
                                        title: "Write to your diary",
                                        subtitle: "Capture today's blue mood",
                                        icon: "moon.stars.fill",
                                        color: Color.white.opacity(0.3)
                                    ) {
                                        selectedTab = 4
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity)

                            Spacer(minLength: 24)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 32)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
        }
    }
}

private struct HomeQuickActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 40, height: 40)
                    Image(systemName: icon)
                        .foregroundColor(color == Color.white.opacity(0.9) ? BWColor.accentSecondary : .white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.12))
                    .background(Blur(style: .systemUltraThinMaterialDark).opacity(0.1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .cornerRadius(16)
            .withVolume(radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }
}

struct Blur: UIViewRepresentable {
    var style: UIBlurEffect.Style = .systemMaterial
    func makeUIView(context: Context) -> UIVisualEffectView {
        return UIVisualEffectView(effect: UIBlurEffect(style: style))
    }
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: style)
    }
}

