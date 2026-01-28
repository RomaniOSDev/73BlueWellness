import SwiftUI

// MARK: - Core visual identity

enum GirlPhoto: String, CaseIterable, Codable {
    case girl1, girl2, girl3, girl4, girl5
    case girl6, girl7, girl8, girl9, girl10

    var imageName: String { rawValue }
}

// MARK: - Meditations

struct MeditationStep: Decodable, Identifiable {
    let id: UUID
    let text: String
    let inhaleSeconds: Int?
    let exhaleSeconds: Int?

    init(
        id: UUID = UUID(),
        text: String,
        inhaleSeconds: Int? = nil,
        exhaleSeconds: Int? = nil
    ) {
        self.id = id
        self.text = text
        self.inhaleSeconds = inhaleSeconds
        self.exhaleSeconds = exhaleSeconds
    }

    private enum CodingKeys: String, CodingKey {
        case text
        case inhaleSeconds
        case exhaleSeconds
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let text = try container.decode(String.self, forKey: .text)
        let inhaleSeconds = try container.decodeIfPresent(Int.self, forKey: .inhaleSeconds)
        let exhaleSeconds = try container.decodeIfPresent(Int.self, forKey: .exhaleSeconds)
        self.init(text: text, inhaleSeconds: inhaleSeconds, exhaleSeconds: exhaleSeconds)
    }
}

struct Meditation: Identifiable, Decodable {
    let id: UUID
    let title: String
    let description: String
    let durationMinutes: Int
    let associatedPhoto: GirlPhoto
    let themeColorHex: UInt
    let steps: [MeditationStep]

    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        durationMinutes: Int,
        associatedPhoto: GirlPhoto,
        themeColorHex: UInt,
        steps: [MeditationStep] = []
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.durationMinutes = durationMinutes
        self.associatedPhoto = associatedPhoto
        self.themeColorHex = themeColorHex
        self.steps = steps
    }

    private enum CodingKeys: String, CodingKey {
        case title
        case description
        case durationMinutes
        case associatedPhoto
        case themeColorHex
        case steps
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let title = try container.decode(String.self, forKey: .title)
        let description = try container.decode(String.self, forKey: .description)
        let durationMinutes = try container.decode(Int.self, forKey: .durationMinutes)
        let associatedPhoto = try container.decode(GirlPhoto.self, forKey: .associatedPhoto)
        let themeColorHex = try container.decode(UInt.self, forKey: .themeColorHex)
        let steps = (try? container.decode([MeditationStep].self, forKey: .steps)) ?? []
        self.init(
            title: title,
            description: description,
            durationMinutes: durationMinutes,
            associatedPhoto: associatedPhoto,
            themeColorHex: themeColorHex,
            steps: steps
        )
    }

    var themeColor: Color {
        Color(hex: themeColorHex)
    }
}

// MARK: - Articles

struct Article: Identifiable, Decodable {
    let id: UUID
    let title: String
    let content: String
    let category: String
    let readTimeMinutes: Int
    let associatedPhoto: GirlPhoto
    let publishDate: Date

    init(
        id: UUID = UUID(),
        title: String,
        content: String,
        category: String,
        readTimeMinutes: Int,
        associatedPhoto: GirlPhoto,
        publishDate: Date
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.category = category
        self.readTimeMinutes = readTimeMinutes
        self.associatedPhoto = associatedPhoto
        self.publishDate = publishDate
    }

    private enum CodingKeys: String, CodingKey {
        case title
        case content
        case category
        case readTimeMinutes
        case associatedPhoto
        case publishDate
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let title = try container.decode(String.self, forKey: .title)
        let content = try container.decode(String.self, forKey: .content)
        let category = try container.decode(String.self, forKey: .category)
        let readTimeMinutes = try container.decode(Int.self, forKey: .readTimeMinutes)
        let associatedPhoto = try container.decode(GirlPhoto.self, forKey: .associatedPhoto)
        let publishDate = try container.decode(Date.self, forKey: .publishDate)
        self.init(
            title: title,
            content: content,
            category: category,
            readTimeMinutes: readTimeMinutes,
            associatedPhoto: associatedPhoto,
            publishDate: publishDate
        )
    }
}

