import SwiftUI

struct ResultView: View {
    let winner: String
    let score: Int
    let onBack: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 58, weight: .regular))
                .foregroundStyle(TableTheme.gold)
                .accessibilityHidden(true)

            Text("Winner: \(winner)")
                .font(.system(size: 34, weight: .bold, design: .serif))
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            Text("score: \(score)")
                .font(.title2.weight(.semibold))
                .foregroundStyle(TableTheme.gold)
                .monospacedDigit()

            Button(action: onBack) {
                Label("BACK TO MENU", systemImage: "arrow.uturn.backward")
            }
            .buttonStyle(TableButtonStyle())
            .accessibilityLabel("BACK TO MENU")
            .padding(.top, 8)
        }
        .padding(.horizontal, 42)
        .padding(.vertical, 22)
        .frame(maxWidth: 480)
        .background(.black.opacity(0.13), in: RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(TableTheme.gold.opacity(0.3))
        }
        .padding()
    }
}
