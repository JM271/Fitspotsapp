# Fitspots MVP Specification

## 1. MVP Scope (Ship Phase 1)

### Participant Features
- ✅ **Sign In**: Email only (Apple/Google Sign-in deferred to Phase 2)
- ✅ **Discover Sessions**: Map + List view
- ✅ **Session Filtering**: Distance (km), Time (hours from now), Training Type, Difficulty
- ✅ **Session Details**: Instructor name, type, time, location, capacity, price, enrolled count
- ✅ **Enroll/Cancel**: One-tap enrollment with capacity limit check
- ✅ **Enrollment Confirmation**: Simple confirmation screen
- ✅ **Basic Notifications**: 
  - Enrollment confirmation
  - Session canceled/time changed
  - (Push notifications deferred to Phase 2)
- ✅ **Calendar Sync**: Basic (deferred to Phase 2)

### Instructor Features
- ✅ **Sign In**: Email only
- ✅ **Create Session**: 
  - Title/Type (HIIT, Yoga, Bootcamp, Strength, Mobility, Pilates, CrossFit, etc.)
  - Time & Duration
  - Capacity (1-50 people)
  - Location: GPS pin + optional indoor venue name
- ✅ **Session Status**: 
  - Go Live / End Session
  - Visibility: "Starting now" or Scheduled
- ✅ **Manage Enrollments**: 
  - View list of enrolled users
  - Mark attendance (optional for MVP+)
  - Cancel session (auto-notifies enrolled users)
- ✅ **Session History**: View past sessions

### Excluded from MVP (Phase 2+)
- Payments/Payouts (in-app billing)
- Chat/Messaging
- Ratings & Reviews
- Subscriptions & Instructor Tiers
- Complex Moderation
- Multi-instructor Organization Accounts
- Push Notifications (Phase 2)
- Apple/Google Sign-in (Phase 2)
- Calendar Integration (Phase 2)
- Analytics Dashboard

---

## 2. User Flows

### Participant Flow
```
1. Sign In (Email/Password)
   ↓
2. Discover Screen (Map/List)
   ├─ View nearby sessions
   ├─ Filter by distance, time, type, difficulty
   ├─ Tap marker or list item → Session Detail
   │
3. Session Detail Screen
   ├─ View all session info (instructor, capacity, price, reviews tease)
   ├─ Tap "Enroll" button
   │
4. Enrollment Confirmation
   ├─ Show session summary + confirm action
   ├─ On confirm → Add to calendar (local), show "You're enrolled!"
   ├─ On cancel → Return to session detail
   │
5. My Sessions (Deferred to Phase 2)
   ├─ View enrolled sessions
   ├─ Cancel enrollment
   ├─ Get reminders 30min before session
```

### Instructor Flow
```
1. Sign In (Email/Password)
   ↓
2. Instructor Home (Create/Manage Sessions)
   ├─ View live sessions & schedule
   ├─ Tap "Create Session" button
   │
3. Create Session Form
   ├─ Enter: Title, Type, Time, Duration, Capacity
   ├─ Location: Tap map to pin GPS OR type venue name
   ├─ Visibility: Toggle "Starting Now" or "Schedule for later"
   ├─ Save & Publish
   │
4. Session Management Screen
   ├─ View enrolled users (count + list)
   ├─ Tap "Go Live" (updates participant map in real-time)
   ├─ Tap "End Session" (closes enrollments, marks as complete)
   ├─ Tap "Cancel" (notifies all enrolled, removes from map)
   ├─ (Optional MVP+: Mark attendance from list)
```

---

## 3. Data Model

### User Model
```dart
class User {
  String id;              // UUID
  String email;           // Unique, lowercased
  String password;        // Hashed (bcrypt)
  String fullName;
  String phoneNumber;     // Optional
  UserType type;          // 'participant' or 'instructor'
  double latitude;        // Current location
  double longitude;
  DateTime createdAt;
  DateTime updatedAt;
}

enum UserType { participant, instructor }
```

### Session Model
```dart
class Session {
  String id;              // UUID
  String instructorId;    // FK to User
  String title;           // e.g., "Morning HIIT Blast"
  String type;            // HIIT, Yoga, Bootcamp, Strength, Mobility, Pilates, CrossFit
  DateTime startTime;
  int durationMinutes;    // 30, 45, 60, 75, 90
  String location;        // Display name
  double latitude;
  double longitude;
  int capacity;           // Max participants
  int enrolled;           // Current enrolled count
  SessionStatus status;   // 'scheduled', 'live', 'ended', 'canceled'
  double price;           // 0 for free, else USD
  String difficulty;      // 'Beginner', 'Intermediate', 'Advanced'
  String? venueNameIndoor;// Optional venue for indoor sessions
  bool isStartingNow;     // True if "go live" immediately
  DateTime createdAt;
  DateTime updatedAt;
}

enum SessionStatus { scheduled, live, ended, canceled }
```

### Enrollment Model
```dart
class Enrollment {
  String id;              // UUID
  String sessionId;       // FK to Session
  String participantId;   // FK to User
  EnrollmentStatus status;// 'active', 'canceled', 'completed', 'no_show'
  bool markedAttendance;  // Instructor marks after session
  DateTime enrolledAt;
  DateTime updatedAt;
}

enum EnrollmentStatus { active, canceled, completed, no_show }
```

