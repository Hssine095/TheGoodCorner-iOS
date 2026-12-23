import Foundation

enum ListingDateFormatter {
    static func string(from date: Date) -> String {
        date.formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "fr_FR")))
    }
}
