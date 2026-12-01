
# 🌱💅 PlantPal

**Grow together, one leaf at a time.**

## Description

PlantPal is an application developed as part of a Computer Science Senior Project at New Mexico State University. The application is designed to help users identify, manage, and care for their plants through image analysis, artificial intelligence, and accessible plant care resources.

PlantPal allows users to identify plants through photographs, analyze potential health issues, access detailed plant information, manage personal plant collections, and receive watering and plant progress reminders.

The application also includes a Community feature that allows plant enthusiasts to connect with other users, share photographs, ask questions, and exchange plant care advice.

PlantPal brings plant care, personal organization, and community interaction together in a single application.

## Main Features

- AI-powered plant identification and health analysis.
- Plant search and detailed plant care information.
- Personalized plant collections.
- Customizable watering schedules and reminders.
- Plant health history and progress tracking.
- In-app camera and image gallery integration.
- Community posts, likes, comments, and replies.
- User profiles and following functionality.
- Saved Community posts.
- Plant care and Community notifications.
- Light Mode, Dark Mode, and Device Settings.
- User authentication and account management.

## Main Pages

### Dashboard

The Dashboard serves as the main page of PlantPal. It provides users with an overview of their plants, watering reminders, recent activities, and access to the application's primary features.

### My Plants

The My Plants page allows users to create and manage their personal plant collection. Users can view their saved plants, customize plant names, manage watering schedules, monitor watering status, and track plant progress.

Users can also access previous health analyses and photographs associated with their plants.

### Upload and Plant Analysis

The Upload page allows users to capture or select photographs of plants for identification and health analysis.

Users can submit multiple photographs, review plant identification results, view potential health concerns, and save analysis results to their personal plant collection.

The application also includes a custom camera interface that provides image-quality feedback to help users capture suitable photographs.

### Plant Search

The Plant Search page allows users to search for plants using common or scientific names.

Users can access detailed information about individual plants, including watering requirements, sunlight requirements, descriptions, and general care recommendations.

PlantPal uses Perenual, Wikipedia, and AI-assisted information processing to provide plant care resources.

### Plant Details

The Plant Details page displays information associated with an individual plant.

Users can view plant care information, manage watering schedules, access previous health analyses, view photographs, and monitor changes in their plants over time.

### Community

The Community page provides a space where plant enthusiasts can connect, share experiences, ask questions, and exchange plant care advice.

The Community includes two feeds:

- **Explore:** Allows users to discover posts from the PlantPal community.
- **Following:** Displays posts from users that the current user follows.

Community functionality includes:

- Creating posts with photographs and descriptions.
- Editing and deleting personal posts.
- Liking and unliking posts.
- Adding, editing, and deleting comments.
- Replying to comments.
- Saving and unsaving posts.
- Discovering other users.
- Following and unfollowing users.
- Accessing other users' profiles.

### Profile

The Profile page allows users to manage their personal information and Community activity.

Users can update their display name, username, biography, and profile picture. They can also access their personal posts, saved posts, followers, and following lists.

Users can view other profiles to discover their posts and connect with other plant enthusiasts.

### Notifications

The Notifications page displays plant care reminders and Community activity.

Notifications include:

- Watering reminders.
- Plant progress reminders.
- New followers.
- Post likes.
- Comments and replies.
- Plant analysis notifications.

Users can manage notifications and dismiss reminders.

### Settings

The Settings page allows users to customize their PlantPal experience.

Available settings include:

- Light Mode.
- Dark Mode.
- Device appearance settings.
- Community notification preferences.
- Watering reminder preferences.
- Plant progress reminder preferences.
- Plant progress reminder frequency.
- Resetting preferences to their default values.

### Login and Registration

The Login and Registration pages allow users to create accounts and access their personal PlantPal information.

Firebase Authentication is used to manage user authentication. The application also includes password recovery functionality for users who forget their passwords.

## Technologies Used

| Technology | Purpose |
|------------|---------|
| Flutter | Cross-platform application development |
| Dart | Primary application programming language |
| Firebase Authentication | User authentication and account management |
| Cloud Firestore | Application data storage and retrieval |
| Firebase Cloud Functions | Backend operations and Community notifications |
| Firebase App Check | Application and backend protection |
| Firebase AI Logic | Integration of AI-assisted functionality |
| Google Gemini | AI-assisted plant care information |
| Cloudinary | Image uploading and hosting |
| Cloudflare Workers | External API request handling |
| Kindwise API | Plant identification and health analysis |
| Perenual API | Plant information and care recommendations |
| Wikipedia API | Additional plant information and care resources |
| Shared Preferences | Local application preferences and cached data |
| Git and GitHub | Version control and team collaboration |

## Project Structure

PlantPal follows a modular project structure that separates application screens, data models, services, reusable widgets, and appearance management.

