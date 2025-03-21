//
//  CowboyPixelArt.swift
//  DoomWrangler
//
//  Created for DoomWrangler App
//

import SwiftUI

// Structure to hold pixel grid data and color palette
@MainActor
struct PixelGrid: Equatable {
    // Each pixel is represented as a 0 (transparent) or 1-n (color index)
    let pixels: [[Int]]
    let colorPalette: [Color]
    
    // Initialize with pixels and color palette
    nonisolated init(pixels: [[Int]], colorPalette: [Color]) {
        self.pixels = pixels
        self.colorPalette = colorPalette
    }
    
    // Required by Equatable protocol
    static nonisolated func == (lhs: PixelGrid, rhs: PixelGrid) -> Bool {
        // Two pixel grids are equal if they have identical pixel arrays
        // We don't compare color palettes for animation equality checks
        lhs.pixels == rhs.pixels
    }
    
    // Static cowboy hat pattern
    static let cowboyHat = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,1,1,1,1,1,1,0,0,0,0,0],
            [0,0,0,0,1,1,1,1,1,1,1,1,0,0,0,0],
            [0,0,0,1,1,1,1,1,1,1,1,1,1,0,0,0],
            [0,0,0,0,0,1,1,1,1,1,1,0,0,0,0,0],
            [0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0],
            [0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,
            .brown  // Dark Brown
        ]
    )
    
    // Static cowboy animation frames - cowboy riding a horse with lasso
    static let frame1 = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,1,2,2,2,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,1,2,2,2,2,2,1,1,1,0,0,6,6,6,0,0,0,0,0,0],
            [0,0,0,0,1,2,3,2,3,2,1,1,5,5,5,6,0,0,0,0,0,0,0,0],
            [0,0,0,0,1,2,2,2,2,2,1,5,5,5,5,5,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,1,1,2,2,2,5,5,5,5,5,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,4,4,1,1,5,5,5,5,5,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,4,4,4,4,4,4,5,5,5,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,4,4,4,4,4,4,4,4,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,4,5,5,4,4,5,5,7,7,7,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,4,5,5,4,0,7,7,7,7,7,7,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,4,5,5,0,0,7,0,0,7,7,7,7,7,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,7,0,0,0,7,0,0,7,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,8,0,0,0,8,0,0,8,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,8,8,8,0,8,8,8,0,8,8,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,             // 0: Transparent
            .brown,             // 1: Dark Brown (hat/clothing)
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown (face)
            .black,             // 3: Black (eyes)
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue (jeans)
            .brown,             // 5: Brown (horse)
            .white,             // 6: White (lasso)
            Color(red: 0.63, green: 0.32, blue: 0.18),  // 7: Saddle/leather
            .black              // 8: Black (hooves)
        ]
    )
    
    static let frame2 = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,1,2,2,2,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,1,2,2,2,2,2,1,1,1,6,6,6,0,0,0,0,0,0,0,0],
            [0,0,0,0,1,2,3,2,3,2,1,1,5,5,6,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,1,2,2,2,2,2,1,5,5,5,5,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,1,1,2,2,2,5,5,5,5,5,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,4,4,1,1,5,5,5,5,5,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,4,4,4,4,4,4,5,5,5,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,4,4,4,4,4,4,4,4,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,4,5,5,4,4,5,5,7,7,7,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,4,5,5,4,0,7,7,7,7,7,7,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,4,5,5,0,0,7,0,0,7,7,7,7,7,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,7,0,0,0,7,0,0,7,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,8,0,0,0,8,0,0,8,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,8,8,8,0,8,8,8,0,8,8,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,             // 0: Transparent
            .brown,             // 1: Dark Brown (hat/clothing)
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown (face)
            .black,             // 3: Black (eyes)
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue (jeans)
            .brown,             // 5: Brown (horse)
            .white,             // 6: White (lasso)
            Color(red: 0.63, green: 0.32, blue: 0.18),  // 7: Saddle/leather
            .black              // 8: Black (hooves)
        ]
    )
    
    static let frame3 = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,1,1,1,1,0,0,0,0,0,6,6,0,0,0,0,0,0],
            [0,0,0,0,0,0,1,1,1,1,1,1,0,0,0,0,6,6,0,0,0,0,0,0],
            [0,0,0,0,0,0,1,1,1,1,1,1,0,0,0,6,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,1,2,2,2,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,1,2,2,2,2,2,1,1,1,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,1,2,3,2,3,2,1,1,5,5,5,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,1,2,2,2,2,2,1,5,5,5,5,5,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,1,1,2,2,2,5,5,5,5,5,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,4,4,1,1,5,5,5,5,5,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,4,4,4,4,4,4,5,5,5,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,4,4,4,4,4,4,4,4,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,4,5,5,4,4,5,5,7,7,7,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,4,5,5,4,0,7,7,7,7,7,7,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,4,5,5,0,0,7,0,0,7,7,7,7,7,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,7,0,0,7,0,0,0,7,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,8,0,0,8,0,0,0,8,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,8,8,8,0,8,8,8,0,8,8,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,             // 0: Transparent
            .brown,             // 1: Dark Brown (hat/clothing)
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown (face)
            .black,             // 3: Black (eyes)
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue (jeans)
            .brown,             // 5: Brown (horse)
            .white,             // 6: White (lasso)
            Color(red: 0.63, green: 0.32, blue: 0.18),  // 7: Saddle/leather
            .black              // 8: Black (hooves)
        ]
    )
    
    static let frame4 = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,1,1,1,1,0,0,0,0,0,6,6,6,0,0,0,0,0],
            [0,0,0,0,0,0,1,1,1,1,1,1,0,0,0,6,6,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,1,1,1,1,1,1,0,0,6,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,1,2,2,2,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,1,2,2,2,2,2,1,1,1,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,1,2,3,2,3,2,1,1,5,5,5,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,1,2,2,2,2,2,1,5,5,5,5,5,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,1,1,2,2,2,5,5,5,5,5,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,4,4,1,1,5,5,5,5,5,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,4,4,4,4,4,4,5,5,5,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,4,4,4,4,4,4,4,4,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,4,5,5,4,4,5,5,7,7,7,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,4,5,5,4,0,7,7,7,7,7,7,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,4,5,5,0,0,7,0,0,7,7,7,7,7,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,7,0,0,0,7,0,0,7,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,8,0,0,0,8,0,0,8,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,8,8,8,0,8,8,8,0,8,8,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,             // 0: Transparent
            .brown,             // 1: Dark Brown (hat/clothing)
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown (face)
            .black,             // 3: Black (eyes)
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue (jeans)
            .brown,             // 5: Brown (horse)
            .white,             // 6: White (lasso)
            Color(red: 0.63, green: 0.32, blue: 0.18),  // 7: Saddle/leather
            .black              // 8: Black (hooves)
        ]
    )
    
    // Frame 5: Cowboy with lasso above
    static let cowboy8x8_lassoAbove = Self(
        pixels: [
            [0, 0, 0, 6, 6, 0, 0, 0],
            [0, 0, 1, 1, 1, 1, 0, 0],
            [0, 0, 1, 1, 1, 1, 1, 0],
            [0, 0, 2, 2, 2, 2, 1, 0],
            [0, 0, 2, 3, 3, 2, 0, 0],
            [0, 1, 1, 2, 2, 1, 1, 0],
            [0, 0, 1, 4, 4, 1, 0, 0],
            [0, 0, 5, 0, 0, 5, 0, 0]
        ],
        colorPalette: [
            .clear,             // 0: Transparent
            .brown,             // 1: Dark Brown (hat/clothing)
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown (face)
            .black,             // 3: Black (eyes)
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue (jeans)
            .black,             // 5: Black (boots)
            .white              // 6: White (lasso)
        ]
    )
    
    // Frame 6: Cowboy celebrating
    static let cowboy8x8_celebrating = Self(
        pixels: [
            [0, 0, 1, 1, 1, 1, 0, 0],
            [0, 1, 1, 1, 1, 1, 1, 0],
            [0, 1, 2, 2, 2, 2, 1, 0],
            [0, 0, 2, 3, 3, 2, 0, 0],
            [0, 1, 1, 7, 7, 1, 1, 0],
            [6, 0, 1, 4, 4, 1, 0, 6],
            [0, 0, 4, 4, 4, 4, 0, 0],
            [0, 0, 5, 0, 0, 5, 0, 0]
        ],
        colorPalette: [
            .clear,             // 0: Transparent
            .brown,             // 1: Dark Brown (hat/clothing)
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown (face)
            .black,             // 3: Black (eyes)
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue (jeans)
            .black,             // 5: Black (boots)
            .white,             // 6: White (lasso)
            Color(hex: "FF0000")    // 7: Red (celebrating)
        ]
    )
    
    // Frame 5: Cowboy celebrating with hat
    static let cowboy8x8_celebrating = Self(
        pixels: [
            [0, 0, 0, 1, 1, 0, 0, 0],
            [0, 0, 1, 1, 1, 1, 0, 0],
            [0, 1, 1, 1, 1, 1, 1, 0],
            [0, 0, 2, 3, 3, 2, 0, 0],
            [0, 0, 2, 2, 2, 2, 0, 0],
            [0, 0, 2, 2, 2, 2, 0, 0],
            [0, 0, 4, 0, 0, 4, 0, 0],
            [0, 0, 5, 0, 0, 5, 0, 0]
        ],
        colorPalette: [
            .clear,                // 0: Transparent
            .brown,                // 1: Dark Brown (hat)
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown (face)
            .black,                // 3: Black (eyes)
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue (jeans)
            Color(hex: "8B4513"),  // 5: Brown (horse)
            Color(hex: "FFFFFF"),  // 6: White (lasso)
            Color(hex: "A0522D"),  // 7: Boots
            Color(hex: "1A1A1A"),  // 8: Boot bottoms
            Color(hex: "CD5C5C")   // 9: Red bandana
        ]
    )
    
    // Stardew Valley-inspired cow
    static let ranchCow = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,5,5,5,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,5,6,6,6,5,5,0,0,0,0],
            [0,0,0,0,0,0,0,0,5,6,3,6,5,5,0,0,0,0],
            [0,0,0,0,0,0,0,0,5,6,6,6,5,5,5,5,5,0],
            [0,0,0,0,0,0,0,5,5,5,5,5,5,5,5,5,5,0],
            [0,0,0,0,0,0,5,5,5,5,5,5,5,5,5,5,5,0],
            [0,0,0,0,0,5,5,5,5,5,5,5,5,5,5,5,5,0],
            [0,0,0,0,5,5,5,5,5,5,5,5,5,5,5,5,5,0],
            [0,0,0,5,5,5,5,5,5,5,5,5,5,0,0,0,0,0],
            [0,0,0,0,5,0,5,0,0,0,0,5,0,0,0,0,0,0],
            [0,0,0,0,5,0,5,0,0,0,0,5,0,0,0,0,0,0],
            [0,0,0,0,5,0,5,0,0,0,0,5,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,                // 0: Transparent
            .brown,                // 1: Dark Brown
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown
            .black,                // 3: Black (eyes)
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue
            Color(red: 0.2, green: 0.2, blue: 0.2),  // 5: Dark spots
            .white,                // 6: White (main body)
            Color(red: 0.63, green: 0.32, blue: 0.18),  // 7: Brown
            .black                 // 8: Hooves
        ]
    )
    
    // Stardew Valley-inspired chicken
    static let ranchChicken = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,11,11,0,0,0,0,0],
            [0,0,0,0,11,6,6,11,0,0,0,0],
            [0,0,0,11,6,6,6,6,11,0,0,0],
            [0,0,0,11,6,3,6,6,11,0,0,0],
            [0,0,0,11,6,6,6,6,11,0,0,0],
            [0,0,0,0,11,6,6,11,0,0,0,0],
            [0,0,11,11,11,11,11,11,11,0,0],
            [0,11,6,6,6,6,6,6,6,11,0,0],
            [11,6,6,6,6,6,6,6,6,6,11,0],
            [11,6,6,6,6,6,6,6,6,6,11,0],
            [0,11,11,0,11,0,11,0,11,11,0,0],
            [0,0,11,0,11,0,11,0,11,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,                // 0: Transparent
            .brown,                // 1: Dark Brown
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown
            .black,                // 3: Black (eyes)
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue
            Color(hex: "8B4513"),  // 5: Brown
            Color(hex: "FFFFFF"),  // 6: White (body)
            Color(hex: "A0522D"),  // 7: Brown
            Color(hex: "1A1A1A"),  // 8: Black
            Color(hex: "CD5C5C"),  // 9: Red
            Color(hex: "FFA500"),  // 10: Orange
            Color(hex: "FF6B6B")   // 11: Light red (comb/wattle)
        ]
    )
    
    // Sequence of 8x8 cowboy animation frames for MicroCowboyView
    static var cowboy8x8Sequence: [PixelGrid] = [
        cowboy8x8_lassoAbove,
        cowboy8x8_celebrating,
        cowboy8x8_lassoAbove,
        cowboy8x8_celebrating
    ]
    
    // WESTERADO-inspired horse
    static let ranchHorse = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,5,5,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,5,5,5,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,5,5,5,5,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,5,5,5,5,5,0,0,0,0],
            [0,0,0,0,0,0,0,0,5,5,5,5,5,5,5,0,0,0],
            [0,0,0,0,0,0,0,5,5,5,5,5,5,3,5,0,0,0],
            [0,0,0,0,0,0,5,5,5,5,5,5,5,5,5,5,0,0],
            [0,0,0,0,0,5,5,5,5,5,5,5,5,5,5,5,5,0],
            [0,0,0,0,5,5,5,5,5,5,5,5,5,5,5,5,5,0],
            [0,0,0,5,5,5,5,5,5,5,5,5,5,5,5,5,5,0],
            [0,0,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,0],
            [0,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,0,0],
            [0,5,5,5,5,5,5,5,5,5,5,5,0,0,0,0,0,0],
            [0,0,5,0,5,0,0,0,0,5,0,5,0,0,0,0,0,0],
            [0,0,8,0,8,0,0,0,0,8,0,8,0,0,0,0,0,0],
            [0,0,8,0,8,0,0,0,0,8,0,8,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,                // 0: Transparent
            .brown,                // 1: Dark Brown
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown
            .black,                // 3: Black (eyes)
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue
            .brown,                // 5: Brown (horse)
            .white,                // 6: White
            Color(red: 0.63, green: 0.32, blue: 0.18),  // 7: Saddle
            .black                 // 8: Hooves
        ]
    )
    
    // WESTERADO-inspired barn
    static let ranchBarn = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,1,1,1,1,1,0,0,0,0,0,0,0],
            [0,0,0,0,0,1,1,1,1,1,1,1,0,0,0,0,0,0],
            [0,0,0,0,1,1,7,7,7,7,1,1,1,0,0,0,0,0],
            [0,0,0,1,1,7,7,7,7,7,7,1,1,1,0,0,0,0],
            [0,0,1,1,7,7,7,7,7,7,7,7,1,1,1,0,0,0],
            [0,1,1,7,7,7,7,7,7,7,7,7,7,1,1,1,0,0],
            [1,1,5,5,5,5,5,5,5,5,5,5,5,5,1,1,1,0],
            [1,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,1,0],
            [1,5,5,3,3,5,5,3,3,5,5,3,3,5,5,5,1,0],
            [1,5,5,3,3,5,5,3,3,5,5,3,3,5,5,5,1,0],
            [1,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,1,0],
            [1,5,5,5,5,5,5,6,6,5,5,5,5,5,5,5,1,0],
            [1,5,5,5,5,5,5,6,6,5,5,5,5,5,5,5,1,0],
            [1,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,1,0],
            [1,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,1,0],
            [1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,                // 0: Transparent
            .brown,                // 1: Dark Brown
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown
            .black,                // 3: Black (eyes)
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue
            .brown,                // 5: Brown
            .white,                // 6: White (body)
            .red                   // 7: Red
        ]
    )
    
    // Stardew Valley-inspired fence
    static let ranchFence = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,5,0,0,0,5,0,0,0,5,0,0,0,5,0],
            [0,0,5,0,0,0,5,0,0,0,5,0,0,0,5,0],
            [0,0,5,0,0,0,5,0,0,0,5,0,0,0,5,0],
            [0,0,5,0,0,0,5,0,0,0,5,0,0,0,5,0],
            [0,0,5,5,5,5,5,5,5,5,5,5,5,5,5,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,5,5,5,5,5,5,5,5,5,5,5,5,5,0],
            [0,0,5,0,0,0,5,0,0,0,5,0,0,0,5,0],
            [0,0,5,0,0,0,5,0,0,0,5,0,0,0,5,0],
            [0,0,5,0,0,0,5,0,0,0,5,0,0,0,5,0],
            [0,0,5,0,0,0,5,0,0,0,5,0,0,0,5,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,                // 0: Transparent
            Color(hex: "4B3621"),  // 1: Dark Brown
            Color(hex: "FFCC99"),  // 2: Light brown
            .black,                // 3: Black
            Color(hex: "3E82BE"),  // 4: Blue
            Color(hex: "A0522D"),  // 5: Brown (wood)
            Color(hex: "FFFFFF"),  // 6: White
            Color(hex: "CD5C5C"),  // 7: Red
            Color(hex: "1A1A1A")   // 8: Black
        ]
    )
    
    // Stardew Valley-inspired windmill
    static let ranchWindmill = Self(
        pixels: [
            [0,0,0,0,0,0,0,5,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,5,5,5,0,0,0,0,0,0,0],
            [0,0,0,0,0,5,5,5,5,5,0,0,0,0,0,0],
            [0,0,0,0,5,5,6,6,6,5,5,0,0,0,0,0],
            [0,0,0,0,0,0,6,6,6,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,6,6,6,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,6,6,6,0,0,0,0,0,0,0],
            [0,0,0,0,0,5,6,6,6,5,0,0,0,0,0,0],
            [0,0,0,0,5,5,6,6,6,5,5,0,0,0,0,0],
            [0,0,0,5,5,5,6,6,6,5,5,5,0,0,0,0],
            [0,0,5,5,5,5,5,5,5,5,5,5,5,0,0,0],
            [0,0,0,0,0,0,5,5,5,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,5,5,5,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,5,5,5,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,5,5,5,0,0,0,0,0,0,0],
            [0,0,0,0,5,5,5,5,5,5,0,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,                // 0: Transparent
            Color(hex: "4B3621"),  // 1: Dark Brown
            Color(hex: "FFCC99"),  // 2: Light brown
            .black,                // 3: Black
            Color(hex: "3E82BE"),  // 4: Blue
            Color(hex: "8B4513"),  // 5: Brown (wood)
            Color(hex: "EEEEEE"),  // 6: White (tower)
            Color(hex: "CD5C5C"),  // 7: Red
            Color(hex: "1A1A1A")   // 8: Black
        ]
    )
    
    // Pixelated app item for lasso game
    static let tumbleweed = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,12,12,12,12,0,0,0,0],
            [0,0,0,12,12,12,12,12,12,0,0,0],
            [0,0,12,12,12,12,12,12,12,12,0,0],
            [0,12,12,12,12,12,12,12,12,12,12,0],
            [0,12,12,12,12,12,12,12,12,12,12,0],
            [0,12,12,12,12,12,12,12,12,12,12,0],
            [0,12,12,12,12,12,12,12,12,12,12,0],
            [0,0,12,12,12,12,12,12,12,12,0,0],
            [0,0,0,12,12,12,12,12,12,0,0,0],
            [0,0,0,0,12,12,12,12,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,                 // 0: Transparent
            Color(hex: "4B3621"),   // 1: Dark Brown
            Color(hex: "FFCC99"),   // 2: Light brown
            .black,                 // 3: Black
            Color(hex: "3E82BE"),   // 4: Blue
            Color(hex: "8B4513"),   // 5: Brown
            Color(hex: "FFFFFF"),   // 6: White
            Color(hex: "A0522D"),   // 7: Brown
            Color(hex: "1A1A1A"),   // 8: Black
            Color(hex: "CD5C5C"),   // 9: Red
            Color(hex: "FF9999"),   // 10: Pink
            Color(hex: "FF6B6B"),   // 11: Light red
            Color(hex: "BFA76F")    // 12: Tumbleweed tan
        ]
    )
    
    // Pixelated cactus for lasso game targets
    static let cactus = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,13,13,0,0,0,0,0,0],
            [0,0,0,0,13,13,13,13,0,0,0,0,0],
            [0,0,0,0,13,13,13,13,0,0,0,0,0],
            [0,0,13,13,13,13,13,13,0,0,0,0,0],
            [0,0,13,13,13,13,13,13,0,0,0,0,0],
            [0,0,0,0,13,13,13,13,0,0,0,0,0],
            [0,0,0,0,13,13,13,13,0,0,0,0,0],
            [0,0,0,0,13,13,13,13,0,0,0,0,0],
            [0,0,0,0,13,13,13,13,0,0,0,0,0],
            [0,0,0,0,13,13,13,13,0,0,0,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [
            .clear,                 // 0: Transparent
            .brown,                 // 1: Dark Brown
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown
            .black,                 // 3: Black
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue
            .brown,                 // 5: Brown
            .white,                 // 6: White
            Color(red: 0.63, green: 0.32, blue: 0.18),  // 7: Brown
            .black,                 // 8: Black
            Color(red: 0.8, green: 0.36, blue: 0.36),   // 9: Red
            Color(red: 1.0, green: 0.6, blue: 0.6),     // 10: Pink
            Color(red: 1.0, green: 0.42, blue: 0.42),   // 11: Light red
            Color(red: 0.75, green: 0.65, blue: 0.44),  // 12: Tan
            Color(red: 0.18, green: 0.45, blue: 0.27)   // 13: Cactus green
        ]
    )
    
    // MARK: - Cowboy 8x8 Animation Sequence
    
    // Frame 1: Cowboy standing
    static let cowboy8x8_standing = Self(
        pixels: [
            [0, 0, 1, 1, 1, 1, 0, 0],
            [0, 1, 1, 1, 1, 1, 1, 0],
            [0, 1, 2, 2, 2, 2, 1, 0],
            [0, 0, 2, 3, 3, 2, 0, 0],
            [0, 1, 1, 2, 2, 1, 1, 0],
            [0, 0, 1, 4, 4, 1, 0, 0],
            [0, 0, 4, 4, 4, 4, 0, 0],
            [0, 0, 5, 0, 0, 5, 0, 0]
        ],
        colorPalette: [
            .clear,             // 0: Transparent
            .brown,             // 1: Dark Brown (hat/clothing)
            Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown (face)
            .black,             // 3: Black (eyes)
            Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue (jeans)
            .black              // 5: Black (boots)
        ]
    )
    
    // Default color palette for lasso animations
    static let defaultLassoColors: [Color] = [
        .clear,             // 0: Transparent
        .brown,             // 1: Dark Brown (hat/clothing)
        Color(red: 1.0, green: 0.8, blue: 0.6),  // 2: Light brown (face)
        .black,             // 3: Black (eyes)
        Color(red: 0.24, green: 0.51, blue: 0.75),  // 4: Blue (jeans)
        .black,             // 5: Black (boots)
        .white              // 6: White (lasso)
    ]
    
    // Frame 2: Cowboy lasso right
    static let cowboy8x8_lassoRight = Self(
        pixels: [
            [0, 0, 1, 1, 1, 1, 0, 0],
            [0, 1, 1, 1, 1, 1, 1, 6],
            [0, 1, 2, 2, 2, 2, 1, 0],
            [0, 0, 2, 3, 3, 2, 0, 0],
            [0, 0, 2, 3, 3, 2, 0, 0],
            [0, 0, 2, 2, 2, 2, 0, 0],
            [0, 0, 4, 0, 0, 4, 0, 0],
            [0, 0, 5, 0, 0, 5, 0, 0]
        ],
        colorPalette: defaultLassoColors
    )
    
    // Frame 3: Cowboy lasso up
    static let cowboy8x8_lassoUp = Self(
        pixels: [
            [0, 0, 1, 1, 6, 1, 0, 0],
            [0, 1, 1, 1, 1, 1, 1, 0],
            [0, 1, 2, 2, 2, 2, 1, 0],
            [0, 0, 2, 3, 3, 2, 0, 0],
            [0, 1, 1, 2, 2, 1, 1, 0],
            [0, 0, 1, 4, 4, 1, 0, 0],
            [0, 0, 4, 4, 4, 4, 0, 0],
            [0, 0, 5, 0, 0, 5, 0, 0]
        ],
        colorPalette: [
            .clear,             // 0: Transparent
            Color(hex: "4B3621"),  // 1: Dark Brown (hat/clothing)
            Color(hex: "FFCC99"),  // 2: Light brown (face)
            .black,             // 3: Black (eyes)
            Color(hex: "3E82BE"),  // 4: Blue (jeans)
            Color(hex: "1A1A1A"),  // 5: Black (boots)
            Color(hex: "FFFFFF")   // 6: White (lasso)
        ]
    )
    
    // Frame 4: Cowboy lasso left
    static let cowboy8x8_lassoLeft = Self(
        pixels: [
            [0, 0, 1, 1, 1, 1, 0, 0],
            [6, 1, 1, 1, 1, 1, 1, 0],
            [0, 1, 2, 2, 2, 2, 1, 0],
            [0, 0, 2, 3, 3, 2, 0, 0],
            [0, 1, 1, 2, 2, 1, 1, 0],
            [0, 0, 1, 4, 4, 1, 0, 0],
            [0, 0, 4, 4, 4, 4, 0, 0],
            [0, 0, 5, 0, 0, 5, 0, 0]
        ],
        colorPalette: [
            .clear,             // 0: Transparent
            Color(hex: "4B3621"),  // 1: Dark Brown (hat/clothing)
            Color(hex: "FFCC99"),  // 2: Light brown (face)
            .black,             // 3: Black (eyes)
            Color(hex: "3E82BE"),  // 4: Blue (jeans)
            Color(hex: "1A1A1A"),  // 5: Black (boots)
            Color(hex: "FFFFFF")   // 6: White (lasso)
        ]
    )
    
    // Frame 5: Cowboy with lasso above
    
    // Rose art
    static let rose = Self(
        pixels: [
            [0,0,0,0,0,0,0,0,0,0,0,0,0],
            [0,0,0,0,0,0,3,3,0,0,0,0,0],
            [0,0,0,0,0,3,1,1,3,0,0,0,0],
            [0,0,0,3,1,1,1,1,3,0,0,0,0],
            [0,0,3,1,1,1,1,1,1,3,0,0,0],
            [0,0,3,1,1,1,1,1,1,3,0,0,0],
            [0,0,0,3,1,1,1,1,3,0,0,0,0],
            [0,0,2,2,0,3,3,0,2,2,0,0,0],
            [0,0,2,2,2,2,2,2,2,2,0,0,0],
            [0,0,0,2,2,2,2,2,2,2,0,0,0],
            [0,0,0,0,2,2,2,2,2,0,0,0,0],
            [0,0,0,3,3,0,0,3,3,0,0,0,0],
            [0,0,3,3,3,3,3,3,3,3,3,0,0],
            [0,0,3,0,3,3,3,3,3,3,0,3,0,0],
            [0,0,0,0,0,0,0,0,0,0,0,0,0,0]
        ],
        colorPalette: [Color(red: 0.96, green: 0.76, blue: 0.76), Color(red: 0.94, green: 0.5, blue: 0.5), Color(red: 0.8, green: 0.36, blue: 0.36), Color.black]
    )
}

