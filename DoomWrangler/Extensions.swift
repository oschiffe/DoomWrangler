import SwiftUI

// Extension for cleaner animation timings
extension Animation {
    static func easeInOut(duration: Double) -> Animation {
        Animation.timingCurve(0.42, 0, 0.58, 1, duration: duration)
    }
    
    static func bounce(duration: Double) -> Animation {
        Animation.spring(response: duration, dampingFraction: 0.6)
    }
}