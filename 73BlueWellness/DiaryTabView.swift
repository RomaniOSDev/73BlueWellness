import SwiftUI

struct DiaryTabView: View {
    @StateObject private var viewModel = DiaryViewModel()
    @State private var selectedMood: SwimWorkout.MoodType = .calm
    @State private var noteText: String = ""
    @State private var selectedTags: Set<String> = []
    @State private var waterIntake: Double = 0.5 // liters
    
    private let availableTags = ["Peaceful", "Inspired", "Focused", "Tired", "Mindful", "Strong", "Grateful"]

    var body: some View {
        NavigationView {
            ZStack {
                BWColor.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Today by the water")
                                .font(.title2.weight(.bold))
                                .foregroundColor(BWColor.accentSecondary)

                            VStack(alignment: .leading, spacing: 12) {
                                Text("How's your mood?")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.secondary)
                                moodPicker
                            }

                            VStack(alignment: .leading, spacing: 12) {
                                Text("How do you feel?")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.secondary)
                                tagCloud
                            }

                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Water intake")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Text("\(Int(waterIntake * 1000)) ml")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(BWColor.accentPrimary)
                                }
                                Slider(value: $waterIntake, in: 0...3, step: 0.1)
                                    .tint(BWColor.accentPrimary)
                            }

                            VStack(alignment: .leading, spacing: 12) {
                                Text("Daily notes")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.secondary)
                                TextEditor(text: $noteText)
                                    .frame(minHeight: 100)
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color.white)
                                            .withVolume(radius: 4, y: 2)
                                    )
                            }

                            Button {
                                addEntry()
                            } label: {
                                HStack {
                                    Spacer()
                                    Text("Save entry")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .padding(.vertical, 14)
                                    Spacer()
                                }
                                .background(BWColor.accentPrimary)
                                .cornerRadius(18)
                                .withVolume(radius: 8, y: 4)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Color.white.opacity(0.5))
                                .background(.ultraThinMaterial)
                        )
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Wave of the month")
                                .font(.headline)
                                .foregroundColor(BWColor.accentSecondary)
                                .padding(.horizontal)

                            MoodWaveView(entries: viewModel.entries)
                                .frame(height: 140)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(24)
                                .withVolume(radius: 10, y: 5)
                                .padding(.horizontal)
                        }

                        VStack(alignment: .leading, spacing: 16) {
                            Text("Recent entries")
                                .font(.headline)
                                .foregroundColor(BWColor.accentSecondary)
                                .padding(.horizontal)

                            if viewModel.entries.isEmpty {
                                Text("No entries yet. Start by saving how you feel today.")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal)
                            } else {
                                VStack(spacing: 16) {
                                    ForEach(viewModel.entries.sorted(by: { $0.date > $1.date })) { entry in
                                        DiaryEntryCard(entry: entry)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        Spacer(minLength: 32)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Diary")
        }
    }

    private var moodPicker: some View {
        HStack(spacing: 12) {
            ForEach(SwimWorkout.MoodType.allCases) { mood in
                Button {
                    selectedMood = mood
                } label: {
                    VStack(spacing: 6) {
                        Text(moodEmoji(for: mood))
                            .font(.title2)
                        Text(mood.displayName)
                            .font(.caption2.weight(.bold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedMood == mood ? BWColor.accentPrimary : Color.white)
                    .foregroundColor(selectedMood == mood ? .white : .primary)
                    .cornerRadius(16)
                    .withVolume(radius: 4, y: 2)
                }
            }
        }
    }

    private var tagCloud: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(availableTags, id: \.self) { tag in
                    Button {
                        if selectedTags.contains(tag) {
                            selectedTags.remove(tag)
                        } else {
                            selectedTags.insert(tag)
                        }
                    } label: {
                        Text(tag)
                            .font(.caption.weight(.semibold))
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(selectedTags.contains(tag) ? BWColor.accentSecondary : Color.white)
                            .foregroundColor(selectedTags.contains(tag) ? .white : .primary)
                            .cornerRadius(20)
                            .withVolume(radius: 2, y: 1)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func moodEmoji(for mood: SwimWorkout.MoodType) -> String {
        switch mood {
        case .energetic: return "⚡️"
        case .calm: return "🌊"
        case .tired: return "😴"
        case .joyful: return "✨"
        }
    }

    private func addEntry() {
        guard !noteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !selectedTags.isEmpty else { return }
        viewModel.addEntry(
            date: Date(),
            mood: selectedMood,
            note: noteText,
            tags: Array(selectedTags),
            waterIntake: Int(waterIntake * 1000)
        )
        noteText = ""
        selectedTags = []
        waterIntake = 0.5
    }
}

struct DiaryEntryCard: View {
    let entry: DiaryEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(moodEmoji(for: entry.mood))
                    .font(.title3)
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.mood.displayName)
                        .font(.headline)
                    Text(shortDate(entry.date))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if entry.waterIntake > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "drop.fill")
                            .foregroundColor(BWColor.accentPrimary)
                        Text("\(entry.waterIntake)ml")
                            .font(.caption2.weight(.bold))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(BWColor.accentPrimary.opacity(0.1))
                    .cornerRadius(8)
                }
            }

            if !entry.note.isEmpty {
                Text(entry.note)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .lineLimit(3)
            }

            if !entry.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(entry.tags, id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.caption2.weight(.medium))
                                .foregroundColor(BWColor.accentSecondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(BWColor.accentSecondary.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .withVolume(radius: 6, y: 3)
    }

    private func moodEmoji(for mood: SwimWorkout.MoodType) -> String {
        switch mood {
        case .energetic: return "⚡️"
        case .calm: return "🌊"
        case .tired: return "😴"
        case .joyful: return "✨"
        }
    }

    private func shortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

// MARK: - Wave visualization

struct MoodWaveView: View {
    let entries: [DiaryEntry]

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height

            let sorted = entries.sorted(by: { $0.date < $1.date })
            let count = max(sorted.count, 1)

            let stepX = width / CGFloat(max(count - 1, 1))

            Path { path in
                guard !sorted.isEmpty else { return }

                for (index, entry) in sorted.enumerated() {
                    let x = CGFloat(index) * stepX
                    let moodLevel = level(for: entry.mood)
                    let y = height - CGFloat(moodLevel) * height

                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            .stroke(gradient(for: sorted), style: StrokeStyle(lineWidth: 3, lineJoin: .round))
        }
    }

    private func level(for mood: SwimWorkout.MoodType) -> Double {
        switch mood {
        case .energetic, .joyful:
            return 0.85
        case .calm:
            return 0.55
        case .tired:
            return 0.25
        }
    }

    private func gradient(for entries: [DiaryEntry]) -> LinearGradient {
        let hasHighEnergy = entries.contains { $0.mood == .energetic || $0.mood == .joyful }
        let colors: [Color] = hasHighEnergy
            ? [BWColor.accentSecondary, BWColor.accentPrimary]
            : [BWColor.accentSecondary, BWColor.accentSecondary.opacity(0.7)]

        return LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)
    }
}
