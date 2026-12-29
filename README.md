# CardBattle

An iOS card battle game built with Swift and SwiftUI for the iOS development course.

The player competes against the computer in ten automatic rounds. The stronger card earns one point; equal cards award no points. The computer wins if the final score is tied.

## Features

- Persistent player name using AppStorage.
- Location-based East/West player placement using Core Location.
- Automatic card flips, countdown, and live scores.
- Location permission handling and retry support.
- Results screen and return to the main menu.

## Run the project

1. Open `CardBattle.xcodeproj` in Xcode.
2. Select an iOS simulator or compatible iPhone.
3. Run the CardBattle scheme.
4. Allow location access and enter your name. On the simulator, select a simulated location if necessary.
5. Tap START to play.

## Tests

Run the UI tests with Product > Test (Command-U). They verify the first-launch name entry, stored name, East/West placement, and full game flow using simulated locations.


## Gameplay demo

[Download the gameplay demonstration (CardBattle.mp4)](https://github.com/Saleemtr/CardBattle/releases/download/v1.0.0/CardBattle.mp4).