// MARK: - Swim workouts

struct SwimWorkout: Identifiable, Codable {
    let id: UUID
    let date: Date
    let style: SwimStyle
    let distanceMeters: Int
    let durationMinutes: Int
    let mood: MoodType?
    let notes: String?
    let location: Location
    let tags: [String]

    init(
        id: UUID = UUID(),
        date: Date,
        style: SwimStyle,
        distanceMeters: Int,
        durationMinutes: Int,
        mood: MoodType? = nil,
        notes: String? = nil,
        location: Location = .pool,
        tags: [String] = []
    ) {
        self.id = id
        self.date = date
        self.style = style
        self.distanceMeters = distanceMeters
        self.durationMinutes = durationMinutes
        self.mood = mood
        self.notes = notes
        self.location = location
        self.tags = tags
    }
    
    enum SwimStyle: String, Codable, CaseIterable, Identifiable {
        case freestyle
        case breaststroke
        case butterfly
        case backstroke
        
        var id: String { rawValue }
        
        var displayName: String {
            switch self {
            case .freestyle: return "Freestyle"
            case .breaststroke: return "Breaststroke"
            case .butterfly: return "Butterfly"
            case .backstroke: return "Backstroke"
            }
        }
    }
    
    enum MoodType: String, Codable, CaseIterable, Identifiable {
        case energetic
        case calm
        case tired
        case joyful
        
        var id: String { rawValue }
        
        var displayName: String {
            switch self {
            case .energetic: return "Energetic"
            case .calm: return "Calm"
            case .tired: return "Tired"
            case .joyful: return "Joyful"
            }
        }
    }
    
    enum Location: String, Codable, CaseIterable, Identifiable {
        case pool
        case openWater
        
        var id: String { rawValue }
        
        var displayName: String {
            switch self {
            case .pool: return "Pool"
            case .openWater: return "Open water"
            }
        }
    }
}

// MARK: - Diary

struct DiaryEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let mood: SwimWorkout.MoodType
    let note: String
    let tags: [String]
    let waterIntake: Int // ml

    init(
        id: UUID = UUID(),
        date: Date,
        mood: SwimWorkout.MoodType,
        note: String,
        tags: [String] = [],
        waterIntake: Int = 0
    ) {
        self.id = id
        self.date = date
        self.mood = mood
        self.note = note
        self.tags = tags
        self.waterIntake = waterIntake
    }
}

// MARK: - Challenges & Profile

struct Challenge: Identifiable, Codable {
    enum TargetType: String, Codable {
        case swimsCount
        case distanceMeters
        case consecutiveDays
        case meditationsCount
    }

    let id: UUID
    let title: String
    let description: String
    let targetType: TargetType
    let targetValue: Int
    let associatedPhoto: GirlPhoto?
    var isCompleted: Bool
    var progress: Int

    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        targetType: TargetType,
        targetValue: Int,
        associatedPhoto: GirlPhoto? = nil,
        isCompleted: Bool = false,
        progress: Int = 0
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.targetType = targetType
        self.targetValue = targetValue
        self.associatedPhoto = associatedPhoto
        self.isCompleted = isCompleted
        self.progress = progress
    }
}

struct UserProfile: Codable {
    enum GoalType: String, CaseIterable, Identifiable, Codable {
        case beginner
        case technique
        case mindfulness
        case performance

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .beginner: return "Beginner"
            case .technique: return "Technique"
            case .mindfulness: return "Mindfulness"
            case .performance: return "Performance"
            }
        }
    }

    var goal: GoalType
    var preferredStyle: SwimWorkout.SwimStyle

    static let `default` = UserProfile(goal: .mindfulness, preferredStyle: .freestyle)
}


