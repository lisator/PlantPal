# 🌱 PlantPal

**Helping your Plants Thrive.**

PlantPal helps plant owners identify plants, discover potential health issues, and build better plant care habits. Users can manage their personal plant collections, receive watering reminders, and connect with other plant enthusiasts in one application.

Developed as a Computer Science senior project at New Mexico State University, Fall 2026.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white) ![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white) ![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)

<!-- Once a hosted demo has been verified, insert the live demo link here. -->

## Key Features

- **Plant identification and health analysis:** Capture or upload photos to identify plants and discover possible health concerns.
- **Plant care information:** Search for plants and explore watering, sunlight, and care recommendations.
- **My Plants:** Organize a personal plant collection, track health history, and monitor progress.
- **Reminders:** Manage watering schedules and receive plant progress reminders.
- **Community:** Share photos and posts, like, comment, reply, follow users, and bookmark posts.
- **Personalization:** Manage profiles, notification preferences, and light, dark, or device-based appearance.

## Application Showcase

Explore PlantPal's interface without installing the application.



## Main Pages

| Page | Purpose |
|---|---|
| Dashboard | Overview of plants, reminders, and main features. |
| My Plants | Manage personal plants, watering schedules, and progress. |
| Plant Analysis | Identify plants and analyze potential health issues from photos. |
| Plant Search & Details | Explore plant information and care recommendations. |
| Community | Discover posts, share experiences, and connect with users. |
| Profile | Manage personal information, followers, posts, and bookmarks. |
| Notifications | View care reminders and community activity. |
| Settings | Customize appearance, notifications, and reminder preferences. |

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter & Dart | Application interface and cross-platform development |
| Firebase Authentication & Cloud Firestore | Accounts and application data |
| Firebase Cloud Functions & App Check | Backend operations and application protection |
| Kindwise | Plant identification and health analysis |
| Perenual, Wikipedia & Gemini | Plant information and AI-assisted care guidance |
| Cloudinary & Cloudflare Workers | Image hosting and API integration |

## Project Structure

```text
PlantPal/
├── lib/
│   ├── models/       # Data models
│   ├── screens/      # Application pages
│   ├── services/     # Firebase and API integration
│   ├── theme/        # Colors and appearance
│   ├── widgets/      # Reusable UI components
│   ├── firebase_options.dart
│   └── main.dart
├── functions/       # Firebase Cloud Functions
├── android/         # Android configuration
├── ios/             # iOS configuration
├── web/             # Web configuration
├── macos/           # macOS configuration
├── windows/         # Windows configuration
├── linux/           # Linux configuration
├── firebase.json
├── pubspec.yaml
└── README.md
```

## Development Timeline

PlantPal was developed by a small student team over four two-week sprints, following an initial research and planning phase.

<details>
<summary>View original project Gantt chart</summary>

<img width="815" height="835" alt="Screenshot 2026-12-08 at 2 19 42 PM" src="https://github.com/user-attachments/assets/07ee60b2-b666-47ce-9f05-80b597831037" />


</details>

The chart represents the original development plan; the final implementation uses Flutter and Dart.

## Development Team

| Team Member | Contributions |
|---|---|
| R-leen Barragan | Community, profiles, settings, authentication, and security |
| Brittany | UI/UX design, application navigation, plant search, plant care information, and watering indicators |
| Breeze | AI-powered plant identification, plant health analysis, external API integration, and health analysis history |
| Lisa | Firebase backend development, database management, data storage, and backend integration |

<!-- Confirm everyone's contributions before publishing. -->

## Getting Started

With Flutter installed, clone the repository and install its dependencies:

```bash
git clone https://github.com/lisator/PlantPal.git
cd PlantPal
flutter pub get
```

Configure Firebase and the required external services, then launch the application:

```bash
flutter run
```

For local web use:

```bash
flutter run -d chrome
```
## Broader Impact

PlantPal makes plant care more accessible by helping users identify plants, recognize potential health concerns, and develop better plant care habits. The application supports both beginners and experienced plant owners by providing accessible care information, personalized reminders, and plant management tools.

The Community feature encourages collaboration, knowledge sharing, and connections among plant enthusiasts. PlantPal also promotes environmental awareness, responsible plant ownership, and sustainable living.

## Future Work

Future development will focus on improving usability, security, reliability, and the accuracy of plant analysis.

### Community, Profile, and Security

- Provide clearer feedback when character limits are reached.
- Strengthen username and biography validation.
- Investigate and improve saved-post accessibility.
- Restrict unauthorized image access for private content.
- Expand automated Firebase security rule testing.

### Plant Identification and Health Analysis

- Provide more user-friendly and informative error messages.
- Validate uploaded images to ensure they contain plants.
- Display warnings when analysis results have low confidence.
- Filter unnecessary treatment recommendations to provide more relevant care guidance.

These improvements aim to provide a safer, more reliable, and user-friendly experience while increasing the usefulness of PlantPal for its community.

## Acknowledgments

Developed at New Mexico State University. PlantPal uses plant information and analysis services from Kindwise, Perenual, Wikipedia, and Google Gemini, with backend support from Firebase, Cloudinary, and Cloudflare.

## For more information on Plantpal, look at this link
[PlantPal Project Overview](html/index.html)
