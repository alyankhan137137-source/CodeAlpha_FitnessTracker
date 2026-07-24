# Fitness Tracker

A professional-grade Flutter application for tracking daily fitness activities, real-time steps, and calorie expenditure. Built with a focus on modern UI/UX, local data persistence, and hardware sensor integration.

## ✨ Key Features

- **🔐 Secure Authentication**: Polished Login and Sign-up flow with persistent session management.
- **🚶 Real-time Step Tracking**: Leverages device hardware sensors to monitor steps automatically with live status updates (Walking, Stationary).
- **📊 Interactive Dashboard**: Visualizes calorie expenditure trends over the last 7 days with interactive bar charts.
- **🏋️ Manual Activity Logging**: Easily log workouts, runs, and cycling sessions with estimated calorie burn.
- **📱 Modern UI/UX**: Follows Material 3 design principles with smooth animations, custom gradients, and a clean interface.
- **💾 Local Storage**: Securely persists all fitness data locally using SQLite for offline access and performance.
- **🗑️ Activity Management**: View a detailed log of your activities with the ability to delete entries via swipe-to-dismiss.

## 🚀 Technical Highlights

- **Auth Service**: Implemented a persistent authentication system using `shared_preferences` to maintain user sessions.
- **State Management**: Implemented using the **Provider** pattern for reactive UI updates and clean separation of concerns.
- **Database**: Integrated **sqflite** with a singleton helper class for robust data management.
- **Sensors**: Utilizes the **Pedometer** plugin for high-accuracy step counting and **Permission Handler** for seamless Android/iOS permission management.
- **Data Visualization**: Custom-styled bar charts built with the **fl_chart** library.

## 📁 Project Architecture

```text
lib/
├── models/          # Immutable data structures (Activity)
├── providers/       # Business logic & state management (FitnessProvider)
├── screens/         # High-level UI screens (Dashboard, Add Activity)
├── services/        # Infrastructure services (DatabaseHelper)
├── widgets/         # Reusable atomic UI components
└── main.dart        # Dependency injection & app entry point
```

## ⚙️ Getting Started

### Prerequisites

- Flutter SDK `^3.12.2`
- Android SDK / iOS Toolchain
- A physical device (required for hardware step sensor testing)

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/yourusername/fitness_tracker.git
   ```

2. **Fetch dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the app**:
   ```bash
   flutter run
   ```

## 📝 Usage

### Test Credentials
For quick testing, you can use the following credentials (pre-filled in the login screen):
- **Email**: `alyankhan@gmail.com`
- **Password**: `123456`

- **Real-time Tracking**: The app automatically starts tracking steps once permissions are granted. Look for the "Live Activity" section on the dashboard.
- **Logging Workouts**: Tap **"Log Activity"**, select your exercise type, and input duration/calories.
- **Viewing Trends**: Tap on any bar in the **"Weekly Progress"** chart to see the specific calorie count for that day.
- **Deleting Entries**: Swipe left on any item in the **"Activity Log"** to remove it.

---
*Built for the CodeAlpha Internship Task - Fitness Tracker App.*
