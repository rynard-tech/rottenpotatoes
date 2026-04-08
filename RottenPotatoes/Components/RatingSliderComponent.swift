import SwiftUI

struct RatingSliderComponent: View {
    @Binding var value: Double
    var isSubmitting: Bool
    var onSubmit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your rating")
                .font(.headline)

            Slider(value: $value, in: -1...1, step: 0.01)
                .tint(value >= 0 ? .red : .blue)

            HStack {
                Text("-1.0")
                Spacer()
                Text(String(format: "%.2f", value))
                    .fontWeight(.semibold)
                Spacer()
                Text("+1.0")
            }
            .font(.caption)
            .foregroundStyle(AppTheme.secondaryText)

            Button(isSubmitting ? "Saving..." : "Submit Rating", action: onSubmit)
                .buttonStyle(.borderedProminent)
                .disabled(isSubmitting)
        }
        .padding()
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }
}
