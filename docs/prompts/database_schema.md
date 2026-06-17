# PlayPal — Database Schema

Backend: **Supabase (PostgreSQL)**
Auth: **Supabase Auth** (built-in `auth.users` table)

---

## Table: `profiles`
Extends `auth.users`. Created automatically on signup via trigger.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `uuid` | PK, FK → `auth.users.id` | Matches auth user ID |
| `display_name` | `text` | NOT NULL | Public display name |
| `avatar_url` | `text` | NULLABLE | Supabase Storage URL |
| `bio` | `text` | NULLABLE | Short user bio |
| `favorite_sports` | `text[]` | DEFAULT `'{}'` | Array of sport names |
| `skill_level` | `text` | DEFAULT `'beginner'` | beginner / intermediate / advanced |
| `is_venue_owner` | `boolean` | DEFAULT `false` | Grants owner dashboard access |
| `created_at` | `timestamptz` | DEFAULT `now()` | |
| `updated_at` | `timestamptz` | DEFAULT `now()` | Updated by trigger |

---

## Table: `venues`

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `uuid` | PK, DEFAULT `gen_random_uuid()` | |
| `owner_id` | `uuid` | FK → `profiles.id` | Venue owner |
| `name` | `text` | NOT NULL | |
| `description` | `text` | NULLABLE | |
| `address` | `text` | NOT NULL | |
| `city` | `text` | NOT NULL | |
| `latitude` | `float8` | NULLABLE | For map integration |
| `longitude` | `float8` | NULLABLE | For map integration |
| `sports` | `text[]` | DEFAULT `'{}'` | Supported sports |
| `amenities` | `text[]` | DEFAULT `'{}'` | e.g. parking, showers |
| `price_per_hour` | `numeric(10,2)` | NOT NULL | |
| `currency` | `text` | DEFAULT `'INR'` | |
| `cover_image_url` | `text` | NULLABLE | |
| `image_urls` | `text[]` | DEFAULT `'{}'` | Gallery images |
| `rating` | `float4` | DEFAULT `0` | Computed from reviews |
| `total_reviews` | `int4` | DEFAULT `0` | |
| `is_active` | `boolean` | DEFAULT `true` | |
| `created_at` | `timestamptz` | DEFAULT `now()` | |
| `updated_at` | `timestamptz` | DEFAULT `now()` | |

---

## Table: `venue_slots`
Represents bookable time slots for a venue.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `uuid` | PK, DEFAULT `gen_random_uuid()` | |
| `venue_id` | `uuid` | FK → `venues.id` | |
| `date` | `date` | NOT NULL | |
| `start_time` | `time` | NOT NULL | |
| `end_time` | `time` | NOT NULL | |
| `is_available` | `boolean` | DEFAULT `true` | False when booked |
| `created_at` | `timestamptz` | DEFAULT `now()` | |

---

## Table: `bookings`

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `uuid` | PK, DEFAULT `gen_random_uuid()` | |
| `user_id` | `uuid` | FK → `profiles.id` | |
| `venue_id` | `uuid` | FK → `venues.id` | |
| `slot_id` | `uuid` | FK → `venue_slots.id` | |
| `sport` | `text` | NOT NULL | Sport booked for |
| `status` | `text` | DEFAULT `'pending'` | pending / confirmed / cancelled / completed |
| `total_amount` | `numeric(10,2)` | NOT NULL | |
| `currency` | `text` | DEFAULT `'INR'` | |
| `notes` | `text` | NULLABLE | Player's notes |
| `created_at` | `timestamptz` | DEFAULT `now()` | |
| `updated_at` | `timestamptz` | DEFAULT `now()` | |

---

## Table: `matches`

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `uuid` | PK, DEFAULT `gen_random_uuid()` | |
| `created_by` | `uuid` | FK → `profiles.id` | Match organizer |
| `venue_id` | `uuid` | FK → `venues.id` NULLABLE | Optional venue |
| `booking_id` | `uuid` | FK → `bookings.id` NULLABLE | Linked booking |
| `sport` | `text` | NOT NULL | |
| `title` | `text` | NOT NULL | |
| `description` | `text` | NULLABLE | |
| `skill_level` | `text` | DEFAULT `'any'` | any / beginner / intermediate / advanced |
| `max_players` | `int4` | NOT NULL | |
| `current_players` | `int4` | DEFAULT `1` | |
| `scheduled_at` | `timestamptz` | NOT NULL | |
| `status` | `text` | DEFAULT `'open'` | open / full / in_progress / completed / cancelled |
| `is_public` | `boolean` | DEFAULT `true` | |
| `created_at` | `timestamptz` | DEFAULT `now()` | |
| `updated_at` | `timestamptz` | DEFAULT `now()` | |

---

## Table: `match_players`
Junction table for match participants.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `uuid` | PK, DEFAULT `gen_random_uuid()` | |
| `match_id` | `uuid` | FK → `matches.id` | |
| `player_id` | `uuid` | FK → `profiles.id` | |
| `status` | `text` | DEFAULT `'joined'` | joined / left / kicked |
| `joined_at` | `timestamptz` | DEFAULT `now()` | |

---

## Table: `teams`

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `uuid` | PK, DEFAULT `gen_random_uuid()` | |
| `created_by` | `uuid` | FK → `profiles.id` | Team captain |
| `name` | `text` | NOT NULL | |
| `description` | `text` | NULLABLE | |
| `sport` | `text` | NOT NULL | |
| `avatar_url` | `text` | NULLABLE | |
| `is_open` | `boolean` | DEFAULT `true` | Accepting new members |
| `max_members` | `int4` | DEFAULT `11` | |
| `created_at` | `timestamptz` | DEFAULT `now()` | |
| `updated_at` | `timestamptz` | DEFAULT `now()` | |

---

## Table: `team_members`
Junction table for team membership.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `uuid` | PK, DEFAULT `gen_random_uuid()` | |
| `team_id` | `uuid` | FK → `teams.id` | |
| `player_id` | `uuid` | FK → `profiles.id` | |
| `role` | `text` | DEFAULT `'member'` | captain / member |
| `status` | `text` | DEFAULT `'active'` | active / inactive / banned |
| `joined_at` | `timestamptz` | DEFAULT `now()` | |

---

## Row-Level Security (RLS) Summary

| Table | Rule |
|---|---|
| `profiles` | Users can read all profiles; only owner can update their own |
| `venues` | Anyone can read active venues; only owner can insert/update/delete |
| `venue_slots` | Anyone can read; only venue owner can manage slots |
| `bookings` | Users see only their own bookings; venue owner sees bookings for their venue |
| `matches` | Public matches are readable by all; private by invite only |
| `match_players` | Readable by match members; joinable by authenticated users |
| `teams` | Readable by all; manageable by captain only |
| `team_members` | Readable by team members; managed by captain |

---

## Enums (Dart-side)

```dart
// lib/shared/enums/booking_status.dart
enum BookingStatus { pending, confirmed, cancelled, completed }

// lib/shared/enums/match_status.dart
enum MatchStatus { open, full, inProgress, completed, cancelled }

// lib/shared/enums/skill_level.dart
enum SkillLevel { any, beginner, intermediate, advanced }

// lib/shared/enums/team_member_role.dart
enum TeamMemberRole { captain, member }
```
