# Blind

A tournament management app for Round Robin (Americano) style competitions.

## Description

Blind is an iOS application for organizing and running tournaments with automatic player pairing. The app supports tournaments with different numbers of participants and automatically creates game schedules.

## Features

- 🎯 Support for tournaments with 4, 8 and 12 players
- 🔄 Automatic pairing using Round Robin system
- ✏️ Edit player lineups and team compositions
- 💾 Data persistence using SwiftData
- 🎨 Modern SwiftUI interface
- 🏆 Multiple courts management
- 📊 Tournament progress tracking

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 6.0+

## Installation

1. Clone the repository:
```bash
git clone https://github.com/alex-zeml/Blind.git
```

2. Open the project in Xcode:
```bash
cd Blind
open Blind.xcodeproj
```

3. Build and run on simulator or device

## Project Structure

```
Blind/
├── Models/          # Data models (SwiftData)
├── Views/           # SwiftUI views
├── ViewModels/      # Business logic
├── Coordinators/    # Navigation coordination
└── Tests/           # Test suite
    ├── Unit Tests   # Swift Testing framework
    └── UI Tests     # XCTest UI automation
```

## Testing

The project uses Swift Testing framework for unit tests and XCTest for UI tests.

Run tests:
```bash
# All tests
cmd + U in Xcode

# Or via command line
xcodebuild test -scheme Blind -destination 'platform=iOS Simulator,name=iPhone 15'
```

## Technologies

- **SwiftUI** - User interface framework
- **SwiftData** - Data persistence layer
- **Swift Concurrency** - Async/await for asynchronous operations
- **Swift Testing** - Modern unit testing framework
- **XCTest** - UI testing framework

## How It Works

1. **Create Tournament** - Select number of players (4, 8 or 12)
2. **Add Players** - Enter player names
3. **Generate Schedule** - Automatic Round Robin pairing
4. **Manage Games** - Edit teams, track progress across multiple courts
5. **Complete Tournament** - View final results

## Architecture

The app follows MVVM (Model-View-ViewModel) pattern with:
- **Coordinator pattern** for navigation
- **SwiftData** for persistence
- **Observable pattern** for reactive UI updates

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Author

[Alex](https://github.com/alex-zeml)

## Contributing

Pull requests are welcome! For major changes, please open an issue first to discuss what you would like to change.

Please make sure to update tests as appropriate.

## Acknowledgments

- Built with SwiftUI and SwiftData
- Uses modern Swift 6 concurrency features
- Implements Apple's latest testing frameworks
