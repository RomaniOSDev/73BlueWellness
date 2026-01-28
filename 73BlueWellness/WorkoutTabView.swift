import SwiftUI

struct WorkoutTabView: View {
    @StateObject private var viewModel = WorkoutTrackerViewModel()
    @State private var isPresentingNewWorkout = false
    @State private var isPresentingChallenges = false
    @State private var isPresentingProfile = false

    var body: some View {
        NavigationView {
            ZStack {
                BWColor.background.ignoresSafeArea()

                VStack {
                    if !viewModel.workouts.isEmpty {
                        WorkoutSummaryHeader(workouts: viewModel.workouts)
                            .padding(.horizontal)
                            .padding(.top, 8)
                    }

                    if viewModel.workouts.isEmpty {
                        VStack(spacing: 16) {
                            Text("Track your swims")
                                .font(.title2.weight(.semibold))
                                .foregroundColor(BWColor.accentSecondary)
                            Text("Add your first workout to see your blue drops grow.")
                                .font(.subheadline)
                                .multilineTextAlignment(.center)
                                .foregroundColor(.gray)
                        }
                        .padding()
                    } else {
                        List {
                            ForEach(viewModel.workouts) { workout in
                                HStack(spacing: 16) {
                                    Circle()
                                        .fill(dropColor(for: workout))
                                        .frame(width: dropSize(for: workout), height: dropSize(for: workout))
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white, lineWidth: 2)
                                        )
                                        .shadow(color: dropColor(for: workout).opacity(0.4), radius: 4, x: 0, y: 2)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(workout.style.displayName)
                                            .font(.headline)
                                        Text("\(workout.distanceMeters) m · \(workout.durationMinutes) min")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                        Text(dateString(from: workout.date))
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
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
                        .listStyle(.plain)
                    }
                }
            }
            .navigationTitle("Swimming")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        isPresentingProfile = true
                    } label: {
                        Image(systemName: "person.crop.circle")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isPresentingNewWorkout = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(BWColor.accentPrimary)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isPresentingChallenges = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "flag.2.crossed")
                            Text("Challenges")
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $isPresentingNewWorkout) {
            NewWorkoutView { workout in
                viewModel.addWorkout(workout)
            }
        }
        .sheet(isPresented: $isPresentingChallenges) {
            ChallengesView()
        }
        .sheet(isPresented: $isPresentingProfile) {
            ProfileView()
        }
    }

    private func dropSize(for workout: SwimWorkout) -> CGFloat {
        let base: CGFloat = 24
        let scale = min(CGFloat(workout.distanceMeters) / 500.0, 3.0)
        return base + base * scale
    }

    private func dropColor(for workout: SwimWorkout) -> Color {
        guard let mood = workout.mood else {
            return BWColor.accentPrimary
        }
        switch mood {
        case .energetic, .joyful:
            return BWColor.accentPrimary
        case .calm, .tired:
            return BWColor.accentSecondary
        }
    }

    private func dateString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct WorkoutSummaryHeader: View {
    let workouts: [SwimWorkout]

    private var totalDistance: Int {
        workouts.reduce(0) { $0 + $1.distanceMeters }
    }

    private var totalMinutes: Int {
        workouts.reduce(0) { $0 + $1.durationMinutes }
    }

    private var thisWeekDistance: Int {
        let cal = Calendar.current
        guard let weekAgo = cal.date(byAdding: .day, value: -7, to: Date()) else { return 0 }
        return workouts
            .filter { $0.date >= weekAgo }
            .reduce(0) { $0 + $1.distanceMeters }
    }

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("This week")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(thisWeekDistance) m")
                    .font(.headline)
                Text("\(workouts.count) sessions")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("Total distance")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(totalDistance) m")
                    .font(.headline)
                Text("\(totalMinutes) min in water")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white)
        )
        .withVolume(radius: 10, y: 5)
    }
}

// MARK: - New workout form

struct NewWorkoutView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var date = Date()
    @State private var style: SwimWorkout.SwimStyle = .freestyle
    @State private var distanceText: String = ""
    @State private var durationText: String = ""
    @State private var mood: SwimWorkout.MoodType? = nil
    @State private var notes: String = ""
    @State private var location: SwimWorkout.Location = .pool
    @State private var tagsText: String = ""

    let onSave: (SwimWorkout) -> Void

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Session")) {
                    DatePicker("Date and time", selection: $date)

                    Picker("Style", selection: $style) {
                        ForEach(SwimWorkout.SwimStyle.allCases) { style in
                            Text(style.displayName).tag(style)
                        }
                    }

                    TextField("Distance (m)", text: $distanceText)
                        .keyboardType(.numberPad)

                    TextField("Duration (min)", text: $durationText)
                        .keyboardType(.numberPad)
                }

                Section(header: Text("Location")) {
                    Picker("Location", selection: $location) {
                        ForEach(SwimWorkout.Location.allCases) { loc in
                            Text(loc.displayName).tag(loc)
                        }
                    }

                    TextField("Tags (comma separated)", text: $tagsText)
                }

                Section(header: Text("Mood")) {
                    Picker("How did you feel?", selection: Binding(
                        get: { mood ?? .energetic },
                        set: { mood = $0 }
                    )) {
                        ForEach(SwimWorkout.MoodType.allCases) { mood in
                            Text(mood.displayName).tag(mood)
                        }
                    }
                }

                Section(header: Text("Notes")) {
                    TextEditor(text: $notes)
                        .frame(minHeight: 80)
                }
            }
            .navigationTitle("New workout")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard
                            let distance = Int(distanceText),
                            let duration = Int(durationText)
                        else { return }

                        let tags = tagsText
                            .split(separator: ",")
                            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                            .filter { !$0.isEmpty }

                        let workout = SwimWorkout(
                            date: date,
                            style: style,
                            distanceMeters: distance,
                            durationMinutes: duration,
                            mood: mood,
                            notes: notes.isEmpty ? nil : notes,
                            location: location,
                            tags: tags
                        )

                        onSave(workout)
                        dismiss()
                    }
                    .disabled(Int(distanceText) == nil || Int(durationText) == nil)
                }
            }
        }
    }
}

