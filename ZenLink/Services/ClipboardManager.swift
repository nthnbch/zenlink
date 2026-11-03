import Foundation
import AppKit
import SwiftUI
import Combine

struct ClipboardActivity {
    let timestamp: Date
    let originalUrl: String
    let cleanedUrl: String?
    let wasChanged: Bool
    
    // Precomputed properties to avoid layout recursion
    let description: String
    let timeAgo: String
    
    init(timestamp: Date, originalUrl: String, cleanedUrl: String?, wasChanged: Bool) {
        self.timestamp = timestamp
        self.originalUrl = originalUrl
        self.cleanedUrl = cleanedUrl
        self.wasChanged = wasChanged
        
        // Precompute description
        if wasChanged {
            self.description = String(format: "activity_cleaned".localized, originalUrl)
        } else {
            self.description = String(format: "activity_ignored".localized, originalUrl)
        }
        
        // Precompute timeAgo
        let interval = Date().timeIntervalSince(timestamp)
        if interval < 60 {
            self.timeAgo = "time_now".localized
        } else if interval < 3600 {
            let minutes = Int(interval / 60)
            self.timeAgo = "\(minutes)m"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            self.timeAgo = "\(hours)h"
        } else {
            let days = Int(interval / 86400)
            self.timeAgo = "\(days)j"
        }
    }
}

class ClipboardManager: ObservableObject {
    @Published var recentActivity: [ClipboardActivity] = []
    @Published var dailyCleanedCount: Int = 0
    
    private var timer: Timer?
    private var lastClipboardContent: String = ""
    private var lastDailyCountReset: Date = Date()
    private let urlCleaner = URLCleaner()
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        resetDailyCountIfNeeded()
        requestNotificationPermission()
        
        // Observe changes to clipboard check interval - always on main thread
        AppSettings.shared.$clipboardCheckInterval
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.restartMonitoring()
            }
            .store(in: &cancellables)
        
        // Start monitoring after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            self?.startMonitoring()
        }
    }
    
    deinit {
        // Clean up on main thread if possible
        timer?.invalidate()
        timer = nil
        cancellables.removeAll()
    }
    
    func startMonitoring() {
        // Ensure on main thread
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.startMonitoring()
            }
            return
        }
        
        // Stop existing timer
        timer?.invalidate()
        
        // Create new timer on main RunLoop
        timer = Timer.scheduledTimer(withTimeInterval: AppSettings.shared.clipboardCheckInterval, repeats: true) { [weak self] _ in
            self?.checkClipboard()
        }
    }
    
    func stopMonitoring() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.stopMonitoring()
            }
            return
        }
        
        timer?.invalidate()
        timer = nil
    }
    
    private func restartMonitoring() {
        stopMonitoring()
        startMonitoring()
    }
    
    func resetDailyCount() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.resetDailyCount()
            }
            return
        }
        
        dailyCleanedCount = 0
        lastDailyCountReset = Date()
    }
    
    private func checkClipboard() {
        // Always run on main thread for simplicity
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.checkClipboard()
            }
            return
        }
        
        guard AppSettings.shared.isEnabled else { return }
        guard Bundle.main.bundleIdentifier != nil else { return }
        
        // Get clipboard content
        guard let currentContent = NSPasteboard.general.string(forType: .string),
              currentContent != lastClipboardContent,
              !currentContent.isEmpty else {
            return
        }
        
        lastClipboardContent = currentContent
        
        // Check if content is a valid URL
        guard isValidURL(currentContent) else { return }
        
        // Check if domain is excluded from cleaning
        if let url = URL(string: currentContent),
           let host = url.host?.lowercased(),
           AppSettings.shared.excludedDomains.contains(where: { host.contains($0) || $0.contains(host) }) {
            
            let activity = ClipboardActivity(
                timestamp: Date(),
                originalUrl: currentContent,
                cleanedUrl: nil,
                wasChanged: false
            )
            addActivity(activity)
            return
        }
        
        // Clean the URL
        let cleanedURL = urlCleaner.cleanURL(currentContent)
        let wasChanged = cleanedURL != currentContent
        
        if wasChanged {
            // Update clipboard
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(cleanedURL, forType: .string)
            
            // Update statistics
            AppSettings.shared.incrementTotalCleaned()
            dailyCleanedCount += 1
            
            // Show notification if enabled
            if AppSettings.shared.showNotifications {
                showNotification(originalURL: currentContent, cleanedURL: cleanedURL)
            }
        }
        
        let activity = ClipboardActivity(
            timestamp: Date(),
            originalUrl: currentContent,
            cleanedUrl: wasChanged ? cleanedURL : nil,
            wasChanged: wasChanged
        )
        addActivity(activity)
    }
    
    private func addActivity(_ activity: ClipboardActivity) {
        // Already on main thread, no delay needed
        updateActivityBatched(activity)
    }
    
    private func updateActivityBatched(_ activity: ClipboardActivity) {
        // Update without animation to prevent layout recursion
        recentActivity.insert(activity, at: 0)
        
        // Keep only the last 10 activities
        if recentActivity.count > 10 {
            recentActivity = Array(recentActivity.prefix(10))
        }
    }
    
    private func isValidURL(_ string: String) -> Bool {
        guard let url = URL(string: string),
              let scheme = url.scheme?.lowercased() else {
            return false
        }
        
        return scheme == "http" || scheme == "https"
    }
    
    private func resetDailyCountIfNeeded() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.resetDailyCountIfNeeded()
            }
            return
        }
        
        let calendar = Calendar.current
        if !calendar.isDate(lastDailyCountReset, inSameDayAs: Date()) {
            resetDailyCount()
        }
    }
    
    private func requestNotificationPermission() {
        // Notification permission handling
        // Note: Using deprecated NSUserNotification for compatibility
    }
    
    private func showNotification(originalURL: String, cleanedURL: String) {
        // Notifications currently disabled to avoid deprecated APIs
        // TODO: Implement using UNUserNotificationCenter for modern macOS versions
    }
}
