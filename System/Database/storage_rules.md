# Firebase Storage Security Rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/{folder}/{fileName} {
      allow read, write: if request.auth != null
                         && request.auth.uid == userId
                         && folder in ['profile', 'medical_reports', 'prescriptions']
                         && request.resource.size < 10 * 1024 * 1024;
    }
  }
}
```
