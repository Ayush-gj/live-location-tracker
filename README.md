# Live Location Transit Tracker

A cross-platform Flutter application designed to help users track public transport (Buses and Trains) in real-time. The app uses live device GPS and embedded interactive maps to locate nearby transit options, calculate distances, and explore routes.

## ✨ Key Features

*   **Live Radar (Scan My Area):** Utilizes device GPS to find buses and trains within a set radius using the Haversine distance formula.
*   **Interactive Embedded Maps:** Integrates `flutter_map` and OpenStreetMap to display custom-styled transit pins on a fluid, interactive map sheet—without requiring API keys.
*   **Dedicated Transit Networks:** Separated, modular screens for Bus and Train tracking to keep search logic and routing isolated and clean.
*   **Search & Route Planning:** Allows users to search for specific vehicle IDs or find available routes between departure and arrival locations.
*   **Dynamic Theming:** Built-in support for Light and Dark modes managed via a custom `ThemeProvider`.
*   **Local History Log:** Automatically tracks queried vehicle IDs for quick reference.

## 🛠️ Technologies & Packages Used

*   **Framework:** [Flutter](https://flutter.dev/) (Dart)
*   **Maps:** `flutter_map` (OpenStreetMap integration)
*   **Coordinates & Math:** `latlong2`
*   **Location Services:** `geolocator`
*   **State Management:** `InheritedNotifier` / `ChangeNotifier`
*   **UI/UX:** Material 3 Design, Glassmorphism elements, Custom Map Painters

## 📂 Project Structure

```text
lib/
├── main.dart                   # App entry point and Theme configuration
├── models/
│   └── transport_model.dart    # Data model for transit vehicles
├── providers/
│   └── theme_provider.dart     # State management for Dark/Light mode
├── screens/
│   ├── main_navigation.dart    # Bottom Nav Bar & App Drawer
│   ├── bus_screen.dart         # Bus radar, search, and map UI
│   ├── train_screen.dart       # Train radar, search, and map UI
│   ├── history_screen.dart     # Search logs
│   └── settings_screen.dart    # Preferences, emergency contacts, and passes
└── utils/
    └── mock_data.dart          # Local dataset for transit vehicles
