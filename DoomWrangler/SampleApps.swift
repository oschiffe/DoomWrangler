import Foundation

/// Struct to represent app information for sample apps
struct AppInfo {
    let id: String
    let name: String
}

/// A simple class with basic app info for reference
class SampleApps {
    /// Sample apps for reference by ID
    static var sampleApps: [AppInfo] = [
        AppInfo(id: "com.apple.MobileSMS", name: "Messages"),
        AppInfo(id: "com.apple.mobilesafari", name: "Safari"),
        AppInfo(id: "com.apple.camera", name: "Camera"),
        AppInfo(id: "com.apple.mobileslideshow", name: "Photos"),
        AppInfo(id: "com.apple.AppStore", name: "App Store"),
        AppInfo(id: "com.apple.Preferences", name: "Settings")
    ]
    
    /// Get app name from ID
    static func getAppName(forId appId: String) -> String {
        return sampleApps.first(where: { $0.id == appId })?.name ?? "Unknown App"
    }
} 