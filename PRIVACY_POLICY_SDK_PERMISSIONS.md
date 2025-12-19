# Privacy Policy - SDKs and Permissions Reference

This document lists all third-party SDKs and permissions used in the Plant Care app for Privacy Policy purposes.

## Third-Party SDKs and Services

### 1. Firebase (Google)
**Services Used:**
- **Firebase Core** (`firebase_core: ^4.2.1`) - Core Firebase functionality
- **Firebase Authentication** (`firebase_auth: ^6.1.2`) - User authentication and account management
- **Cloud Firestore** (`cloud_firestore: ^6.1.0`) - Cloud database for storing user data
- **Firebase Storage** (`firebase_storage: ^13.0.4`) - Cloud storage for images and files

**Purpose:** User authentication, data storage, and cloud file storage
**Data Collected:** User account information, plant data, images
**Privacy Policy:** https://firebase.google.com/support/privacy

### 2. Google Play Services
**Purpose:** Required for Firebase services and Android system features
**Privacy Policy:** https://policies.google.com/privacy

### 3. Image Picker (`image_picker: ^1.2.0`)
**Purpose:** Allows users to select images from their device photo library
**Data Collected:** Images selected by the user (stored locally and optionally in Firebase Storage)
**Privacy Policy:** Part of Flutter plugins - https://pub.dev/packages/image_picker

### 4. Local Notifications (`flutter_local_notifications: ^17.2.0`)
**Purpose:** Sends local notifications for plant watering reminders
**Data Collected:** Notification preferences (stored locally)
**Privacy Policy:** https://pub.dev/packages/flutter_local_notifications

### 5. Local Storage Libraries
- **Hive** (`hive: ^2.2.3`, `hive_flutter: ^1.1.0`) - Local NoSQL database
- **SQFlite** (`sqflite: ^2.3.2`) - Local SQLite database
- **Path Provider** (`path_provider: ^2.1.5`) - Access to device file system directories

**Purpose:** Store app data locally on the device
**Data Collected:** Plant information, app preferences (stored locally only)

### 6. Utility Libraries
- **UUID** (`uuid: ^4.5.2`) - Generate unique identifiers
- **Timezone** (`timezone: ^0.9.2`) - Timezone handling for notifications
- **Path** (`path: ^1.9.1`) - Path manipulation utilities
- **Google Nav Bar** (`google_nav_bar: ^5.0.7`) - Navigation UI component
- **Flutter SVG** (`flutter_svg: ^2.2.2`) - SVG rendering

**Purpose:** App functionality and UI components
**Data Collected:** None (local processing only)

---

## Permissions Used

### Android Permissions

1. **INTERNET** (`android.permission.INTERNET`)
   - **Purpose:** Required for Firebase services and network connectivity
   - **Required:** Yes

2. **ACCESS_NETWORK_STATE** (`android.permission.ACCESS_NETWORK_STATE`)
   - **Purpose:** Check network connectivity status
   - **Required:** Yes

3. **POST_NOTIFICATIONS** (`android.permission.POST_NOTIFICATIONS`)
   - **Purpose:** Display local notifications for watering reminders
   - **Required:** Yes (Android 13+)
   - **User Control:** User can disable in device settings

4. **VIBRATE** (`android.permission.VIBRATE`)
   - **Purpose:** Vibrate device for notifications
   - **Required:** Yes

5. **READ_GSERVICES** (`com.google.android.providers.gsf.permission.READ_GSERVICES`)
   - **Purpose:** Required by Firebase/Google Play Services
   - **Required:** Yes

6. **Photo Library Access** (Handled by system photo picker)
   - **Purpose:** Allow users to select images from their photo library
   - **Required:** Yes (when user chooses to add/edit plant images)
   - **User Control:** User grants permission when selecting images

### iOS Permissions

1. **Photo Library Access** (`NSPhotoLibraryUsageDescription` / `NSPhotoLibraryAddUsageDescription`)
   - **Purpose:** Allow users to select images from their photo library
   - **Required:** Yes (when user chooses to add/edit plant images)
   - **User Control:** User grants permission when selecting images
   - **Note:** Permission is requested at runtime by the image_picker plugin

2. **Notifications** (Requested via `flutter_local_notifications`)
   - **Purpose:** Display local notifications for watering reminders
   - **Required:** Yes
   - **User Control:** User can disable in device settings
   - **Note:** Permission is requested at runtime by the notification service

---

## Data Collection Summary

### Data Stored Locally (On Device)
- Plant information (name, type, watering schedule)
- Plant images (stored in app documents directory)
- Notification preferences
- App settings

### Data Stored in Firebase (Cloud)
- User account information (email, authentication data)
- Plant data synchronized with user account (if user is logged in)
- Plant images uploaded to Firebase Storage (if user uploads images)

### Data NOT Collected
- Location data
- Device identifiers for advertising
- Third-party analytics or advertising IDs
- Contact information
- Camera access (only photo library access)

---

## Important Notes for Privacy Policy

1. **Firebase Services:** Your app uses Firebase for authentication and cloud storage. User data is stored according to Firebase's privacy policy and terms of service.

2. **Image Access:** The app only accesses photos that users explicitly select. It does not have access to the entire photo library without user permission.

3. **Notifications:** Users can disable notifications at any time through device settings or app settings.

4. **Local Storage:** Most app data is stored locally on the device. Cloud storage is only used when users are logged in and choose to sync data.

5. **No Advertising SDKs:** The app does not use AdMob, Facebook SDK, or any advertising networks.

6. **No Analytics SDKs:** The app does not use Google Analytics, Firebase Analytics, or other analytics services (beyond what Firebase Auth/Storage may collect for service operation).

---

## Recommended Privacy Policy Sections

Based on this analysis, your Privacy Policy should include:

1. **Information We Collect**
   - Account information (email)
   - Plant data (name, type, watering schedule)
   - Images (user-selected photos)
   - Device information (for Firebase authentication)

2. **How We Use Your Information**
   - To provide app functionality
   - To authenticate users
   - To store and sync data across devices
   - To send watering reminders

3. **Third-Party Services**
   - Firebase (Google) - authentication and cloud storage
   - Google Play Services - required for Firebase on Android

4. **Permissions**
   - Internet access (required for cloud services)
   - Photo library access (optional, for adding plant images)
   - Notifications (optional, for watering reminders)

5. **Data Storage**
   - Local storage (on device)
   - Cloud storage (Firebase, when user is logged in)

6. **User Rights**
   - Access to data
   - Deletion of data
   - Disable notifications
   - Logout/delete account

---

**Last Updated:** Based on codebase scan on [Current Date]
**App Version:** 1.0.0+1