// Main class for managing the cowboy pixel art assets
@MainActor
struct CowboyPixelArt {
    // Default frame for when a specific frame isn't provided
    static let defaultFrame = PixelGrid.cowboy8x8_standing
    
    // Helper to get color from hex code
    static func colorFromHex(_ hex: String) -> Color {
        var hexString = hex
        if hex.hasPrefix("#") {
            hexString = String(hex.dropFirst())
        }
        return Color(hex: hexString)
    }
}


// Animation controller for the cowboy
@MainActor
class CowboyAnimationController: ObservableObject {
    @Published var currentFrameIndex = 0
    @Published var isAnimating = false
    @Published var position = CGPoint(x: 100, y: 100)
    @Published var lassoPosition = CGPoint(x: 0, y: 0)
    @Published var lassoScale: CGFloat = 1.0
    @Published var lassoRotation: Double = 0
    
    // Array of cowboy animation frames
    let frames: [PixelGrid] = [
        PixelGrid.cowboy8x8_standing,
        PixelGrid.frame2,
        PixelGrid.frame3,
        PixelGrid.frame4
    ]
    
    private var timer: Timer?
    private var lassoTimer: Timer?
    
    func startAnimation(screenWidth: CGFloat) {
        guard !isAnimating else { return }
        
        isAnimating = true
        position = CGPoint(x: 100, y: 100) // Reset to start position
        
        // Frame animation timer (switch between frames)
        timer = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            withAnimation(.easeInOut(duration: 0.1)) {
                self.currentFrameIndex = (self.currentFrameIndex + 1) % self.frames.count
            }
        }
        
