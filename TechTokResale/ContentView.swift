import SwiftUI

extension Color {
    static let olxDark = Color(red: 0.0, green: 0.18, blue: 0.21)
    static let olxTeal = Color(red: 0.0, green: 0.65, blue: 0.60)
    static let olxMint = Color(red: 0.14, green: 0.90, blue: 0.86)
    static let olxBg = Color(red: 0.94, green: 0.96, blue: 0.96)
    static let olxCard = Color.white
    static let olxMuted = Color(red: 0.42, green: 0.47, blue: 0.48)
}

enum PhoneCondition: String, CaseIterable, Codable {
    case brokenScreen = "Битый экран"
    case weakBattery = "Севший АКБ"
    case dirtyOrBug = "Грязный / Лагает"
    case good = "Хорошее"
    case refurbished = "После ремонта"

    var repairCost: Int {
        switch self {
        case .brokenScreen: return 2200
        case .weakBattery: return 1100
        case .dirtyOrBug: return 600
        case .good, .refurbished: return 0
        }
    }

    var priceMultiplier: Double {
        switch self {
        case .brokenScreen: return 0.52
        case .weakBattery: return 0.72
        case .dirtyOrBug: return 0.76
        case .good: return 0.95
        case .refurbished: return 1.08
        }
    }

    var badgeColor: Color {
        switch self {
        case .brokenScreen: return .red
        case .weakBattery: return .orange
        case .dirtyOrBug: return .purple
        case .good: return .blue
        case .refurbished: return Color.olxTeal
        }
    }
}

struct PhoneCatalogItem: Identifiable {
    let id = UUID()
    let brand: String
    let model: String
    let storage: String
    let marketPrice: Int
    let accentColor: Color
    let isApple: Bool
}

struct SellerProfile: Codable {
    let nickname: String
    let rating: Double
    let reviewsCount: Int
    let salesCount: Int
    let purchasesCount: Int
    let city: String
}

struct MarketListing: Identifiable {
    let id = UUID()
    let catalogItem: PhoneCatalogItem
    var askPrice: Int
    var condition: PhoneCondition
    let seller: SellerProfile
    let descriptionText: String
    var isSold: Bool = false
}

struct InventoryPhone: Identifiable {
    let id = UUID()
    let catalogItem: PhoneCatalogItem
    let buyPrice: Int
    var condition: PhoneCondition
    var listedPrice: Int? = nil

    var estimatedMarketValue: Int {
        Int(Double(catalogItem.marketPrice) * condition.priceMultiplier)
    }
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let isFromUser: Bool
    let text: String
    let time: String
}

struct BuyerChatSession: Identifiable {
    let id = UUID()
    let phoneId: UUID
    let phoneTitle: String
    let buyerName: String
    let buyerRating: Double
    let buyerPurchases: Int
    var askingPrice: Int
    var currentOffer: Int
    var messages: [ChatMessage]
    var isDealClosed: Bool = false
}

struct PhoneVisualCard: View {
    let item: PhoneCatalogItem
    let condition: PhoneCondition
    var size: CGFloat = 88

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(
                    LinearGradient(
                        colors: [item.accentColor.opacity(0.22), item.accentColor.opacity(0.06)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)

            RoundedRectangle(cornerRadius: size * 0.14)
                .fill(Color.olxDark)
                .frame(width: size * 0.48, height: size * 0.80)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.11)
                        .fill(item.accentColor.opacity(0.35))
                        .padding(3)
                )
                .overlay(alignment: .topLeading) {
                    if item.isApple {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.black.opacity(0.75))
                            .frame(width: size * 0.18, height: size * 0.18)
                            .padding(5)
                    } else {
                        Circle()
                            .fill(Color.black.opacity(0.75))
                            .frame(width: size * 0.10, height: size * 0.10)
                            .padding(5)
                    }
                }
                .overlay {
                    if condition == .brokenScreen {
                        Path { path in
                            path.move(to: CGPoint(x: 4, y: 8))
                            path.addLine(to: CGPoint(x: size * 0.25, y: size * 0.35))
                            path.addLine(to: CGPoint(x: size * 0.14, y: size * 0.55))
                            path.addLine(to: CGPoint(x: size * 0.36, y: size * 0.72))
                        }
                        .stroke(Color.white.opacity(0.9), lineWidth: 1.5)
                    }
                }

            VStack {
                Spacer()
                Text(item.brand.uppercased())
                    .font(.system(size: 8, weight: .bold))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.9))
                    .foregroundColor(.olxDark)
                    .cornerRadius(4)
                    .padding(.bottom, 4)
            }
        }
    }
}

class OlxResaleViewModel: ObservableObject {
    @Published var balance: Int = 25000
    @Published var searchText: String = ""
    @Published var selectedModelFilter: String = "Все"

    @Published var listings: [MarketListing] = []
    @Published var inventory: [InventoryPhone] = []
    @Published var chats: [BuyerChatSession] = []
    @Published var bannerMessage: String? = nil

    let catalog: [PhoneCatalogItem] = [
        PhoneCatalogItem(brand: "Apple", model: "iPhone 11", storage: "128 ГБ", marketPrice: 12500, accentColor: .purple, isApple: true),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 12", storage: "128 ГБ", marketPrice: 16500, accentColor: .blue, isApple: true),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 13 Pro", storage: "256 ГБ", marketPrice: 27000, accentColor: .indigo, isApple: true),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 14", storage: "128 ГБ", marketPrice: 24000, accentColor: .pink, isApple: true),
        PhoneCatalogItem(brand: "Apple", model: "iPhone 15 Pro Max", storage: "256 ГБ", marketPrice: 44000, accentColor: .brown, isApple: true),