### Notification Model (Local, not pushed in MVP)
```dart
class Notification {
  String id;
  String userId;
  String type;            // 'enrollment_confirmation', 'session_canceled', 'time_changed'
  String title;
  String body;
  String? sessionId;
  bool read;
  DateTime createdAt;
}
```

---

## 4. Tech Stack

### Frontend
- **Framework**: Flutter (Dart)
- **UI Libraries**:
  - `google_maps_flutter` - Map display with markers
  - `intl` - Date/time formatting
  - `provider` or `riverpod` - State management (deferred, use setState for MVP)
  - `http` or `dio` - API client
- **Local Storage**:
  - `shared_preferences` - User session, theme
  - `sqflite` - Local enrollment cache (optional MVP+)
- **Notifications**:
  - `firebase_messaging` - Push notifications (Phase 2)

### Backend
- **Framework**: Firebase (Recommended for MVP)
  - Firestore (NoSQL database) - Sessions, Users, Enrollments, Notifications
  - Firebase Auth - Authentication
  - Firebase Cloud Functions - Real-time updates, notifications (Phase 2)
  - Firebase Storage - Instructor profile images (Phase 2)
- **Alternative**: Node.js/Express + PostgreSQL (if self-hosted preferred)
  - More control, but slower to MVP
  
**MVP Choice**: **Firebase** (faster to market, real-time Firestore sync)

### Deployment
- **Mobile**: Google Play Store (Android) + Apple App Store (iOS)
- **Backend**: Firebase (automatically scaled)
- **Hosting**: Firebase Hosting (optional for web version)

---

## 5. API Endpoints (If using Express/PostgreSQL)

### Auth
- `POST /auth/signup` - Create user account
- `POST /auth/login` - Email/password login
- `POST /auth/logout` - Logout

### Sessions (Participant)
- `GET /sessions?lat=X&lng=Y&distance=5&type=HIIT` - Discover nearby sessions
- `GET /sessions/:id` - Get session detail
- `POST /enrollments` - Enroll in session
- `DELETE /enrollments/:id` - Cancel enrollment

### Sessions (Instructor)
- `POST /sessions` - Create session
- `PUT /sessions/:id` - Update session
- `GET /sessions/:id/enrollments` - View enrolled users
- `PUT /sessions/:id/status` - Change status (live/ended/canceled)
- `POST /sessions/:id/mark-attendance` - Mark user attendance

### Notifications
- `GET /notifications` - Get user notifications
- `PUT /notifications/:id/read` - Mark as read

---

## 6. Database Schema (Firestore Collections)

```
/users/{userId}
  - email: string
  - fullName: string
  - type: 'participant' | 'instructor'
  - location: { latitude, longitude }
  - createdAt: timestamp
  
/sessions/{sessionId}
  - instructorId: string (FK)
  - title: string
  - type: string
  - startTime: timestamp
  - durationMinutes: number
  - location: string
  - coordinates: { latitude, longitude }
  - capacity: number
  - enrolled: number
  - status: 'scheduled' | 'live' | 'ended' | 'canceled'
  - price: number
  - difficulty: string
  - venueNameIndoor: string (optional)
  - createdAt: timestamp
  
/enrollments/{enrollmentId}
  - sessionId: string (FK)
  - participantId: string (FK)
  - status: 'active' | 'canceled' | 'completed' | 'no_show'
  - enrolledAt: timestamp
  
/notifications/{notificationId}
  - userId: string (FK)
  - type: string
  - title: string
  - body: string
  - sessionId: string (optional)
  - read: boolean
  - createdAt: timestamp
```

---

## 7. MVP Timeline Estimate

| Feature | Effort | Week |
|---------|--------|------|
| Auth (Email/Password) | Medium | 1 |
| Discover Screen (Map/List) | Medium | 1-2 |
| Session Detail Screen | Low | 2 |
| Enrollment Flow | Low | 2 |
| Instructor Create Session | Medium | 2-3 |
| Instructor Manage Enrollments | Low | 3 |
| Notifications (Local) | Low | 3 |
| Testing & Polish | Medium | 4 |
| **Total MVP** | **~4-5 weeks** (1 dev) |

---

## 8. Success Criteria (MVP Launch)

- ✅ Users can sign up, log in, discover sessions within 10km
- ✅ Instructors can create and publish live sessions
- ✅ Participants can enroll with instant confirmation
- ✅ Map updates in real-time when new sessions go live
- ✅ Enrollments respect capacity limits
- ✅ Instructors can view and manage enrollments
- ✅ Basic notifications for enrollment/cancellation

---

## Next Steps

1. **Lock Firebase project** (get credentials for Flutter)
2. **Build Auth screens** (Sign In / Sign Up)
3. **Implement Firestore sync** (real-time session updates)
4. **Build Discover screen** (Map + List with filters)
5. **Build Session Detail & Enrollment flow**
6. **Build Instructor screens** (Create + Manage Sessions)
7. **Test on Android device**
8. **Prepare for Play Store submission**

---

**Status**: MVP Locked ✅  
**Last Updated**: Feb 7, 2026  
**Owner**: Fitspots Team
