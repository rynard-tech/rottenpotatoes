import SwiftUI

struct IdeologyMeterView: View {
    let score: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [.blue, .purple, .red],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 10)
                .overlay(alignment: .leading) {
                    Circle()
                        .fill(AppTheme.markerFill)
                        .overlay(
                            Circle()
                                .stroke(AppTheme.border, lineWidth: 1)
                        )
                        .frame(width: 18, height: 18)
                        .offset(x: markerOffset)
                }

            Text(scoreLabel)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
        }
    }

    private var markerOffset: CGFloat {
        guard let score else { return 0 }
        return CGFloat((score + 1.0) / 2.0) * 220 - 9
    }

    private var scoreLabel: String {
        guard let score else { return "No score yet" }
        return String(format: "%.2f", score)
    }
}
