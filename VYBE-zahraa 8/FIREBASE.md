# Connecting role requests to Firebase

1. In the Firebase console, add an iOS app with bundle ID `com.vybe.zahraa.feature1`. Add `GoogleService-Info.plist` to the Xcode target.
2. In Xcode: File > Add Package Dependencies > `https://github.com/firebase/firebase-ios-sdk`. Add **FirebaseCore** and **FirebaseFirestore** (plus **FirebaseAuth** for step 4).
3. In `Feature1App.swift`, add `import FirebaseCore` and, inside the app struct, `init() { FirebaseApp.configure() }`. The app crashes without this once the package is added.
4. Add Firebase Auth for sign-up, sign-in and the admin, replacing the built-in admin password. The rules below need it: without sign-in they block every request.
5. Create a document `admins/<the admin's Auth UID>`, then publish these rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /roleRequests/{id} {
      function isAdmin() {
        return request.auth != null &&
          exists(/databases/$(database)/documents/admins/$(request.auth.uid));
      }
      function isMine(data) {
        return request.auth != null && data.email == request.auth.token.email;
      }
      allow get: if isAdmin() || (request.auth != null && (resource == null || isMine(resource.data)));
      allow list: if isAdmin();
      allow create: if isMine(request.resource.data) && request.resource.data.status == 'Pending';
      allow update: if isAdmin() || (isMine(resource.data) && isMine(request.resource.data)
        && request.resource.data.status == 'Pending');
      allow delete: if isAdmin() || isMine(resource.data);
    }
  }
}
```

Only role requests use Firestore. Profiles, preferences and notifications still save on the device.
