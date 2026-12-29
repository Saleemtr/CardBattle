import SwiftUI
import UIKit

struct MenuView: View {
    @EnvironmentObject var locationManager: LocationManager
    @Environment(\.openURL) private var openURL
    @AppStorage("playerName") private var playerName: String = ""

    @State private var showNameAlert = false
    @State private var nameInput = ""

    let onStart: () -> Void

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 12) {
                SideView(title: "West Side", isEast: false,
                         highlighted: locationManager.side == .west)
                    .frame(maxWidth: .infinity)

                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        Image(systemName: "suit.spade.fill")
                            .foregroundStyle(TableTheme.gold)
                        Text("CardBattle")
                            .font(.system(size: 36, weight: .heavy, design: .serif))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                    if playerName.isEmpty {
                        Button("Insert name") {
                            nameInput = ""
                            showNameAlert = true
                        }
                        .font(.headline)
                        .foregroundStyle(TableTheme.gold)
                        .padding(.vertical, 5)
                    } else {
                        Text("Hi \(playerName)")
                            .font(.title2.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }

                    locationStatus
                        .padding(.top, 8)

                    if locationManager.side != nil, !playerName.isEmpty {
                        Button(action: onStart) {
                            Label("START", systemImage: "play.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(TableButtonStyle())
                        .accessibilityLabel("START")
                    } else if locationManager.side != nil {
                        Text("Enter your name to start")
                            .font(.subheadline)
                            .foregroundStyle(TableTheme.muted)
                    }
                }
                .frame(width: min(geo.size.width * 0.44, 370))
                .padding(.vertical, 12)
                .frame(maxHeight: .infinity)

                SideView(title: "East Side", isEast: true,
                         highlighted: locationManager.side == .east)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .alert("Enter your name", isPresented: $showNameAlert) {
            TextField("Name", text: $nameInput)
            Button("Save") {
                let trimmed = nameInput.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { playerName = trimmed }
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    @ViewBuilder
    private var locationStatus: some View {
        if let side = locationManager.side {
            Label("You play on the \(side == .east ? "East" : "West") side",
                  systemImage: "location.fill")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(TableTheme.muted)
        } else if let error = locationManager.errorMessage {
            VStack(spacing: 8) {
                Label(error, systemImage: "location.slash")
                    .font(.subheadline)
                    .foregroundStyle(TableTheme.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 10) {
                    Button("Try again") { locationManager.requestLocation() }
                        .buttonStyle(TableButtonStyle(compact: true))
                    if locationManager.needsSettings {
                        Button("Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                openURL(url)
                            }
                        }
                        .buttonStyle(TableButtonStyle(compact: true, outlined: true))
                    }
                }
            }
        } else {
            HStack(spacing: 9) {
                ProgressView().tint(TableTheme.gold)
                Text("Getting your location...")
                    .font(.subheadline)
                    .foregroundStyle(TableTheme.muted)
            }
        }
    }
}

struct SideView: View {
    let title: String
    let isEast: Bool
    let highlighted: Bool

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(highlighted ? TableTheme.gold.opacity(0.12) : .white.opacity(0.04))
                Circle()
                    .strokeBorder(highlighted ? TableTheme.gold : .white.opacity(0.15),
                                  lineWidth: 1)
                Image(systemName: "location.fill")
                    .font(.system(size: 44, weight: .medium))
                    // location.fill points up-right (45°): rotate to point exactly east / west
                    .rotationEffect(.degrees(isEast ? 45 : -135))
                    .foregroundStyle(highlighted ? TableTheme.gold : TableTheme.muted.opacity(0.6))
            }
            .frame(width: 90, height: 90)
            Text(title)
                .font(.headline)
                .foregroundStyle(highlighted ? .white : TableTheme.muted)
            if highlighted {
                Label("Your side", systemImage: "checkmark.circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(TableTheme.gold)
            } else {
                Text("Your side")
                    .font(.caption)
                    .hidden()
                    .accessibilityHidden(true)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(highlighted ? .white.opacity(0.07) : .clear,
                    in: RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(highlighted ? TableTheme.gold.opacity(0.55) : .clear)
        }
        .animation(.easeInOut(duration: 0.25), value: highlighted)
    }
}
