import Foundation
import ZenLinkCore

/// One cleaned link, shown in the menu. Only links that were actually cleaned
/// end up here, and only in memory.
struct Activity: Identifiable {
    enum Source { case copied, clicked }

    let id = UUID()
    let date = Date()
    let source: Source
    let host: String
    let cleaned: String
    let removedCount: Int
}

/// The last few cleaned links, kept in memory only and lost when ZenLink quits.
/// Counters, the optional notification and this list are updated from one place.
@MainActor
final class ActivityLog: ObservableObject {
    @Published private(set) var items: [Activity] = []

    private let settings: AppSettings
    private let capacity = 5

    init(settings: AppSettings) {
        self.settings = settings
    }

    func record(_ result: CleaningResult, source: Activity.Source) {
        settings.recordCleaned()
        let host = URL(string: result.cleaned)?.host ?? ""

        if settings.keepRecentLinks {
            items.insert(Activity(source: source, host: host, cleaned: result.cleaned,
                                  removedCount: result.removedParameters.count), at: 0)
            if items.count > capacity { items.removeLast(items.count - capacity) }
        }
        if settings.showNotifications {
            Notifier.notifyCleaned(removedCount: result.removedParameters.count)
        }
    }

    func clear() { items.removeAll() }
}