        // Lasso animation
        lassoTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            withAnimation(.linear(duration: 0.05)) {
                self.lassoRotation += 15
                
                // Make the lasso "pulse" slightly
                let pulseAmount = sin(Double(self.lassoRotation) / 10) * 0.1
                self.lassoScale = 1.0 + CGFloat(pulseAmount)
            }
        }
        
        // Position animation (move across screen)
        withAnimation(.linear(duration: 5.0)) {
            self.position = CGPoint(x: screenWidth + 150, y: 100)
        }
        
        // Stop animation after it completes
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.5) { [weak self] in
            self?.stopAnimation()
        }
    }
    
    func stopAnimation() {
        timer?.invalidate()
        timer = nil
        lassoTimer?.invalidate()
        lassoTimer = nil
        isAnimating = false
    }
    
    var currentFrame: PixelGrid {
        frames[currentFrameIndex]
    }
}

// Main view for displaying the cowboy animation with text
struct CowboyPixelArtAnimationView: View {
    @StateObject private var controller = CowboyAnimationController()
    @State private var screenWidth: CGFloat = UIScreen.main.bounds.width
    @State private var message = "Wrangle that doom, partner!"
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background layer (optional semi-transparent overlay)
                Color.black.opacity(0.3)
                    .edgesIgnoringSafeArea(.all)
                
