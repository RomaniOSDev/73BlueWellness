import SwiftUI
import StoreKit

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                BWColor.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header Illustration
                        ZStack {
                            Circle()
                                .fill(BWColor.accentPrimary.opacity(0.1))
                                .frame(width: 120, height: 120)
                            
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 60))
                                .foregroundColor(BWColor.accentPrimary)
                        }
                        .padding(.top, 20)
                        
                        VStack(spacing: 16) {
                            settingsButton(title: "Rate our App", icon: "star.fill", color: .orange) {
                                rateApp()
                            }
                            
                            settingsButton(title: "Privacy Policy", icon: "doc.text.fill", color: .blue) {
                                openURL("https://www.termsfeed.com/live/745a63ba-5f2c-41b6-b82e-d3378f1b26c4")
                            }
                            
                            settingsButton(title: "Terms of Use", icon: "scroll.fill", color: .green) {
                                openURL("https://www.termsfeed.com/live/76482216-f67c-41a0-91d4-7cdc630b22d8")
                            }
                        }
                        .padding(.horizontal)
                        
                        VStack(spacing: 8) {
                            Text("Blue Wellness")
                                .font(.headline)
                                .foregroundColor(BWColor.accentSecondary)
                            
                            Text("Version 1.0.0")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 40)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(BWColor.accentPrimary)
                }
            }
        }
    }
    
    private func settingsButton(title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.opacity(0.1))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: icon)
                        .foregroundColor(color)
                }
                
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(20)
            .withVolume(radius: 4, y: 2)
        }
    }
    
    private func openURL(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
    
    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}