```text
PlantPal/
├── android/
├── ios/
├── linux/
├── macos/
├── web/
├── windows/
│
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   │
│   ├── models/
│   │   ├── app_notification.dart
│   │   ├── models.dart
│   │   ├── my_plant.dart
│   │   └── perenual_models.dart
│   │
│   ├── screens/
│   │   ├── add_post_screen.dart
│   │   ├── analysis_plant_details_screen.dart
│   │   ├── community_screen.dart
│   │   ├── find_users_screen.dart
│   │   ├── follow_list_screen.dart
│   │   ├── forgot_password_screen.dart
│   │   ├── home_screen.dart
│   │   ├── login_screen.dart
│   │   ├── my_plants_screen.dart
│   │   ├── notifications_screen.dart
│   │   ├── plant_analysis_screen.dart
│   │   ├── plant_camera_screen.dart
│   │   ├── plant_details_screen.dart
│   │   ├── plant_info_screen.dart
│   │   ├── plantpal_app_bar.dart
│   │   ├── profile_screen.dart
│   │   ├── register_screen.dart
│   │   ├── saved_posts_screen.dart
│   │   ├── settings_screen.dart
│   │   ├── user_posts_screen.dart
│   │   └── user_profile_screen.dart
│   │
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── care_ai_service.dart
│   │   ├── cloudinary_service.dart
│   │   ├── database_service.dart
│   │   ├── notification_service.dart
│   │   ├── perenual_service.dart
│   │   ├── plant_api_service.dart
│   │   ├── plant_reminder_service.dart
│   │   ├── reply_service.dart
│   │   └── wikipedia_service.dart
│   │
│   ├── theme/
│   │   └── plantpal_colors.dart
│   │
│   └── widgets/
│       ├── health_history.dart
│       ├── notification_bell.dart
│       ├── plant_care_guide.dart
│       ├── plant_photo_editor.dart
│       ├── post_photo_gallery.dart
│       ├── reusable_widgets.dart
│       └── watering.dart
│
├── functions/
│   ├── index.js
│   ├── package.json
│   └── package-lock.json
│
├── firebase.json
├── analysis_options.yaml
├── app.json
├── package.json
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## Project Organization

### Models

The `lib/models/` directory contains the data structures used throughout the application. These models represent plants, plant information, notifications, and other application data.

### Screens

The `lib/screens/` directory contains the application's user interface pages. Each screen is responsible for displaying information and handling user interactions related to a specific feature.

### Services

The `lib/services/` directory contains the application logic responsible for communicating with Firebase, external APIs, image hosting services, and other backend resources.

| Service | Responsibility |
|---------|----------------|
| `auth_service.dart` | User registration, login, authentication, and password recovery. |
| `care_ai_service.dart` | AI-assisted plant care information using Gemini. |
| `cloudinary_service.dart` | Image uploading and hosting. |
| `database_service.dart` | Firestore operations for users, plants, posts, and application data. |
| `notification_service.dart` | Managing and displaying user notifications. |
| `perenual_service.dart` | Retrieving plant information from the Perenual API. |
| `plant_api_service.dart` | Sending plant photographs for identification and health analysis. |
| `plant_reminder_service.dart` | Managing watering and plant progress reminders. |
| `reply_service.dart` | Creating, editing, deleting, and retrieving Community replies. |
| `wikipedia_service.dart` | Retrieving additional plant information from Wikipedia. |

### Theme

The `lib/theme/` directory contains the color definitions and appearance-related components used throughout PlantPal.

The application supports Light Mode, Dark Mode, and device-based appearance settings.

### Widgets

The `lib/widgets/` directory contains reusable interface components that are shared across multiple application screens.

These components include plant care guides, watering indicators, notification icons, image galleries, photograph editing tools, and health history displays.

### Firebase Cloud Functions

The `functions/` directory contains backend functionality implemented using Firebase Cloud Functions.

These functions support Community notifications and other backend operations.

### Platform Directories

The platform directories contain Flutter configuration and platform-specific implementation files.

| Directory | Platform |
|-----------|----------|
| `android/` | Android |
| `ios/` | iOS |
| `web/` | Web browsers |
| `macos/` | macOS |
| `windows/` | Windows |
| `linux/` | Linux |

### Configuration Files

| File | Description |
|------|-------------|
| `main.dart` | Application entry point, Firebase initialization, and theme management. |
| `firebase_options.dart` | Firebase platform configuration. |
| `firebase.json` | Firebase project and service configuration. |
| `pubspec.yaml` | Flutter project configuration and application dependencies. |
| `pubspec.lock` | Resolved dependency versions. |
| `analysis_options.yaml` | Dart code analysis and linting configuration. |

## Installation and Setup

### Prerequisites

- Flutter SDK
- Dart SDK (compatible with ^3.13.4)
- Git
- Android Studio or Xcode for mobile development
- Firebase project configuration
- Required external API configurations

### Getting Started

Clone the repository:

```bash
git clone https://github.com/lisator/PlantPal.git
```

Navigate to the project directory:

```bash
cd PlantPal
```

Install the application dependencies:

```bash
flutter pub get
```

Check the development environment:

```bash
flutter doctor
```

Configure Firebase and the required external services before running the application.

Run PlantPal:

```bash
flutter run
```

### Running on Web

```bash
flutter run -d chrome
```

### Running on a Mobile Device

Display available devices:

```bash
flutter devices
```

Run the application on a selected device:

```bash
flutter run -d <device-id>
```

## Development Team

PlantPal was developed collaboratively as a Computer Science Senior Project at New Mexico State University during the Fall 2026 semester.

---

**PlantPal — Grow together, one leaf at a time. 🌱💅**



