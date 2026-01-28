import Foundation
import Combine

// MARK: - Storage keys

private enum BWStorageKey {
    static let workouts = "bw_workouts"
    static let diaryEntries = "bw_diary_entries"
    static let profile = "bw_user_profile"
    static let challenges = "bw_challenges"
}

// MARK: - Workout tracker

final class WorkoutTrackerViewModel: ObservableObject {
    @Published private(set) var workouts: [SwimWorkout] = []

    init() {
        loadFromStorage()
    }

    func addWorkout(_ workout: SwimWorkout) {
        workouts.append(workout)
        saveToStorage()
    }

    // MARK: - Persistence

    private func loadFromStorage() {
        let defaults = UserDefaults.standard
        guard let data = defaults.data(forKey: BWStorageKey.workouts) else { return }
        do {
            let decoded = try JSONDecoder().decode([SwimWorkout].self, from: data)
            workouts = decoded
        } catch {
            print("Failed to decode workouts from UserDefaults: \(error)")
        }
    }

    private func saveToStorage() {
        let defaults = UserDefaults.standard
        do {
            let data = try JSONEncoder().encode(workouts)
            defaults.set(data, forKey: BWStorageKey.workouts)
        } catch {
            print("Failed to encode workouts to UserDefaults: \(error)")
        }
    }
}

// MARK: - Meditations

final class MeditationViewModel: ObservableObject {
    @Published private(set) var meditations: [Meditation] = []

    init() {
        if !loadFromJSON() {
            loadMockData()
        }
    }

    @discardableResult
    private func loadFromJSON() -> Bool {
        guard let url = Bundle.main.url(forResource: "Meditations", withExtension: "json") else {
            return false
        }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            meditations = try decoder.decode([Meditation].self, from: data)
            return true
        } catch {
            print("Failed to load Meditations.json: \(error)")
            return false
        }
    }

    private func loadMockData() {
        meditations = [
            Meditation(
                title: "Morning Flow",
                description: "Start your day with gentle focus and clear breathing.",
                durationMinutes: 15,
                associatedPhoto: .girl1,
                themeColorHex: 0x02AFEF
            ),
            Meditation(
                title: "Deep Calm",
                description: "Sink into the water and release daily tension.",
                durationMinutes: 12,
                associatedPhoto: .girl2,
                themeColorHex: 0x018CD0
            )
        ]
    }
}

// MARK: - Articles

final class ArticleViewModel: ObservableObject {
    @Published private(set) var articles: [Article] = []
    @Published private(set) var recommended: [Article] = []

    init() {
        if !loadFromJSON() {
            loadMockData()
        }
    }

    @discardableResult
    private func loadFromJSON() -> Bool {
        guard let url = Bundle.main.url(forResource: "Articles", withExtension: "json") else {
            return false
        }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            articles = try decoder.decode([Article].self, from: data)
            updateRecommendations()
            return true
        } catch {
            print("Failed to load Articles.json: \(error)")
            return false
        }
    }

    private func loadMockData() {
        articles = [
            Article(
                title: "First Steps in Swimming",
                content: "Swimming is a journey of body and mind. Start with gentle, mindful laps and focus on your breath...",
                category: "Basics",
                readTimeMinutes: 5,
                associatedPhoto: .girl1,
                publishDate: Date()
            ),
            Article(
                title: "Breathing Technique",
                content: "Smooth breathing keeps your stroke relaxed and efficient. Learn how to coordinate inhale and exhale with your rhythm...",
                category: "Technique",
                readTimeMinutes: 6,
                associatedPhoto: .girl2,
                publishDate: Date()
            )
        ]
        updateRecommendations()
    }

    // Simple recommendation based on profile goal and preferred style.
    private func updateRecommendations() {
        let profile = UserProfileStorage.shared.profile
        let base = articles

        switch profile.goal {
        case .beginner:
            recommended = base.filter { $0.category == "Journey" || $0.category == "Basics" }
        case .technique:
            recommended = base.filter { $0.category == "Breathing" || $0.category == "Technique" || $0.category == "Body" }
        case .mindfulness:
            recommended = base.filter { $0.category == "Mindfulness" || $0.category == "Mind" || $0.category == "Beauty" }
        case .performance:
            recommended = base.filter { $0.category == "Nutrition" || $0.category == "Stories" }
        }

        if recommended.isEmpty {
            recommended = Array(base.prefix(3))
        }
    }
}

