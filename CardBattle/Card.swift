import SwiftUI

enum Suit: CaseIterable {
    case clubs, diamonds, hearts, spades

    var symbol: String {
        switch self {
        case .clubs: return "suit.club.fill"
        case .diamonds: return "suit.diamond.fill"
        case .hearts: return "suit.heart.fill"
        case .spades: return "suit.spade.fill"
        }
    }

    var color: Color {
        switch self {
        case .hearts, .diamonds: return .red
        case .clubs, .spades: return .black
        }
    }
}

struct Card: Equatable {
    /// 2...14 (11 = J, 12 = Q, 13 = K, 14 = A). This is the card's strength.
    let rank: Int
    let suit: Suit

    var strength: Int { rank }

    var rankText: String {
        switch rank {
        case 11: return "J"
        case 12: return "Q"
        case 13: return "K"
        case 14: return "A"
        default: return "\(rank)"
        }
    }

    static func random() -> Card {
        Card(rank: Int.random(in: 2...14), suit: Suit.allCases.randomElement()!)
    }
}

/// A card that can flip between its back and its face with a 3D animation.
struct CardView: View {
    let card: Card?
    let isFaceUp: Bool

    var body: some View {
        ZStack {
            CardBack()
                .opacity(isFaceUp ? 0 : 1)
            CardFront(card: card)
                .opacity(isFaceUp ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        // lower perspective keeps the card inside its frame while flipping
        .rotation3DEffect(.degrees(isFaceUp ? 180 : 0), axis: (x: 0, y: 1, z: 0), perspective: 0.25)
        .animation(.easeInOut(duration: 0.5), value: isFaceUp)
        .aspectRatio(0.72, contentMode: .fit)
    }
}

struct CardFront: View {
    let card: Card?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.4), lineWidth: 1)

                if let card {
                    VStack {
                        HStack {
                            VStack(spacing: 2) {
                                Text(card.rankText)
                                    .font(.system(size: geo.size.width * 0.2, weight: .bold))
                                Image(systemName: card.suit.symbol)
                                    .font(.system(size: geo.size.width * 0.12))
                            }
                            Spacer()
                        }
                        Spacer()
                        Image(systemName: card.suit.symbol)
                            .font(.system(size: geo.size.width * 0.45))
                        Spacer()
                        HStack {
                            Spacer()
                            VStack(spacing: 2) {
                                Text(card.rankText)
                                    .font(.system(size: geo.size.width * 0.2, weight: .bold))
                                Image(systemName: card.suit.symbol)
                                    .font(.system(size: geo.size.width * 0.12))
                            }
                            .rotationEffect(.degrees(180))
                        }
                    }
                    .padding(geo.size.width * 0.07)
                    .foregroundStyle(card.suit.color)
                }
            }
        }
    }
}

struct CardBack: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(red: 0.85, green: 0.12, blue: 0.0))
            .overlay(
                Stripes()
                    .stroke(Color.white.opacity(0.6), lineWidth: 6)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .padding(10)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white, lineWidth: 4)
                    .padding(4)
            )
    }
}

struct Stripes: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let spacing: CGFloat = 22
        var x = -rect.height
        while x < rect.width {
            path.move(to: CGPoint(x: x, y: rect.height))
            path.addLine(to: CGPoint(x: x + rect.height, y: 0))
            x += spacing
        }
        return path
    }
}
