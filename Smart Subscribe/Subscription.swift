//
//  Subscription.swift
//  Smart Subscribe
//

import Foundation

enum SubscriptionCategory: String, CaseIterable, Identifiable, Codable {
    case streaming = "Streaming"
    case music = "Music"
    case education = "Education"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .streaming: return "tv.fill"
        case .music: return "music.note"
        case .education: return "graduationcap.fill"
        }
    }

    var suggestedServices: [String] {
        switch self {
        case .streaming:
            return ["Netflix", "Disney+", "Hulu", "HBO Max", "Amazon Prime", "Apple TV+", "Paramount+", "Peacock"]
        case .music:
            return ["Spotify", "Apple Music", "YouTube Music", "Tidal", "Amazon Music", "Deezer", "SoundCloud Go"]
        case .education:
            return ["Coursera", "edX", "Udemy", "Skillshare", "LinkedIn Learning", "MasterClass", "Pluralsight"]
        }
    }
}

struct Subscription: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var category: SubscriptionCategory
    var monthlyCost: Double
    var isActive: Bool = true

    /// Returns an SF Symbol representing the specific service platform
    var platformIcon: String {
        switch name.lowercased() {
        case "netflix": return "play.rectangle.fill"
        case "disney+": return "sparkles.tv.fill"
        case "hulu": return "play.tv.fill"
        case "hbo max": return "film.fill"
        case "amazon prime": return "shippingbox.fill"
        case "apple tv+": return "appletv.fill"
        case "paramount+": return "mountain.2.fill"
        case "peacock": return "bird.fill"
        case "spotify": return "waveform"
        case "apple music": return "music.quarternote.3"
        case "youtube music": return "play.circle.fill"
        case "tidal": return "water.waves"
        case "amazon music": return "headphones"
        case "deezer": return "waveform.circle.fill"
        case "soundcloud go": return "cloud.fill"
        case "coursera": return "book.fill"
        case "edx": return "text.book.closed.fill"
        case "udemy": return "laptopcomputer"
        case "skillshare": return "paintbrush.fill"
        case "linkedin learning": return "briefcase.fill"
        case "masterclass": return "star.fill"
        case "pluralsight": return "chevron.left.forwardslash.chevron.right"
        default: return category.systemImage
        }
    }
}

/// A snapshot of subscriptions for a specific month, stored on device
struct MonthlyRecord: Identifiable, Codable {
    var id: String { monthKey }
    var monthKey: String // Format: "yyyy-MM"
    var subscriptions: [Subscription]
    var dateSaved: Date

    var totalCost: Double {
        subscriptions.filter(\.isActive).reduce(0) { $0 + $1.monthlyCost }
    }

    var activeCount: Int {
        subscriptions.filter(\.isActive).count
    }

    var displayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        guard let date = formatter.date(from: monthKey) else { return monthKey }
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
}
