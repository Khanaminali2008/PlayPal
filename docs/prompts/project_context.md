# PlayPal — Project Context

## Overview

PlayPal is a sports social platform built with Flutter and Supabase.
It enables players to discover venues, book time slots, find matches,
organize teams, and allows venue owners to manage their facilities.

## Target Platforms
- Android (primary)
- iOS (primary)
- Web (secondary / progressive)

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.x (Dart 3.x) |
| State Management | flutter_riverpod ^2.x |
| Routing | go_router ^14.x |
| Backend / DB | Supabase (PostgreSQL + Auth + Storage + Realtime) |
| Local Storage | flutter_secure_storage |
| Fonts | Google Fonts — Outfit (headings), Inter (body) |
| Icons | Material Symbols |
| HTTP | supabase_flutter (built-in) |
| Env Config | flutter_dotenv |
| Image Loading | cached_network_image |

## Feature Modules

| Module | Description |
|---|---|
| `auth` | Login, Signup, Session management |
| `profile` | User profile, sports preferences, ratings |
| `venues` | Venue discovery, search, filtering, details |
| `bookings` | Slot selection, booking flow, history |
| `matches` | Match lobby, matchmaking, skill-level pairing |
| `teams` | Team creation, management, invitations |
| `owner_dashboard` | Venue owner tools, schedule, revenue |

## Design Philosophy
- Material 3 with a custom dark-first color scheme
- Teal primary (#0D9488), Orange accent (#F97316)
- Outfit for display/headline text, Inter for body
- Responsive layout targeting mobile-first
- Smooth micro-animations and transitions
- No placeholder/lorem-ipsum text in shipped UI

## Environment
- Development: `.env` with local Supabase keys
- Production: Keys injected via CI/CD secrets
