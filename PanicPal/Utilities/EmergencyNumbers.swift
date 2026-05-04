import Foundation
import UIKit

/// Locale-aware emergency / crisis numbers.
/// Single source of truth — every "Call 911" or "Text 988" in the app routes through here.
enum EmergencyNumbers {

    // MARK: - Region → primary emergency number

    /// Primary all-services emergency number for the user's region.
    /// Falls back to 112 (most internationally recognized) for unknown regions.
    static var primaryEmergencyNumber: String {
        let region = Locale.current.region?.identifier ?? Locale.current.identifier
        return regionToEmergency[region] ?? "112"
    }

    /// User-facing label, e.g. "Call 911" / "Call 999" / "Call 112".
    static var primaryEmergencyLabel: String {
        "Call \(primaryEmergencyNumber)"
    }

    /// Short subtitle for the emergency button context.
    static var primaryEmergencyContext: String {
        let region = Locale.current.region?.identifier ?? "US"
        switch region {
        case "US", "CA", "MX": return "Police, fire, ambulance"
        case "GB", "IE":       return "Emergency services"
        case "AU":             return "Police, fire, ambulance"
        case "NZ":             return "Emergency services"
        case "JP":             return "119 ambulance · 110 police"
        case "IN":             return "All-services emergency"
        case "BR":             return "192 medical · 190 police"
        default:               return "All-services emergency"
        }
    }

    private static let regionToEmergency: [String: String] = [
        "US": "911", "CA": "911", "MX": "911",
        "GB": "999", "IE": "999",
        "AU": "000",
        "NZ": "111",
        "JP": "119",   // medical — most relevant for anxiety/panic
        "IN": "112",
        "BR": "192",   // medical
        // Most of EU + many others use 112
        "DE": "112", "FR": "112", "ES": "112", "IT": "112", "NL": "112",
        "BE": "112", "AT": "112", "PT": "112", "SE": "112", "FI": "112",
        "DK": "112", "NO": "112", "CH": "112", "PL": "112", "CZ": "112",
        "GR": "112", "HU": "112", "RO": "112", "BG": "112", "HR": "112"
    ]

    // MARK: - Mental health crisis lines (US, with international fallbacks)

    /// 988 Suicide & Crisis Lifeline — US/CA. Available 24/7.
    /// For other regions, returns the closest equivalent or nil.
    static var mentalHealthHotline: CrisisLine? {
        let region = Locale.current.region?.identifier ?? "US"
        switch region {
        case "US", "CA":
            return CrisisLine(
                number: "988",
                name: "988 Suicide & Crisis Lifeline",
                subtitle: "Call or text · 24/7 · free, confidential"
            )
        case "GB":
            return CrisisLine(
                number: "116123",
                name: "Samaritans",
                subtitle: "Free 24/7 emotional support"
            )
        case "AU":
            return CrisisLine(
                number: "131114",
                name: "Lifeline Australia",
                subtitle: "24/7 crisis support"
            )
        case "NZ":
            return CrisisLine(
                number: "1737",
                name: "Need to Talk?",
                subtitle: "Free 24/7 — call or text"
            )
        case "IE":
            return CrisisLine(
                number: "116123",
                name: "Samaritans Ireland",
                subtitle: "Free 24/7"
            )
        case "DE":
            return CrisisLine(
                number: "08001110111",
                name: "Telefonseelsorge",
                subtitle: "24/7 free crisis line"
            )
        case "FR":
            return CrisisLine(
                number: "3114",
                name: "3114 — Suicide Prevention",
                subtitle: "24/7 free national line"
            )
        default:
            return nil
        }
    }

    /// Crisis Text Line — text HOME to 741741 (US/CA only)
    static var crisisTextLine: CrisisText? {
        let region = Locale.current.region?.identifier ?? "US"
        switch region {
        case "US", "CA":
            return CrisisText(number: "741741", body: "HOME", label: "Crisis Text Line", subtitle: "Text HOME · free 24/7")
        case "GB":
            return CrisisText(number: "85258", body: "SHOUT", label: "Shout 85258", subtitle: "Text SHOUT · free 24/7")
        default:
            return nil
        }
    }

    // MARK: - Dialing

    /// Returns a `tel://` URL for the given number (digits only, no formatting).
    static func telURL(_ number: String) -> URL? {
        let cleaned = number.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
        return URL(string: "tel://\(cleaned)")
    }

    /// Returns an `sms:` URL with optional pre-filled body.
    static func smsURL(_ number: String, body: String? = nil) -> URL? {
        let cleaned = number.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
        var components = URLComponents()
        components.scheme = "sms"
        components.path = cleaned
        if let body {
            components.queryItems = [URLQueryItem(name: "body", value: body)]
        }
        return components.url
    }

    /// Direct dial with no confirmation. Callers should add hold-to-confirm UX.
    static func dial(_ number: String) {
        guard let url = telURL(number) else { return }
        UIApplication.shared.open(url)
    }

    static func openText(_ line: CrisisText) {
        guard let url = smsURL(line.number, body: line.body) else { return }
        UIApplication.shared.open(url)
    }
}

struct CrisisLine: Equatable {
    let number: String
    let name: String
    let subtitle: String
}

struct CrisisText: Equatable {
    let number: String
    let body: String
    let label: String
    let subtitle: String
}
