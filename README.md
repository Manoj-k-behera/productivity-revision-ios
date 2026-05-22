# 🚀 Productivity App

A state-of-the-art, offline-first iOS Productivity application powered by **SwiftUI**, **SwiftData**, and a mathematically sound **Spaced Repetition Engine**.

This app acts as your personal AI study advisor, telling you exactly *what* to study and *when* to study it, ensuring 100% long-term retention.

## ✨ Core Features

### 🧠 Spaced Repetition Engine
- Topics are dynamically scheduled for review using an intelligent algorithm.
- After studying a topic, rate it as **Hard**, **Medium**, or **Easy**. The app mathematically calculates the optimal date for your next review to maximize memory retention.
- "Actionable Insights" automatically flag "Critical Topics" that need immediate attention and "Neglected Topics" you've forgotten about.

### 📊 Advanced Analytics Dashboard
- **Goal Completion Donut Chart**: Visualizes your active vs. completed goals.
- **Subject Volume Chart**: Shows which subjects you spend the most time studying.
- **7-Day Consistency Tracker**: A beautiful line chart that plots your exact revision history over the last 7 days so you never break your streak.

### 📝 Answer Writing Practice
- Specialized feature for exam preparation (e.g., UPSC Mains).
- Schedule dedicated essay/answer writing sessions.
- Grade yourself with a 1-5 Star Rating and add reflection notes.

### 🔔 Smart Notifications & App Badging
- **"Un-clearable" Badges**: The exact number of "Pending Revisions" is dynamically synced to the red badge on the iOS App Icon. It stays there permanently until you finish your daily studies.
- **Daily Evening Digest**: A single, elegant push notification delivered at 8:00 PM reminding you to clear your pending queue.

### ☁️ Offline-First & Firebase Sync
- Built entirely on **SwiftData** for instant, offline-first performance.
- A 1-click **Cloud Sync** engine pushes your local database to Firebase Firestore as a secure backup.

---

## 🛠 Tech Stack
- **Platform**: iOS 17.0+
- **Framework**: SwiftUI
- **Local Database**: SwiftData
- **Cloud Database**: Firebase Firestore
- **Authentication**: Firebase Auth
- **Architecture**: MVVM
- **Tooling**: XcodeGen

---

## 🚀 Getting Started

### 1. Prerequisites
- Xcode 15+ (Requires iOS 17.0 SDK)
- `xcodegen` installed via Homebrew (`brew install xcodegen`)
- CocoaPods installed (`sudo gem install cocoapods`)

### 2. Installation
## 🚀 How to Run It

1. **Install XcodeGen**: `brew install xcodegen`
2. **Setup Firebase**:
   - Create a project at [Firebase Console](https://console.firebase.google.com/)
   - Add an iOS app with Bundle ID `com.manojbehera.ProductivityApp`
   - Download the `GoogleService-Info.plist` and place it in the root of this project (overwriting or deleting the `GoogleService-Info.template.plist` file).
   - *Note: The actual `GoogleService-Info.plist` is intentionally excluded from version control for security.*
3. **Generate Xcode Project**: Run `xcodegen generate` in your terminal.
4. **Open & Run**: Open the newly created `ProductivityApp.xcodeproj` in Xcode and hit **Cmd + R**.

### 3. Firebase Configuration
This app uses Firebase for Authentication and Cloud Syncing.
1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Email/Password Authentication** and **Firestore Database**.
3. Download the `GoogleService-Info.plist` file and drop it into the `App/` directory.

---

## 📖 How to Use the App

1. **Create a Goal**: Go to the Dashboard -> **Manage Goals**. Create a massive goal (e.g., "Learn Spanish").
2. **Add Subjects & Topics**: Inside that Goal, add a Subject (e.g., "Grammar"). Inside the Subject, add specific Topics to study.
3. **The Revision Planner**: Go to the Dashboard -> **Revision Planner**. This is your daily smart to-do list. Review the topics listed under "Due Today".
4. **Track Your Stats**: Open the **Analytics** tab to see your dynamic charts light up as you complete revisions!

---

*Designed and engineered with ❤️ using Agentic AI.*
