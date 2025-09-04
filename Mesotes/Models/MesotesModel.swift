import Foundation
import Combine

enum ProductType: String, CaseIterable, Identifiable, Codable {
    case cigarettes = "Cigarettes"
    case vape = "Vape"
    case snus = "Snus"
    var id: String { rawValue }
}

final class MesotesModel: ObservableObject {
    // MARK: - Published state
    @Published var lastSmokeDate: Date { didSet { saveLastSmokeDate() } }
    @Published var breakIntervalMinutes: Int { didSet { saveBreakInterval() } }
    @Published var now: Date = Date()

    @Published var productType: ProductType { didSet { saveProductType() } }
    @Published var nicotineMgPerUnit: Double { didSet { saveNicotineMgPerUnit() } }
    @Published var dailyNicotineMg: Double { didSet { saveDailyNicotine() } }

    // MARK: - Private
    private let defaults = UserDefaults.standard
    private var timerCancellable: AnyCancellable?
    private var midnightTimer: AnyCancellable?

    private enum Keys {
        static let lastSmokeDate   = "lastSmokeDate"
        static let breakInterval   = "breakIntervalMinutes"
        static let productType     = "productType"
        static let nicotinePerUnit = "nicotineMgPerUnit"
        static let dailyNicotine   = "dailyNicotineMg"
        static let lastDailyReset  = "lastDailyReset" // yyyy-MM-dd
    }

    // MARK: - Init
    init() {
        // 1) Initialize ALL stored properties (no method calls)
        // lastSmokeDate
        let initialLastSmoke: Date =
            (UserDefaults.standard.object(forKey: Keys.lastSmokeDate) as? Date)
            ?? Date().addingTimeInterval(-4 * 60 * 60)
        self.lastSmokeDate = initialLastSmoke

        // breakInterval
        let savedBreak = UserDefaults.standard.integer(forKey: Keys.breakInterval)
        self.breakIntervalMinutes = savedBreak > 0 ? savedBreak : 90

        // productType
        let initialProductType: ProductType = {
            if let raw = UserDefaults.standard.string(forKey: Keys.productType),
               let v = ProductType(rawValue: raw) { return v }
            return .cigarettes
        }()
        self.productType = initialProductType

        // nicotine per unit
        let savedPerUnit = UserDefaults.standard.double(forKey: Keys.nicotinePerUnit)
        self.nicotineMgPerUnit = savedPerUnit > 0 ? savedPerUnit : 1.0

        // daily nicotine
        self.dailyNicotineMg = UserDefaults.standard.double(forKey: Keys.dailyNicotine)

        // 2) NOW it's safe to interact with self — but to keep the compiler happy,
        //    write directly to UserDefaults here instead of calling instance methods.
        if UserDefaults.standard.object(forKey: Keys.lastSmokeDate) == nil {
            defaults.set(self.lastSmokeDate, forKey: Keys.lastSmokeDate)
        }
        if UserDefaults.standard.object(forKey: Keys.productType) == nil {
            defaults.set(self.productType.rawValue, forKey: Keys.productType)
        }
        if UserDefaults.standard.object(forKey: Keys.breakInterval) == nil {
            defaults.set(self.breakIntervalMinutes, forKey: Keys.breakInterval)
        }
        if UserDefaults.standard.object(forKey: Keys.nicotinePerUnit) == nil {
            defaults.set(self.nicotineMgPerUnit, forKey: Keys.nicotinePerUnit)
        }

        // Tick "now" every second
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] date in self?.now = date }

        // Daily reset at midnight
        scheduleMidnightResetIfNeeded()
        performResetIfDayChanged()
    }

    deinit {
        timerCancellable?.cancel()
        midnightTimer?.cancel()
    }

    // MARK: - Derived
    var elapsed: TimeInterval { now.timeIntervalSince(lastSmokeDate) }

    var formattedElapsed: String {
        let total = Int(max(0, elapsed))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0
            ? String(format: "%dh %02dm %02ds", h, m, s)
            : String(format: "%dm %02ds", m, s)
    }

    // MARK: - Intents
    func markSmokedNow() {
        lastSmokeDate = Date()
        dailyNicotineMg = max(0, dailyNicotineMg + max(0, nicotineMgPerUnit))
        scheduleNextBreak()
    }

    func scheduleNextBreak() {
        breakIntervalMinutes = max(1, breakIntervalMinutes)
        let fire = Date().addingTimeInterval(TimeInterval(breakIntervalMinutes * 60))
        Task {
            await NotificationHelper.schedule(
                title: "Smoke break",
                body: motivationalBody(),
                at: fire,
                identifier: "nextSmokeBreak"
            )
        }
    }

    // MARK: - Helpers
    private func motivationalBody() -> String {
        switch productType {
        case .cigarettes: return "Time for a smoke break. Relax yourself and enjoy — mindfully."
        case .vape:       return "Time for a vape break. Breathe, reset, and take it easy."
        case .snus:       return "Time for a snus break. Pause a moment and unwind."
        }
    }

    // MARK: - Daily reset
    private func scheduleMidnightResetIfNeeded() {
        midnightTimer?.cancel()
        let cal = Calendar.current
        let now = Date()
        if let nextMidnight = cal.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 0, second: 0),
            matchingPolicy: .strict,
            direction: .forward
        ) {
            let interval = nextMidnight.timeIntervalSince(now)
            midnightTimer = Timer.publish(every: interval, on: .main, in: .common)
                .autoconnect()
                .sink { [weak self] _ in
                    self?.resetDailyIfNeeded(force: true)
                    self?.scheduleMidnightResetIfNeeded()
                }
        }
    }

    private func performResetIfDayChanged() { resetDailyIfNeeded(force: false) }

    private func resetDailyIfNeeded(force: Bool) {
        let todayKey = formattedDate(Date())
        let lastKey = defaults.string(forKey: Keys.lastDailyReset)
        if force || lastKey != todayKey {
            dailyNicotineMg = 0
            defaults.set(todayKey, forKey: Keys.lastDailyReset)
        }
    }

    private func formattedDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.calendar = .current
        f.locale = .current
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    // MARK: - Persistence (used outside init)
    private func saveLastSmokeDate()     { defaults.set(lastSmokeDate, forKey: Keys.lastSmokeDate) }
    private func saveBreakInterval()     { defaults.set(breakIntervalMinutes, forKey: Keys.breakInterval) }
    private func saveProductType()       { defaults.set(productType.rawValue, forKey: Keys.productType) }
    private func saveNicotineMgPerUnit() { defaults.set(nicotineMgPerUnit, forKey: Keys.nicotinePerUnit) }
    private func saveDailyNicotine()     { defaults.set(dailyNicotineMg, forKey: Keys.dailyNicotine) }
}