        PhoneCatalogItem(brand: "Samsung", model: "Galaxy S22", storage: "128 ГБ", marketPrice: 14000, accentColor: .green, isApple: false),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy S24 Ultra", storage: "256 ГБ", marketPrice: 39000, accentColor: .gray, isApple: false),
        PhoneCatalogItem(brand: "Samsung", model: "Galaxy A54", storage: "128 ГБ", marketPrice: 10500, accentColor: .teal, isApple: false),

        PhoneCatalogItem(brand: "Xiaomi", model: "13T", storage: "256 ГБ", marketPrice: 13500, accentColor: .orange, isApple: false),
        PhoneCatalogItem(brand: "Xiaomi", model: "Redmi Note 13 Pro", storage: "256 ГБ", marketPrice: 9500, accentColor: .cyan, isApple: false),
        PhoneCatalogItem(brand: "Xiaomi", model: "POCO F6", storage: "256 ГБ", marketPrice: 14500, accentColor: .yellow, isApple: false),

        PhoneCatalogItem(brand: "Google", model: "Pixel 7a", storage: "128 ГБ", marketPrice: 12000, accentColor: .mint, isApple: false),
        PhoneCatalogItem(brand: "Google", model: "Pixel 8 Pro", storage: "256 ГБ", marketPrice: 26500, accentColor: .blue, isApple: false),

        PhoneCatalogItem(brand: "Nothing", model: "Phone (2)", storage: "256 ГБ", marketPrice: 18500, accentColor: .black, isApple: false),
        PhoneCatalogItem(brand: "OnePlus", model: "12", storage: "256 ГБ", marketPrice: 25000, accentColor: .red, isApple: false)
    ]

    private let sellers: [SellerProfile] = [
        SellerProfile(nickname: "alex_tech99", rating: 4.9, reviewsCount: 34, salesCount: 29, purchasesCount: 12, city: "Киев, Оболонь"),
        SellerProfile(nickname: "sasha_skupka", rating: 4.6, reviewsCount: 88, salesCount: 112, purchasesCount: 45, city: "Львов, Центр"),
        SellerProfile(nickname: "marina_k", rating: 5.0, reviewsCount: 11, salesCount: 4, purchasesCount: 19, city: "Днепр, Центр"),
        SellerProfile(nickname: "max_remsrv", rating: 4.8, reviewsCount: 52, salesCount: 61, purchasesCount: 9, city: "Одесса, Таирова"),
        SellerProfile(nickname: "denis_ua", rating: 4.3, reviewsCount: 17, salesCount: 8, purchasesCount: 23, city: "Харьков, Алексеевка"),
        SellerProfile(nickname: "katya_shop", rating: 4.9, reviewsCount: 64, salesCount: 73, purchasesCount: 15, city: "Киев, Позняки")
    ]

    private let buyerNames = ["artem_buyer", "olga_2001", "roman_torg", "vika_plus", "serg_pro", "nazar_mobile"]

    var modelFilterOptions: [String] {
        ["Все"] + catalog.map { $0.model }
    }

    var filteredListings: [MarketListing] {
        listings.filter { item in
            guard !item.isSold else { return false }
            let matchesModel = (selectedModelFilter == "Все") || (item.catalogItem.model == selectedModelFilter)
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesQuery = query.isEmpty
                || item.catalogItem.model.lowercased().contains(query)
                || item.catalogItem.brand.lowercased().contains(query)
                || item.seller.nickname.lowercased().contains(query)
            return matchesModel && matchesQuery
        }
    }

    init() {
        refreshMarket(showBanner: false)
    }

    func refreshMarket(showBanner: Bool = true) {
        var generated: [MarketListing] = []
        let shuffled = catalog.shuffled()
        for item in shuffled.prefix(10) {
            let cond = PhoneCondition.allCases.randomElement()!
            let seller = sellers.randomElement()!
            let rawAsk = Double(item.marketPrice) * cond.priceMultiplier * Double.random(in: 0.90...1.05)
            let ask = max(1500, Int(rawAsk / 50) * 50)
            let desc = makeDescription(for: item, condition: cond)
            generated.append(MarketListing(
                catalogItem: item,
                askPrice: ask,
                condition: cond,
                seller: seller,
                descriptionText: desc
            ))
        }
        listings = generated
        if showBanner {
            bannerMessage = "Лента OLX обновлена — появились новые объявления"
        }
    }

    private func makeDescription(for item: PhoneCatalogItem, condition: PhoneCondition) -> String {
        switch condition {
        case .brokenScreen:
            return "\(item.brand) \(item.model) \(item.storage). Сенсор работает, но есть трещины по стеклу. Продаю как есть."
        case .weakBattery:
            return "\(item.brand) \(item.model) \(item.storage). Аккумулятор быстро садится, нужно менять. В комплекте сам телефон."
        case .dirtyOrBug:
            return "\(item.brand) \(item.model) \(item.storage). Забиты сетки динамиков, нужно почистить и сбросить до заводских."
        case .good:
            return "\(item.brand) \(item.model) \(item.storage). Без ремонтов, всё работает бодро, аккуратное ношение."
        case .refurbished:
            return "\(item.brand) \(item.model) \(item.storage). Полностью обслужен и готов к работе."
        }
    }

    func buyListing(_ listing: MarketListing, price: Int
