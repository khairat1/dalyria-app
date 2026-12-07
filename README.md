<div align="center">

# دليريا · Dalyria

**دليريا، دليلك في سوريا — Dalyria, your guide to Syria.**

A bilingual (Arabic RTL / English LTR) Android app for discovering food places in Damascus, with trustworthy, up-to-date information.

![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?logo=flutter&logoColor=white)
![Supabase](https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![Languages](https://img.shields.io/badge/Languages-Arabic%20%7C%20English-orange)
![Status](https://img.shields.io/badge/Status-Version%201%20(graduation%20submission)-blue)

</div>

> **Graduation project** — Software Engineering, Altınbaş University (2026–2027)
> **Author:** Khairat Joulak · **Student number:** 230513449
> **Submission:** 7 December 2026 (in person, with demo) · Final deadline 30 December 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Problem and Objectives](#2-problem-and-objectives)
3. [Features (Version 1)](#3-features-version-1)
4. [Technology Stack](#4-technology-stack)
5. [Architecture](#5-architecture)
6. [Repository Structure](#6-repository-structure)
7. [Getting Started (Reproducible Setup)](#7-getting-started-reproducible-setup)
8. [Configuration and Security](#8-configuration-and-security)
9. [Testing](#9-testing)
10. [Known Limitations](#10-known-limitations)
11. [Roadmap](#11-roadmap)
12. [Author](#12-author)
13. [References](#13-references)

---

## 1. Overview

Syria is reopening. Many Syrians are returning or visiting, and many locals stopped exploring their own cities during the war years. Finding a good place to eat is hard: information is scattered across friends and social media, and map apps are often outdated or missing basic details.

**Dalyria** (from *دليل*, "guide", + *Syria*) helps anyone in Damascus discover food places they do not know yet, with information they can trust: opening hours, ratings, an "open now" status, and a "last verified" date on every place.

## 2. Problem and Objectives

**Problems**

- **Discovery:** people cannot search for places they have never heard of.
- **Trust:** information is scattered, unstructured and often missing hours, photos, or whether a place still exists.
- **Change:** places open and close faster than existing information is updated.

**Objectives**

- Build a working Android app to discover, search and view food places in Damascus.
- Show verified information for every place, including a "last verified" date.
- Support Arabic (right-to-left) and English (left-to-right) with equal quality.
- Keep user data protected by design (database-level access rules, no secrets in the app).

## 3. Features (Version 1)

What is built and working in this repository:

| Area | Feature |
| --- | --- |
| **Home** | Featured ad banner, category icons, "Picked for you" place cards with pictures, open/closed status |
| **Discover** | Search with Arabic-aware text normalization (ignores diacritics and letter variants), category and area filters |
| **Place details** | Hero picture, rating, address, opening hours with live **Open now / Closed** status, open Google Maps, call, save |
| **Map** | Google Map of all places with markers and a place preview card |
| **Saved places** | Save / unsave from any place; dedicated Saved tab |
| **Ratings and reviews** | 1–5 stars and optional text review per user per place; average rating and count kept up to date by database triggers |
| **Account** | Google sign-in (Supabase Auth), profile display name, language switch (Arabic/English), notifications switch, default area |
| **Localization** | Full Arabic and English UI generated from `.arb` files, correct RTL layout |
| **Security** | Row Level Security (RLS) on every table, column-level grants, publishable key only in the app |

Opening hours are computed in Damascus time (UTC+3). The place catalog is loaded once and filtered on the phone, which keeps search instant.

## 4. Technology Stack

| Layer | Technology |
| --- | --- |
| Mobile app | Flutter (Dart), Android, Material UI |
| Navigation | `go_router` (tabbed shell with 5 tabs, place details above the shell) |
| State | Flutter `ValueNotifier` / `StatefulWidget` with `flutter_riverpod` available at the root |
| Backend | Supabase (PostgreSQL, Auth, Row Level Security), region Frankfurt (`eu-central-1`) |
| Authentication | Google sign-in (`google_sign_in`) through Supabase Auth |
| Maps | Google Maps SDK for Android (`google_maps_flutter`) |
| Settings | `shared_preferences` (language, notifications, default area) |
| Graphics | `flutter_svg` (category icons, brand marks), bundled place pictures |
| External links | `url_launcher` (Google Maps, phone) |
| Localization | Flutter `gen-l10n` with `app_ar.arb` and `app_en.arb` |
| Testing | `flutter_test`, `flutter analyze`, SQL verification scripts |
| Source control | Git and GitHub |

## 5. Architecture

```
┌──────────────────────────┐        HTTPS (publishable key)        ┌─────────────────────────────┐
│  Flutter app (Android)   │ ─────────────────────────────────────▶│  Supabase (Frankfurt)       │
│                          │                                       │                             │
│  go_router               │◀───────────────────────────────────── │  Auth  (Google provider)    │
│  features/ (UI + data)   │        JSON rows, filtered by RLS     │  PostgreSQL + RLS + triggers│
│  l10n (AR / EN)          │                                       │  View: areas_with_places    │
│  Google Maps SDK         │                                       └─────────────────────────────┘
└──────────────────────────┘
```

- **Feature-first structure.** Each feature (`home`, `places`, `map`, `saved`, `reviews`, `auth`) keeps its screens, widgets and `data/` repository together.
- **Repositories** are the only code that talks to Supabase; screens never write SQL.
- **Security is in the database.** Every table has RLS; users can only read public data, and write only their own saves, ratings and profile. Ratings allow updating only `stars` and `review_text`.
- **Derived data by triggers.** `avg_rating` and `ratings_count` on a place are recalculated by database triggers, so the app cannot fake them.

Main tables: `areas`, `places`, `opening_hours`, `saved_places`, `ratings`, `profiles`.

## 6. Repository Structure

```
dalyria/
├── README.md                   This file
├── .env.example                Template for local keys (copy to .env; never commit .env)
├── pubspec.yaml                Flutter dependencies and assets
├── l10n.yaml                   Localization generator settings
├── analysis_options.yaml       Lint rules
├── assets/
│   ├── branding/               Logo marks (SVG)
│   ├── fonts/                  Tajawal (Arabic-friendly font, OFL license)
│   ├── icons/categories/       Category icons (normal + selected)
│   └── images/                 Banners and place pictures
├── docs/
│   └── SETUP.md                Supabase + Google Cloud setup guide
├── lib/
│   ├── main.dart               App start, settings, locale
│   ├── app/                    Router, shell with bottom tabs, splash
│   ├── core/                   Config (env), search normalization, settings, theme, shared widgets
│   ├── features/
│   │   ├── auth/               Google sign-in state and Account screen
│   │   ├── home/               Home screen and ad banner
│   │   ├── map/                Map screen
│   │   ├── places/             Discover, place details, models, hours, repository
│   │   ├── reviews/            Ratings and reviews
│   │   ├── saved/              Saved places
│   │   └── setup_check/        Diagnostic screen for configuration
│   └── l10n/                   .arb translations (generated Dart is rebuilt automatically)
├── supabase/
│   ├── 001_core_tables.sql     Tables, RLS, grants, triggers
│   ├── 002_seed_areas.sql      Damascus areas
│   ├── 003_seed_places_batch1.sql   First real-data batch
│   ├── 004_seed_sample_places.sql   Sample places and opening hours (for demo)
│   └── data/                   CSV sources and template for adding places
├── test/                       Unit and widget tests
└── android/                    Android project (Maps key injected from .env at build time)
```

## 7. Getting Started (Reproducible Setup)

### 7.1 Prerequisites

| Tool | Notes |
| --- | --- |
| Flutter SDK (stable) | Includes Dart. Check with `flutter doctor` |
| Android Studio or Android SDK | For the emulator or a USB-connected Android phone |
| Git | To clone the repository |
| A Supabase account | Free plan is enough |
| A Google Cloud project | For the Maps SDK key and the Google sign-in client |

### 7.2 Clone and install

```bash
git clone https://github.com/khairat1/dalyria-app.git
cd dalyria-app
flutter pub get
```

`flutter pub get` also generates the localization Dart files from the `.arb` files.

### 7.3 Create the backend

1. Create a Supabase project (name `dalyria`, region **Central EU (Frankfurt)**). Follow **Part A** of [`docs/SETUP.md`](docs/SETUP.md).
2. Open the Supabase **SQL Editor**. Paste the **contents** of each file (not the file name), and run them **in this order**:
   1. `supabase/001_core_tables.sql`
   2. `supabase/002_seed_areas.sql`
   3. `supabase/003_seed_places_batch1.sql`
   4. `supabase/004_seed_sample_places.sql`
3. In Supabase, enable the **Google** provider (**Authentication, Providers**) using the Web client from Google Cloud (**Part B** of `docs/SETUP.md`).

### 7.4 Configure keys

```bash
cp .env.example .env        # Windows PowerShell:  Copy-Item .env.example .env
```

Fill in the four values (no quotes, no spaces around `=`):

| Variable | Source |
| --- | --- |
| `SUPABASE_URL` | Supabase: Project Settings, Data API |
| `SUPABASE_PUBLISHABLE_KEY` | Supabase: Project Settings, API Keys (`sb_publishable_...`) |
| `GOOGLE_MAPS_API_KEY` | Google Cloud: restricted Maps SDK for Android key |
| `GOOGLE_WEB_CLIENT_ID` | Google Cloud: OAuth client of type *Web application* |

### 7.5 Run

```bash
flutter run --dart-define-from-file=.env
```

If the app starts and shows the Home screen with places, the setup is correct. If something is missing, the app reports which `.env` value is empty.

### 7.6 Remove the sample data (before real launch)

Sample places are marked so they can be removed safely:

```sql
delete from public.places where google_maps_url = 'sample-data';
```

## 8. Configuration and Security

- `.env` is listed in `.gitignore`; only `.env.example` (no values) is committed.
- The app uses **only** the Supabase **publishable** key. Never put a `sb_secret_...` or `service_role` key in the app or repository.
- The Google Maps key must be **restricted** (Android app + Maps SDK only), because it is compiled into the app.
- The Google Web client **secret** is stored in the Supabase dashboard only.
- All data access is protected by RLS; users can modify only their own rows.
- Before giving a copy of the project on USB or by e-mail, **delete `.env`**.

## 9. Testing

```bash
flutter analyze        # static analysis: must report no issues
flutter test           # unit and widget tests
```

- `test/normalize_search_test.dart` checks Arabic search normalization (cases listed in `supabase/normalize_search_cases.txt`).
- `supabase/` verification queries check tables, RLS and triggers (51 checks recorded in the testing evidence).
- Manual device tests cover sign-in, language switch and RTL, save, rate and review, open-now status, map, and offline/error screens.

Full results are recorded in the project report (Testing Evidence).

## 10. Known Limitations

Honest list of what Version 1 does not do:

- **Android only.** No iOS build.
- **Sample content.** Place pictures, ads and some data are sample/AI-generated for demonstration; they are not final verified content.
- **Notifications** switch is stored in settings but no push notifications are sent yet.
- **Ads** are hard-coded sample banners (no `banners` table yet).
- **No admin screens, problem reports or sharing yet.** Places are managed through SQL/CSV for now.
- **No GPS-based "near you" or distance** (the user chooses a default area instead).
- Free Supabase plan: no backups, project pauses after 7 days of inactivity (open the dashboard before a demo).

## 11. Roadmap

**Version 1.1**

- Admin tools to add and verify places, moderate ratings
- `banners` table for managed ads
- Problem reports and share button
- Home quick filters and notification bell, Saved sorting
- Phone GPS and distance to place

**Version 2 (Semester 2)**

- Business owner accounts (claim and update a listing)
- iOS version
- More cities and categories (attractions, hotels, gyms)
- Scheduled re-checks to keep information fresh
- Recommendations based on user behavior

## 12. Author

**Khairat Joulak** — student number **230513449**
Software Engineering, Altınbaş University
Repository: <https://github.com/khairat1/dalyria-app>

AI assistance (Claude by Anthropic) was used for code generation, review and documentation; the author directed the design, made the decisions and tested the result. See the report for the full AI-use statement.

## 13. References

### Academic

[1] R. Y. Wang and D. M. Strong, "Beyond accuracy: What data quality means to data consumers," *Journal of Management Information Systems*, vol. 12, no. 4, pp. 5–33, 1996, doi: 10.1080/07421222.1996.11518099.

[2] R. Filieri, "What makes online reviews helpful? A diagnosticity-adoption framework to explain informational and normative influences in e-WOM," *Journal of Business Research*, vol. 68, no. 6, pp. 1261–1270, 2015, doi: 10.1016/j.jbusres.2014.11.006.

[3] J. Bao, Y. Zheng, D. Wilkie, and M. F. Mokbel, "Recommendations in location-based social networks: A survey," *GeoInformatica*, vol. 19, no. 3, pp. 525–565, 2015, doi: 10.1007/s10707-014-0220-8.

[4] A. Biørn-Hansen, T.-M. Grønli, and G. Ghinea, "A survey and taxonomy of core concepts and research challenges in cross-platform mobile development," *ACM Computing Surveys*, vol. 51, no. 5, art. 108, 2018, doi: 10.1145/3241739.

[5] A. Biørn-Hansen, C. Rieger, T.-M. Grønli, T. A. Majchrzak, and G. Ghinea, "An empirical investigation of performance overhead in cross-platform mobile development frameworks," *Empirical Software Engineering*, vol. 25, no. 4, pp. 2997–3040, 2020, doi: 10.1007/s10664-020-09827-6.

### Technical

[6] Google, "Flutter documentation." [Online]. Available: https://docs.flutter.dev

[7] Google, "Dart language documentation." [Online]. Available: https://dart.dev/guides

[8] Supabase, "Supabase documentation: Auth, Database, Row Level Security." [Online]. Available: https://supabase.com/docs

[9] PostgreSQL Global Development Group, "Row Security Policies," *PostgreSQL Documentation*. [Online]. Available: https://www.postgresql.org/docs/current/ddl-rowsecurity.html

[10] Google, "Maps SDK for Android." [Online]. Available: https://developers.google.com/maps/documentation/android-sdk

[11] Google, "Google Maps Platform pricing." [Online]. Available: https://developers.google.com/maps/billing-and-pricing/pricing

[12] "go_router," *pub.dev*. [Online]. Available: https://pub.dev/packages/go_router

[13] "google_sign_in," *pub.dev*. [Online]. Available: https://pub.dev/packages/google_sign_in

[14] Riverpod, "Riverpod documentation." [Online]. Available: https://riverpod.dev

[15] GitHub, "GitHub Docs." [Online]. Available: https://docs.github.com

---

<div align="center">

© 2026 Khairat Joulak · Graduation project, not a commercial release.

</div>