// MARK: - Diary

final class DiaryViewModel: ObservableObject {
    @Published private(set) var entries: [DiaryEntry] = []

    init() {
        loadFromStorage()
    }

    func addEntry(date: Date, mood: SwimWorkout.MoodType, note: String, tags: [String], waterIntake: Int) {
        let entry = DiaryEntry(date: date, mood: mood, note: note, tags: tags, waterIntake: waterIntake)
        entries.append(entry)
        saveToStorage()
    }

    // MARK: - Persistence

    private func loadFromStorage() {
        let defaults = UserDefaults.standard
        guard let data = defaults.data(forKey: BWStorageKey.diaryEntries) else { return }
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let decoded = try decoder.decode([DiaryEntry].self, from: data)
            entries = decoded
        } catch {
            print("Failed to decode diary entries from UserDefaults: \(error)")
        }
    }

    private func saveToStorage() {
        let defaults = UserDefaults.standard
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(entries)
            defaults.set(data, forKey: BWStorageKey.diaryEntries)
        } catch {
            print("Failed to encode diary entries to UserDefaults: \(error)")
        }
    }
}

// MARK: - Challenges

final class ChallengeViewModel: ObservableObject {
    @Published private(set) var challenges: [Challenge] = []

    init() {
        loadFromStorage()
        refreshProgress()
    }

    func refreshProgress() {
        let defaults = UserDefaults.standard
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        var workouts: [SwimWorkout] = []
        if let data = defaults.data(forKey: BWStorageKey.workouts),
           let decoded = try? decoder.decode([SwimWorkout].self, from: data) {
            workouts = decoded
        }

        var entries: [DiaryEntry] = []
        if let data = defaults.data(forKey: BWStorageKey.diaryEntries),
           let decoded = try? decoder.decode([DiaryEntry].self, from: data) {
            entries = decoded
        }

        var updated: [Challenge] = []

        for var challenge in challenges {
            switch challenge.targetType {
            case .swimsCount:
                challenge.progress = workouts.count
            case .distanceMeters:
                challenge.progress = workouts.reduce(0) { $0 + $1.distanceMeters }
            case .consecutiveDays:
                let dates = Set(entries.map { Calendar.current.startOfDay(for: $0.date) })
                // naive: count unique days
                challenge.progress = dates.count
            case .meditationsCount:
                // for now tied to diary entries with joyful / calm mood
                challenge.progress = entries.filter { $0.mood == .calm || $0.mood == .joyful }.count
            }

            challenge.isCompleted = challenge.progress >= challenge.targetValue
            updated.append(challenge)
        }

        challenges = updated
        saveToStorage()
    }

    // MARK: - Persistence

    private func loadFromStorage() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: BWStorageKey.challenges),
           let decoded = try? JSONDecoder().decode([Challenge].self, from: data) {
            challenges = decoded
        } else {
            challenges = ChallengeViewModel.defaultChallenges()
        }
    }

    private func saveToStorage() {
        let defaults = UserDefaults.standard
        if let data = try? JSONEncoder().encode(challenges) {
            defaults.set(data, forKey: BWStorageKey.challenges)
        }
    }

    private static func defaultChallenges() -> [Challenge] {
        [
            Challenge(
                title: "7 Blue Days",
                description: "Swim or write in your diary 7 days in a row.",
                targetType: .consecutiveDays,
                targetValue: 7,
                associatedPhoto: .girl1
            ),
            Challenge(
                title: "5 Mindful Swims",
                description: "Complete 5 calm, mindful sessions this month.",
                targetType: .swimsCount,
                targetValue: 5,
                associatedPhoto: .girl4
            ),
            Challenge(
                title: "Blue Distance",
                description: "Swim a total of 5 km.",
                targetType: .distanceMeters,
                targetValue: 5000,
                associatedPhoto: .girl10
            )
        ]
    }
}

// MARK: - Profile storage

final class UserProfileStorage {
    static let shared = UserProfileStorage()

    private(set) var profile: UserProfile {
        didSet { save() }
    }

    private init() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: BWStorageKey.profile),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            profile = decoded
        } else {
            profile = .default
        }
    }

    func updateProfile(_ newProfile: UserProfile) {
        profile = newProfile
    }

    private func save() {
        let defaults = UserDefaults.standard
        if let data = try? JSONEncoder().encode(profile) {
            defaults.set(data, forKey: BWStorageKey.profile)
        }
    }
}


