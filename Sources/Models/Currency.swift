import Foundation

struct Currency: Identifiable, Hashable, Codable, Sendable {
    var id: String { code }
    let code: String
    let nameCN: String
    let nameEN: String
    let symbol: String
    let flag: String
    let decimalPlaces: Int

    var displaySubtitle: String {
        "\(nameCN) · \(nameEN)"
    }

    func matches(query: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return true }
        return code.lowercased().contains(q)
            || nameCN.lowercased().contains(q)
            || nameEN.lowercased().contains(q)
            || symbol.lowercased().contains(q)
    }
}

enum CurrencyCatalog {
    static let all: [Currency] = [
        Currency(code: "CNY", nameCN: "人民币", nameEN: "Chinese Yuan", symbol: "¥", flag: "🇨🇳", decimalPlaces: 2),
        Currency(code: "USD", nameCN: "美元", nameEN: "US Dollar", symbol: "$", flag: "🇺🇸", decimalPlaces: 2),
        Currency(code: "EUR", nameCN: "欧元", nameEN: "Euro", symbol: "€", flag: "🇪🇺", decimalPlaces: 2),
        Currency(code: "JPY", nameCN: "日元", nameEN: "Japanese Yen", symbol: "¥", flag: "🇯🇵", decimalPlaces: 0),
        Currency(code: "GBP", nameCN: "英镑", nameEN: "British Pound", symbol: "£", flag: "🇬🇧", decimalPlaces: 2),
        Currency(code: "HKD", nameCN: "港币", nameEN: "Hong Kong Dollar", symbol: "HK$", flag: "🇭🇰", decimalPlaces: 2),
        Currency(code: "TWD", nameCN: "新台币", nameEN: "New Taiwan Dollar", symbol: "NT$", flag: "🇹🇼", decimalPlaces: 2),
        Currency(code: "KRW", nameCN: "韩元", nameEN: "South Korean Won", symbol: "₩", flag: "🇰🇷", decimalPlaces: 0),
        Currency(code: "SGD", nameCN: "新加坡元", nameEN: "Singapore Dollar", symbol: "S$", flag: "🇸🇬", decimalPlaces: 2),
        Currency(code: "AUD", nameCN: "澳元", nameEN: "Australian Dollar", symbol: "A$", flag: "🇦🇺", decimalPlaces: 2),
        Currency(code: "CAD", nameCN: "加元", nameEN: "Canadian Dollar", symbol: "C$", flag: "🇨🇦", decimalPlaces: 2),
        Currency(code: "CHF", nameCN: "瑞士法郎", nameEN: "Swiss Franc", symbol: "CHF", flag: "🇨🇭", decimalPlaces: 2),
        Currency(code: "NZD", nameCN: "新西兰元", nameEN: "New Zealand Dollar", symbol: "NZ$", flag: "🇳🇿", decimalPlaces: 2),
        Currency(code: "THB", nameCN: "泰铢", nameEN: "Thai Baht", symbol: "฿", flag: "🇹🇭", decimalPlaces: 2),
        Currency(code: "MYR", nameCN: "马来西亚林吉特", nameEN: "Malaysian Ringgit", symbol: "RM", flag: "🇲🇾", decimalPlaces: 2),
        Currency(code: "MOP", nameCN: "澳门元", nameEN: "Macanese Pataca", symbol: "MOP$", flag: "🇲🇴", decimalPlaces: 2),
        Currency(code: "VND", nameCN: "越南盾", nameEN: "Vietnamese Dong", symbol: "₫", flag: "🇻🇳", decimalPlaces: 0),
        Currency(code: "IDR", nameCN: "印尼盾", nameEN: "Indonesian Rupiah", symbol: "Rp", flag: "🇮🇩", decimalPlaces: 0),
        Currency(code: "PHP", nameCN: "菲律宾比索", nameEN: "Philippine Peso", symbol: "₱", flag: "🇵🇭", decimalPlaces: 2),
        Currency(code: "INR", nameCN: "印度卢比", nameEN: "Indian Rupee", symbol: "₹", flag: "🇮🇳", decimalPlaces: 2),
        Currency(code: "RUB", nameCN: "俄罗斯卢布", nameEN: "Russian Ruble", symbol: "₽", flag: "🇷🇺", decimalPlaces: 2),
        Currency(code: "AED", nameCN: "阿联酋迪拉姆", nameEN: "UAE Dirham", symbol: "د.إ", flag: "🇦🇪", decimalPlaces: 2),
        Currency(code: "SAR", nameCN: "沙特里亚尔", nameEN: "Saudi Riyal", symbol: "﷼", flag: "🇸🇦", decimalPlaces: 2),
        Currency(code: "TRY", nameCN: "土耳其里拉", nameEN: "Turkish Lira", symbol: "₺", flag: "🇹🇷", decimalPlaces: 2),
        Currency(code: "SEK", nameCN: "瑞典克朗", nameEN: "Swedish Krona", symbol: "kr", flag: "🇸🇪", decimalPlaces: 2),
        Currency(code: "NOK", nameCN: "挪威克朗", nameEN: "Norwegian Krone", symbol: "kr", flag: "🇳🇴", decimalPlaces: 2),
        Currency(code: "DKK", nameCN: "丹麦克朗", nameEN: "Danish Krone", symbol: "kr", flag: "🇩🇰", decimalPlaces: 2),
        Currency(code: "PLN", nameCN: "波兰兹罗提", nameEN: "Polish Zloty", symbol: "zł", flag: "🇵🇱", decimalPlaces: 2),
        Currency(code: "CZK", nameCN: "捷克克朗", nameEN: "Czech Koruna", symbol: "Kč", flag: "🇨🇿", decimalPlaces: 2),
        Currency(code: "HUF", nameCN: "匈牙利福林", nameEN: "Hungarian Forint", symbol: "Ft", flag: "🇭🇺", decimalPlaces: 0),
        Currency(code: "MXN", nameCN: "墨西哥比索", nameEN: "Mexican Peso", symbol: "MX$", flag: "🇲🇽", decimalPlaces: 2),
        Currency(code: "BRL", nameCN: "巴西雷亚尔", nameEN: "Brazilian Real", symbol: "R$", flag: "🇧🇷", decimalPlaces: 2),
        Currency(code: "ZAR", nameCN: "南非兰特", nameEN: "South African Rand", symbol: "R", flag: "🇿🇦", decimalPlaces: 2),
        Currency(code: "ILS", nameCN: "以色列新谢克尔", nameEN: "Israeli Shekel", symbol: "₪", flag: "🇮🇱", decimalPlaces: 2)
    ]

    static let byCode: [String: Currency] = Dictionary(uniqueKeysWithValues: all.map { ($0.code, $0) })

    static func currency(for code: String) -> Currency {
        byCode[code.uppercased()] ?? Currency(
            code: code.uppercased(),
            nameCN: code.uppercased(),
            nameEN: code.uppercased(),
            symbol: code.uppercased(),
            flag: "🌐",
            decimalPlaces: 2
        )
    }

    static let defaultWatchlistCodes: [String] = ["CNY", "USD", "EUR", "JPY", "GBP", "HKD", "SGD", "AUD", "KRW"]
}
