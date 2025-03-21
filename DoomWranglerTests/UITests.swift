import XCTest
import SwiftUI
@testable import DoomWrangler

// Remove ViewInspector dependency for now
final class UITests: XCTestCase {
    
    func testFormatTime() {
        // Test minutes only
        let thirtyMinutes = formatTime(seconds: 30 * 60)
        XCTAssertEqual(thirtyMinutes, "30m")
        
        // Test hours and minutes
        let oneHourThirtyMinutes = formatTime(seconds: 90 * 60)
        XCTAssertEqual(oneHourThirtyMinutes, "1h 30m")
        
        // Test multiple hours
        let threeHours = formatTime(seconds: 3 * 60 * 60)
        XCTAssertEqual(threeHours, "3h 0m")
    }
}

// MARK: - Helper Struct for UI Testing
struct StatCard: View {
    let title: String
    let value: String
    let icon: () -> AnyView
    
    init(title: String, value: String, @ViewBuilder icon: @escaping () -> some View) {
        self.title = title
        self.value = value
        self.icon = { AnyView(icon()) }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 16, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
            
            HStack {
                VStack(alignment: .leading) {
                    Text(value)
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(hex: "FFD700"))
                }
                
                Spacer()
                
                icon()
            }
        }
        .padding()
        .background(Color(hex: "291D2B").opacity(0.7))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(hex: "8B4513"), lineWidth: 2)
        )
    }
} 