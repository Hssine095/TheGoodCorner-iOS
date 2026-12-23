import Foundation

enum PriceFormatter {
    static func string(from price: Double) -> String {
        price.formatted(.currency(code: "EUR").locale(Locale(identifier: "fr_FR")))
    }
}
