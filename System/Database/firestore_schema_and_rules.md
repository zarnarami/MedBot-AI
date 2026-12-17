# Firebase Firestore Collections & Security Rules

## Collections
- `users`
- `health_profiles`
- `medical_conditions`
- `allergies`
- `medications`
- `symptom_reports`
- `ai_conversations`
- `ai_analysis`
- `home_remedies`
- `medical_suggestions`
- `doctors`
- `doctor_specializations`
- `appointments`
- `medical_records`
- `notifications`
- `user_preferences`

## Recommended Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isSignedIn() { return request.auth != null; }
    function isOwner(uid) { return isSignedIn() && request.auth.uid == uid; }
    function isAdmin() { return isSignedIn() && request.auth.token.role == 'admin'; }

    match /users/{uid} {
      allow read, write: if isOwner(uid) || isAdmin();

      match /fcm_tokens/{token} {
        allow read, write: if isOwner(uid) || isAdmin();
      }
    }
    match /health_profiles/{uid} {
      allow read, write: if isOwner(uid) || isAdmin();
    }
    match /user_preferences/{uid} {
      allow read, write: if isOwner(uid) || isAdmin();
    }
    match /symptoms/{docId} {
      allow create: if isSignedIn() && request.resource.data.userId == request.auth.uid;
      allow read, update, delete: if isSignedIn() && resource.data.userId == request.auth.uid || isAdmin();
    }
    match /consultations/{docId} {
      allow create: if isSignedIn() && request.resource.data.userId == request.auth.uid;
      allow read, update, delete: if isSignedIn() && resource.data.userId == request.auth.uid || isAdmin();
    }
    match /appointments/{docId} {
      allow create: if isSignedIn() && request.resource.data.userId == request.auth.uid;
      allow read, update, delete: if isSignedIn() && resource.data.userId == request.auth.uid || isAdmin();
    }
    match /doctors/{doctorId} {
      allow read: if isSignedIn() && resource.data.verified == true || isAdmin();
      allow write: if isAdmin();
    }
    match /{collection}/{docId} {
      allow read, write: if isAdmin();
    }
  }
}
```
