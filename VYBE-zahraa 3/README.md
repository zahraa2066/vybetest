# VYBE Feature 1 — Zahraa Husain

Native iOS SwiftUI starter project for Account Access, Profile, Settings, and Notifications.

## Open on a Mac
1. Unzip this folder.
2. Open VYBEFeature1.xcodeproj in Xcode 27.2 (needs an Apple silicon Mac with macOS 26.6 or later).
3. Select an iPhone or iPad simulator and run the VYBEFeature1 scheme.
4. For a demo, create a Member account. Coach and Advisor roles show the required pending-approval state.

## Included demo flows
- Welcome, sign-up, sign-in form validation, and role-based pending screen.
- Profile edit fields, username validation, privacy selection, and fitness level.
- Notification settings, Today/Earlier grouping, unread state, detail view, and swipe-to-delete.
- Local profile/session/preferences/notification persistence using UserDefaults.

## Important limits
This is a runnable local demo, not a production authentication system. Firebase Authentication, Firestore, Firebase Storage, password reset, image upload, real role approval, and cross-device notifications are not configured. No real password is saved. Do not submit this as proof of backend integration; connect the team's Firebase project and verify each flow before assessment.

The project is set up for Xcode 27.2, Swift 6 language mode and an iOS 26.0 minimum deployment target, which meets the course brief (iOS 26 or later). Check the build and simulator run on the actual Mac before submission.
