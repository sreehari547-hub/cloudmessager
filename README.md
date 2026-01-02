# Cloud Messager

A Flutter app that receives push notifications using Firebase Cloud Messaging (FCM) and stores them in Cloud Firestore.

## Features

- ✅ Receive push notifications via Firebase Cloud Messaging
- ✅ Store all notifications in Cloud Firestore
- ✅ View all notifications in a dedicated screen
- ✅ Delete individual notifications
- ✅ Clear all notifications
- ✅ Handle notifications in foreground, background, and terminated states
- ✅ **Send test notifications directly from the app**
- ✅ Display and copy FCM token for testing

## Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Firebase Setup

#### Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select an existing one
3. Enable **Cloud Messaging** and **Cloud Firestore** in your Firebase project

#### Android Setup

1. In Firebase Console, go to Project Settings > Your apps
2. Add an Android app with package name: `com.example.cloudmessager` (or your actual package name)
3. Download `google-services.json`
4. Place it in `android/app/` directory
5. Update `android/build.gradle.kts` to include:
   ```kotlin
   dependencies {
       classpath("com.google.gms:google-services:4.4.0")
   }
   ```
6. Update `android/app/build.gradle.kts` to add at the bottom:
   ```kotlin
   apply plugin: 'com.google.gms.google-services'
   ```

#### iOS Setup

1. In Firebase Console, add an iOS app with your bundle ID
2. Download `GoogleService-Info.plist`
3. Place it in `ios/Runner/` directory
4. Open `ios/Runner.xcworkspace` in Xcode
5. Ensure the `GoogleService-Info.plist` is added to the Runner target

### 3. Firestore Database Setup

1. In Firebase Console, go to Firestore Database
2. Create a database in **test mode** (for development)
3. The app will automatically create the `notifications` collection

### 4. Run the App

```bash
flutter run
```

## App Flow

1. **App Opens** → FCM token is generated and logged
2. **Send Test Notification** → Use "Send Test Notification" button to create and send notifications
3. **Notification Arrives** → Automatically saved to Firestore
4. **User Opens Notifications Screen** → All notifications are displayed from Firestore

## Notification Handling

The app handles notifications in three scenarios:

- **Foreground (onMessage)**: When app is open, notification is received and saved
- **Background (onMessageOpenedApp)**: When user taps notification while app is in background
- **Terminated (getInitialMessage)**: When app is opened from a terminated state via notification

## Project Structure

```
lib/
├── main.dart                    # App entry point with Firebase initialization
├── services/
│   ├── notification_service.dart      # FCM handling and Firestore operations
│   └── notification_sender_service.dart # Service to send test notifications
└── screens/
    ├── home_screen.dart              # Home screen with navigation buttons
    ├── notifications_screen.dart     # Notifications list with delete/clear features
    └── test_notification_screen.dart # Screen to create and send test notifications
```

## Testing Notifications

### Method 1: Built-in Test Notification Feature (Recommended)

1. Open the app and tap **"Send Test Notification"** button on the home screen
2. You'll see your FCM token displayed (you can copy it)
3. Enter your FCM Server Key (get it from Firebase Console > Project Settings > Cloud Messaging)
4. Enter notification title and body
5. Tap **"Send Notification"**
6. The notification will be sent to your device and automatically saved to Firestore

**Alternative (No Server Key Required):**
- Toggle "Use Direct Firestore" option
- This saves the notification directly to Firestore without sending via FCM
- Useful for testing the UI without needing server credentials

### Method 2: Other Testing Methods

1. **Firebase Console**: Go to Cloud Messaging section > Send test message
2. **Postman/curl**: Send POST requests to FCM API
3. **Firebase Admin SDK**: Use server-side code to send notifications

### Getting FCM Server Key

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Go to **Project Settings** > **Cloud Messaging** tab
4. Under **Cloud Messaging API (Legacy)**, copy the **Server key**
5. Paste it in the Test Notification screen

## Notes

- Make sure you have proper Firebase configuration files (`google-services.json` for Android and `GoogleService-Info.plist` for iOS)
- The app requests notification permissions on first launch
- All notifications are stored with auto-generated document IDs in the `notifications` collection
- Timestamps are stored using Firestore server timestamps
