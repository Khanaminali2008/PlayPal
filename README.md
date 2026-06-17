# PlayPal

PlayPal is a modern Flutter application designed for sports enthusiasts to discover venues, book slots, find matching players, organize matches, manage teams, and provide venue owners with a management dashboard.

## Tech Stack
- **Framework**: [Flutter](https://flutter.dev) (iOS / Android / Web)
- **State Management**: [Riverpod](https://riverpod.dev)
- **Routing**: [GoRouter](https://pub.dev/packages/go_router)
- **Backend**: [Supabase](https://supabase.com) (Database, Authentication, Policies, Storage)
- **Design System**: Harmonious HSL tailwind-inspired modern dark/light mode setup utilizing Material 3.

## Directory Structure

```
PlayPal/
│
├── .env                  # Environment configurations
├── .gitignore            # Git ignore list
├── README.md             # Readme documentation
├── pubspec.yaml          # Project metadata & dependencies
├── analysis_options.yaml # Linter configuration
│
├── assets/               # Resource files (animations, fonts, icons, images, logos)
├── docs/                 # Documentation files (architecture, database design, wireframes)
├── supabase/             # Supabase configurations (migrations, policies, seeds, edge functions)
├── test/                 # Test files (unit tests, widget tests, integration tests)
│
└── lib/                  # Dart application source files
    ├── main.dart         # App entrypoint
    ├── app/              # Global application setup (routing, theme, configuration)
    ├── core/             # Infrastructure and lower-level shared code (network, utils, services)
    ├── shared/           # Business domain shared code (models, providers, enums, UI components)
    └── features/         # Feature modules containing presentation, logic, and data layers
```

## Getting Started

### Prerequisites
- Flutter SDK (>= 3.2.0)
- Supabase account & project set up

### Local Setup
1. Clone the project or navigate to the project directory.
2. Copy the `.env` file and fill in your Supabase connection parameters:
   ```env
   SUPABASE_URL=https://your-project-id.supabase.co
   SUPABASE_ANON_KEY=your-anon-public-api-key
   ```
3. Get package dependencies:
   ```bash
   flutter pub get
   ```
4. Run the project in development mode:
   ```bash
   flutter run
   ```

## Design System & Theme
PlayPal uses a premium dark/light HSL color palette. The UI elements and animations are designed to match a sports/gaming-oriented social platform.

## Features Checklist
- [ ] Authentication (Email/Password, Google OAuth, Session persistence)
- [ ] User Profile (Interests, rating, stats, favorite sports)
- [ ] Venues (Search, filtering by distance/sport, ratings, photos)
- [ ] Bookings (Calendar interface, slot booking, payment simulation)
- [ ] Matches (Match lobby, matchmaking, skill-level matching)
- [ ] Teams (Team creation, invites, matches, local tournaments)
- [ ] Owner Dashboard (Real-time booking schedule, revenue stats, venue profile)
