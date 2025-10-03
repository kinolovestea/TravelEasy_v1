//
//  MoodView.swift
//  TravelEasy
//
//  Created by Yu on 9/5/25.
//


import SwiftUI

// second screen to select mood
struct MoodView: View {
    @Environment(RecommendationViewModel.self) private var vm
    let onPick: (Mood) -> Void
    let onAppearReset: () -> Void
    
    private let tileWidth: CGFloat = 170
    private let tileHeight: CGFloat = 165

    var body: some View {
        VStack(spacing: 12) {
            Text("What do you look for?")
                .font(.system(size: 26, weight: .bold))

            Grid(horizontalSpacing: 21, verticalSpacing: 21) {
                GridRow {
                    moodTile(.chill)
                    moodTile(.adventurous)
                }
                GridRow {
                    moodTile(.peaceful)
                    moodTile(.vibrant)
                }
            }
            .padding()

            Spacer()
        }
        .padding()
        .navigationTitle(vm.prefs.origin)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { vm.resetForEnteringMood() }
    }

    @ViewBuilder
    private func moodTile(_ mood: Mood) -> some View {
        Button {
            vm.prefs.mood = mood
            onPick(mood)
        } label: {
            VStack(spacing: 8) {
                Text(mood.emoji).font(.system(size: 43))
                Text(mood.title).font(.title3).bold()
            }
            .frame(width: tileWidth, height: tileHeight)
            .foregroundColor(.white)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(gradient(for: mood))
                    .shadow(radius: 6, y: 3)
            )
        }
        .buttonStyle(.plain)
    }
    
    // add gradients to the tiles
    private func gradient(for mood: Mood) -> LinearGradient {
        switch mood {
        case .chill:
            return LinearGradient(colors: [Color(hex: "#FFCCFF"),
                                           Color(hex: "#33CCFF")],
                                  startPoint: .topLeading, endPoint: .bottomTrailing)
        case .adventurous:
            return LinearGradient(colors: [Color(hex: "#FAD0C4"),
                                           Color(hex: "#FF9A9E")],
                                  startPoint: .topLeading, endPoint: .bottomTrailing)
        case .peaceful:
            return LinearGradient(colors: [Color(hex: "#FBD385"),
                                           Color(hex: "#FDA085")],
                                  startPoint: .topLeading, endPoint: .bottomTrailing)
        case .vibrant:
            return LinearGradient(colors: [Color(hex: "#84FAB0"),
                                           Color(hex: "#8FD3F4")],
                                  startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
    

}

// hex color helper
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r, g, b, a: UInt64
        switch hex.count {
        case 3: (r, g, b, a) = ((int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17, 255)
        case 6: (r, g, b, a) = (int >> 16, int >> 8 & 0xFF, int & 0xFF, 255)
        case 8: (r, g, b, a) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:(r, g, b, a) = (0, 0, 0, 255)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

