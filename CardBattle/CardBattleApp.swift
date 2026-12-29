import SwiftUI

@main
struct CardBattleApp: App {
    // Location is sampled once on every app launch
    @StateObject private var locationManager = LocationManager()

    init() {
        // Used only by UI tests to simulate a first launch
        if ProcessInfo.processInfo.arguments.contains("-uiTestResetName") {
            UserDefaults.standard.removeObject(forKey: "playerName")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(locationManager)
        }
    }
}

enum Screen {
    case menu
    case game
    case result(winner: String, score: Int)
}

struct RootView: View {
    @State private var screen: Screen = .menu

    var body: some View {
        ZStack {
            TableBackground()
            Group {
                switch screen {
                case .menu:
                    MenuView(onStart: { screen = .game })
                case .game:
                    GameView(onFinish: { winner, score in
                        screen = .result(winner: winner, score: score)
                    })
                case .result(let winner, let score):
                    ResultView(winner: winner, score: score, onBack: { screen = .menu })
                }
            }
        }
        .foregroundStyle(.white)
        .preferredColorScheme(.dark)
        .animation(.easeInOut, value: screenID)
    }

    private var screenID: Int {
        switch screen {
        case .menu: return 0
        case .game: return 1
        case .result: return 2
        }
    }
}

enum TableTheme {
    static let gold = Color(red: 0.91, green: 0.75, blue: 0.43)
    static let muted = Color(red: 0.75, green: 0.84, blue: 0.79)
    static let dark = Color(red: 0.035, green: 0.15, blue: 0.11)
}

struct TableBackground: View {
    var body: some View {
        ZStack {
            RadialGradient(colors: [Color(red: 0.10, green: 0.34, blue: 0.24),
                                    TableTheme.dark],
                           center: .center, startRadius: 10, endRadius: 550)
            RoundedRectangle(cornerRadius: 32)
                .strokeBorder(TableTheme.gold.opacity(0.22), lineWidth: 1)
                .padding(12)
            RoundedRectangle(cornerRadius: 38)
                .strokeBorder(TableTheme.gold.opacity(0.09), lineWidth: 7)
                .padding(5)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

struct TableButtonStyle: ButtonStyle {
    var compact = false
    var outlined = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: compact ? 15 : 18, weight: .bold))
            .foregroundStyle(outlined ? TableTheme.gold : TableTheme.dark)
            .padding(.horizontal, compact ? 12 : 24)
            .frame(minHeight: compact ? 44 : 52)
            .background(outlined ? Color.clear : TableTheme.gold,
                        in: RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(TableTheme.gold, lineWidth: outlined ? 1 : 0)
            }
            .opacity(configuration.isPressed ? 0.75 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}
