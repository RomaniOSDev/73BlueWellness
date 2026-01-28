import SwiftUI
import Combine

final class ProfileViewModel: ObservableObject {
    @Published var profile: UserProfile

    init(storage: UserProfileStorage = .shared) {
        self.storage = storage
        self.profile = storage.profile
    }

    private let storage: UserProfileStorage

    func save() {
        storage.updateProfile(profile)
    }
}

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ProfileViewModel()

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Goal")) {
                    Picker("Focus", selection: $viewModel.profile.goal) {
                        ForEach(UserProfile.GoalType.allCases) { goal in
                            Text(goal.displayName).tag(goal)
                        }
                    }
                }

                Section(header: Text("Preferred style")) {
                    Picker("Style", selection: $viewModel.profile.preferredStyle) {
                        ForEach(SwimWorkout.SwimStyle.allCases) { style in
                            Text(style.displayName).tag(style)
                        }
                    }
                }
            }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.save()
                        dismiss()
                    }
                }
            }
        }
    }
}

