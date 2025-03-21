//
//  AppSelectionView.swift
//  DoomWrangler
//
//  Created for DoomWrangle App
//

import SwiftUI
// Import the file containing WesternBackgroundGenerator
import Foundation
import ManagedSettings
import FamilyControls
// We don't need to import DoomWrangler since this file is already part of that module

// This is a custom app selection view that doesn't use FamilyControls
struct AppSelectionView: View {
    @Binding var selection: ActivitySelection?
    @Environment(\.dismiss) private var dismiss
    @State private var showFamilyActivityPicker = false
    
    var body: some View {
        ZStack {
            // Western background
            Color(red: 0x29/255.0, green: 0x1D/255.0, blue: 0x2B/255.0) // Dark purple background
                .ignoresSafeArea()
            
            VStack(spacing: 15) {
                // Header
                Text("SELECT APPS TO MONITOR")
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 0xFF/255.0, green: 0xD7/255.0, blue: 0x00/255.0)) // Gold color
                    .padding()
                    .background(Color(red: 0x29/255.0, green: 0x1D/255.0, blue: 0x2B/255.0).opacity(0.8))
                    .cornerRadius(10)
                
                // Description
                Text("Choose which apps you want to monitor and limit your usage for.")
                    .font(.system(size: 16, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                // Current selection status
                if let selection = selection, selection.count > 0 {
                    Text("\(selection.count) apps selected")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.vertical, 5)
                } else {
                    Text("No apps selected")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.vertical, 5)
                }
                
                // Button to open the Family Activity picker
                Button(action: {
                    showFamilyActivityPicker = true
                }) {
                    HStack {
                        Image(systemName: "apps.iphone")
                            .font(.system(size: 20))
                        Text("Select Apps")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(red: 0x8B/255.0, green: 0x45/255.0, blue: 0x13/255.0)) // Brown color
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(red: 0xFF/255.0, green: 0xD7/255.0, blue: 0x00/255.0), lineWidth: 2) // Gold color
                    )
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
                
                Spacer()
                
                // Done button
                Button(action: {
                    dismiss()
                }) {
                    Text("DONE")
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color(red: 0x8B/255.0, green: 0x45/255.0, blue: 0x13/255.0)) // Brown color
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(red: 0xFF/255.0, green: 0xD7/255.0, blue: 0x00/255.0), lineWidth: 2) // Gold color
                        )
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .padding()
        }
        .familyActivityPicker(
            isPresented: $showFamilyActivityPicker,
            selection: Binding<FamilyActivitySelection>(
                get: { 
                    selection?.familyActivity ?? FamilyActivitySelection() 
                },
                set: { newValue in
                    selection = ActivitySelection(familyActivity: newValue)
                }
            )
        )
    }
}

// Preview
struct AppSelectionView_Previews: PreviewProvider {
    static var previews: some View {
        AppSelectionView(selection: .constant(ActivitySelection()))
    }
}