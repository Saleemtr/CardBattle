import SwiftUI

@MainActor
final class GameViewModel: ObservableObject {
    static let totalRounds = 10
    static let roundDuration = 5   // every 5 seconds the cards flip
    static let showDuration = 3    // cards stay face up for 3 seconds
    static let flipDelay: UInt64 = 600_000_000 // flip animation (0.5s) + small pause

    @Published var playerCard: Card?
    @Published var pcCard: Card?
    @Published var isFaceUp = false
    @Published var playerScore = 0
    @Published var pcScore = 0
    @Published var countdown = GameViewModel.roundDuration
    @Published var round = 0

    private var task: Task<Void, Never>?

    func start(onFinish: @escaping (_ playerWon: Bool) -> Void) {
        guard task == nil else { return }
        task = Task { [weak self] in
            for _ in 1...Self.totalRounds {
                guard let self, !Task.isCancelled else { return }
                self.round += 1

                // Each round lasts 5 seconds: cards flip face up, shown 3 sec, then flip back.
                for second in 0..<Self.roundDuration {
                    if Task.isCancelled { return }
                    self.countdown = Self.roundDuration - second
                    if second == 0 {
                        // Flip the cards first, update the score only after the flip animation ends
                        self.reveal()
                        try? await Task.sleep(nanoseconds: Self.flipDelay)
                        if Task.isCancelled { return }
                        self.updateScore()
                        try? await Task.sleep(nanoseconds: 1_000_000_000 - Self.flipDelay)
                        continue
                    }
                    if second == Self.showDuration { self.isFaceUp = false }
                    try? await Task.sleep(nanoseconds: 1_000_000_000)
                }
            }
            guard let self, !Task.isCancelled else { return }
            // Tie -> the house (PC) wins
            onFinish(self.playerScore > self.pcScore)
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }

    private func reveal() {
        playerCard = Card.random()
        pcCard = Card.random()
        isFaceUp = true
    }

    private func updateScore() {
        guard let p = playerCard, let c = pcCard else { return }
        if p.strength > c.strength {
            playerScore += 1
        } else if c.strength > p.strength {
            pcScore += 1
        }
        // equal cards -> ignored
    }
}

struct GameView: View {
    @EnvironmentObject var locationManager: LocationManager
    @AppStorage("playerName") private var playerName: String = ""
    @StateObject private var vm = GameViewModel()

    let onFinish: (_ winner: String, _ score: Int) -> Void

    var body: some View {
        let playerOnEast = locationManager.side == .east

        HStack(alignment: .center, spacing: 18) {
            if playerOnEast {
                pcColumn
                timerColumn
                playerColumn
            } else {
                playerColumn
                timerColumn
                pcColumn
            }
        }
        .padding(.horizontal, 26)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            vm.start { playerWon in
                if playerWon {
                    onFinish(playerName, vm.playerScore)
                } else {
                    onFinish("PC", vm.pcScore)
                }
            }
        }
        .onDisappear { vm.stop() }
    }

    private var playerColumn: some View {
        PlayerColumn(name: playerName, score: vm.playerScore,
                     card: vm.playerCard, isFaceUp: vm.isFaceUp)
    }

    private var pcColumn: some View {
        PlayerColumn(name: "PC", score: vm.pcScore,
                     card: vm.pcCard, isFaceUp: vm.isFaceUp)
    }

    private var timerColumn: some View {
        VStack(spacing: 15) {
            Text("Round \(vm.round)/\(GameViewModel.totalRounds)")
                .font(.subheadline.weight(.semibold))
                .accessibilityIdentifier("round")
                .foregroundStyle(TableTheme.muted)
                .lineLimit(1)

            ZStack {
                Circle().strokeBorder(.white.opacity(0.12), lineWidth: 4)
                Circle()
                    .trim(from: 0, to: CGFloat(vm.countdown) / CGFloat(GameViewModel.roundDuration))
                    .stroke(TableTheme.gold, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.3), value: vm.countdown)
                VStack(spacing: 2) {
                    Text("\(vm.countdown)")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .accessibilityIdentifier("countdown")
                    Text("SEC")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(TableTheme.muted)
                }
            }
            .frame(width: 96, height: 96)

            HStack(spacing: 4) {
                ForEach(0..<GameViewModel.totalRounds, id: \.self) { index in
                    Capsule()
                        .fill(index < vm.round ? TableTheme.gold : .white.opacity(0.16))
                        .frame(height: 4)
                }
            }
            .accessibilityHidden(true)
        }
        .frame(width: 112)
    }
}

struct PlayerColumn: View {
    let name: String
    let score: Int
    let card: Card?
    let isFaceUp: Bool

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Text(name)
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Spacer(minLength: 4)
                Text("\(score)")
                    .font(.system(size: 27, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(TableTheme.gold)
                    .accessibilityIdentifier("score-\(name)")
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 10))

            CardView(card: card, isFaceUp: isFaceUp)
                .shadow(color: .black.opacity(0.35), radius: 9, x: 0, y: 5)
                .frame(maxWidth: 165, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(10)
        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(.white.opacity(0.1))
        }
    }
}
