import Foundation

// Mac дээрх mn-usage-fetch.sh-ийн нууц gist руу нийтэлдэг өгөгдөл.
// Зөвхөн хувь хэмжээ агуулна — токен, нууц зүйл байхгүй.
enum Config {
    static let usageURL = URL(string:
        "https://gist.githubusercontent.com/Bold322/1cc37953896c0cc0ae4570cb9940b62c/raw/claude-usage.json")!
}

struct Bucket: Codable {
    var pct: Double?
    var resets_at: String?
    var label: String?
}

struct Usage: Codable {
    var session: Bucket?
    var week_all: Bucket?
    var week_model: Bucket?
    var fetched_at: String?

    static let sample = Usage(
        session: Bucket(pct: 62, resets_at: nil, label: nil),
        week_all: Bucket(pct: 39, resets_at: nil, label: nil),
        week_model: Bucket(pct: 11, resets_at: nil, label: "Fable"),
        fetched_at: nil
    )
}

enum UsageFetcher {
    static func fetch() async -> Usage? {
        var req = URLRequest(url: Config.usageURL)
        req.cachePolicy = .reloadIgnoringLocalCacheData
        req.timeoutInterval = 15
        guard let (data, _) = try? await URLSession.shared.data(for: req) else { return nil }
        return try? JSONDecoder().decode(Usage.self, from: data)
    }
}

enum Hoshnogo {
    static func message(for pct: Double) -> String {
        switch pct {
        case ..<50: return "Тайван байна, хошного минь 😌"
        case ..<80: return "Хагасаас хэтэрлээ шүү, хошного минь 👀"
        case ..<95: return "Сандарч эхэл, хошного минь 😰"
        default:    return "ЗОГС! Токен барагдлаа, хошного минь 🚨"
        }
    }

    static func resetText(_ iso: String?) -> String? {
        guard let iso = iso else { return nil }
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        var date = f.date(from: iso)
        if date == nil {
            f.formatOptions = [.withInternetDateTime]
            date = f.date(from: iso)
        }
        guard let d = date else { return nil }
        let out = DateFormatter()
        out.locale = Locale(identifier: "en_US_POSIX")
        out.dateFormat = Calendar.current.isDateInToday(d) ? "HH:mm" : "MMM d, HH:mm"
        return out.string(from: d)
    }
}