                // Cowboy with speech bubble
                VStack {
                    // Speech bubble
                    if controller.position.x > 50 && controller.position.x < screenWidth - 50 {
                        Text(message)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(Color.black, lineWidth: 2)
                                    )
                            )
                            .offset(y: -20)
                            .transition(.opacity)
                    }
                    
                    // Cowboy pixel art
                    ColorPixelArtView(pixelGrid: controller.currentFrame, pixelSize: 5)
                        .frame(width: 80, height: 80)
                }
                .position(controller.position)
            }
            .onAppear {
                screenWidth = geometry.size.width
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    controller.startAnimation(screenWidth: screenWidth)
                }
            }
        }
    }
    
    // Start the animation
    func startAnimation() {
        controller.startAnimation(screenWidth: screenWidth)
    }
}

// Preview provider
struct CowboyPixelArtAnimationView_Previews: PreviewProvider {
    static var previews: some View {
        CowboyPixelArtAnimationView()
            .previewLayout(.fixed(width: 320, height: 200))
    }
}

// Class to provide art for ranch items
@MainActor
class RanchItemArt {
    // Helper to get appropriate pixel art for different ranch items
    static func getArtForType(_ type: RanchItemType) -> PixelGrid? {
        switch type {
        case .pig:
            return createPixelGrid(pixels: [
                [0, 0, 0, 0, 0, 0, 0, 0],
                [0, 0, 1, 1, 1, 0, 0, 0],
                [0, 1, 2, 2, 2, 1, 0, 0],
                [1, 2, 3, 2, 3, 2, 1, 0],
                [1, 2, 2, 2, 2, 2, 1, 0],
                [1, 2, 2, 2, 2, 2, 1, 0],
                [0, 1, 1, 1, 1, 1, 0, 0],
                [0, 0, 0, 0, 0, 0, 0, 0]
            ], colorPalette: [
                .clear,  // 0: Transparent
                .black,  // 1: Outline
                Color(red: 1.0, green: 0.75, blue: 0.75),  // 2: Pink body
                .black   // 3: Eyes
            ])
        case .sheep:
            return createPixelGrid(pixels: [
                [0, 0, 0, 0, 0, 0, 0, 0],
                [0, 0, 1, 1, 1, 1, 0, 0],
                [0, 1, 2, 2, 2, 2, 1, 0],
                [1, 2, 3, 2, 3, 2, 2, 1],
                [1, 2, 2, 2, 2, 2, 2, 1],
                [1, 2, 2, 2, 2, 2, 2, 1],
                [0, 1, 1, 1, 1, 1, 1, 0],
                [0, 0, 0, 0, 0, 0, 0, 0]
            ], colorPalette: [
                .clear,  // 0: Transparent
                .black,  // 1: Outline
                .white,  // 2: Wool
                .black   // 3: Eyes
            ])
        case .cow:
            return createPixelGrid(pixels: [
                [0, 0, 0, 0, 0, 0, 0, 0],
                [0, 0, 1, 1, 1, 1, 0, 0],
                [0, 1, 2, 2, 2, 2, 1, 0],
                [1, 2, 3, 2, 3, 2, 2, 1],
                [1, 2, 2, 2, 2, 2, 2, 1],
                [1, 2, 2, 2, 2, 2, 2, 1],
                [0, 1, 0, 1, 1, 0, 1, 0],
                [0, 1, 0, 1, 1, 0, 1, 0]
            ], colorPalette: [
                .clear,  // 0: Transparent
                .black,  // 1: Outline
                .white,  // 2: Body
                .black   // 3: Eyes
            ])
        case .chicken:
            return createPixelGrid(pixels: [
                [0, 0, 0, 0, 0, 0, 0, 0],
            return createPixelGrid(
                pixels: [
                    [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
                    [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
                    [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
                    [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
                    [0,0,0,0,0,6,6,6,6,0,0,0,0,0,0,0],
                    [0,0,0,0,6,6,6,6,6,6,0,0,0,0,0,0],
                    [0,0,0,6,6,6,6,6,6,6,6,0,0,0,0,0],
                    [0,0,0,6,6,3,6,6,3,6,6,0,0,0,0,0],
                    [0,0,0,6,6,6,6,6,6,6,6,0,0,0,0,0],
                    [0,0,0,6,6,10,10,10,6,6,0,0,0,0,0],
                    [0,0,0,0,6,6,6,6,6,0,0,0,0,0,0,0],
                    [0,0,0,0,0,6,6,6,0,0,0,0,0,0,0,0],
                    [0,0,0,0,0,6,0,6,0,0,0,0,0,0,0,0],
                    [0,0,0,0,0,6,0,6,0,0,0,0,0,0,0,0]
                ],
                colorPalette: [
                    .clear,     // 0: Transparent
                    .brown,     // 1: Brown
                    .black,     // 2: Black
                    .black,     // 3: Black (eyes)
                    .blue,      // 4: Blue
                    .brown,     // 5: Brown
                    Color(red: 1.0, green: 0.8, blue: 0.8),  // 6: Pink (pig)
                    .brown,     // 7: Brown
                    .black,     // 8: Black
                    .red,       // 9: Red
                    .red        // 10: Snout
                ]
            )
        case .sheep:
            return createPixelGrid(
                pixels: [
                    [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
                    [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
                    [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
                    [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
                    [0,0,0,0,0,6,6,6,6,0,0,0,0,0,0,0],
                    [0,0,0,0,6,6,6,6,6,6,0,0,0,0,0,0],
                    [0,0,0,6,6,6,6,6,6,6,6,0,0,0,0,0],
                    [0,0,0,6,6,3,6,6,3,6,6,0,0,0,0,0],
                    [0,0,0,6,6,6,6,6,6,6,6,0,0,0,0,0],
                    [0,0,0,6,6,6,6,6,6,6,6,0,0,0,0,0],
                    [0,0,0,0,6,6,6,6,6,0,0,0,0,0,0,0],
                    [0,0,0,0,0,6,6,6,0,0,0,0,0,0,0,0],
                    [0,0,0,0,0,5,0,5,0,0,0,0,0,0,0,0],
                    [0,0,0,0,0,5,0,5,0,0,0,0,0,0,0,0]
                ],
                colorPalette: [
                    .clear,     // 0: Transparent
                    .brown,     // 1: Brown
                    .black,     // 2: Black
                    .black,     // 3: Black (eyes)
                    .blue,      // 4: Blue
                    .brown,     // 5: Brown (legs)
                    .white,     // 6: White (wool)
                    .brown,     // 7: Brown
                    .black,     // 8: Black
                    .red,       // 9: Red
                    .pink       // 10: Pink
                ]
            )
        case .cow:
            return PixelGrid.ranchCow
        case .chicken:
            return PixelGrid.ranchChicken
        }
    }
    
    // Helper to create a PixelGrid with the right type annotation
    private static func createPixelGrid(pixels: [[Int]], colorPalette: [Color]) -> PixelGrid {
        return PixelGrid(pixels: pixels, colorPalette: colorPalette)
    }
}