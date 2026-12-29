# Socio

**Socio** is a social interaction and live entertainment app built around
real-time conversations. It brings private video calls, public live rooms and
host-led interactive shows into one welcoming place.

The goal is to move beyond passive scrolling: join a conversation, take part in
a group activity, answer a question, vote in a poll, or host a show with friends
and community members.

> **Project status:** early-stage Flutter prototype. The full interface is
> implemented against an in-memory data layer, so it runs without a backend.
> Production networking, accounts, live media, moderation services and backend
> infrastructure still need to be implemented. See
> [Current limitations](#current-limitations).

---

## Contents

- [What works today](#what-works-today)
- [Vision](#vision)
- [Product principles](#product-principles)
- [Core experiences](#core-experiences)
- [Planned features](#planned-features)
- [Safety, privacy, and trust](#safety-privacy-and-trust)
- [User roles](#user-roles)
- [Navigation and information architecture](#navigation-and-information-architecture)
- [Technical direction](#technical-direction)
- [Project structure](#project-structure)
- [Development roadmap](#development-roadmap)
- [Getting started](#getting-started)
- [Configuration and integrations](#configuration-and-integrations)
- [Quality and testing](#quality-and-testing)
- [Contribution guidelines](#contribution-guidelines)
- [Current limitations](#current-limitations)
- [License](#license)

## What works today

The prototype is a complete, navigable product shell:

| Screen | What you can do |
|---|---|
| **Discover** | Search and filter public rooms and shows, browse a live rail and an upcoming list, open a room's details |
| **Room detail** | Read the topic, host, visibility label, participation rules and show format before joining; copy an invite link; report or block the host |
| **Live room** | See the stage and audience, ask to speak (with an optional note), mute/unmute, step down, react, open room chat, leave |
| **Host tools** | Review the speaking queue (approve/decline), mute or remove speakers, end the session for everyone |
| **Interactive show** | Vote in polls, answer quiz and rapid-fire rounds, submit responses to discussion prompts, watch results reveal, follow round progress and timers |
| **Calls** | Start a private call with one or more contacts, see favourites and recent people, join with camera on or off |
| **Call screen** | Call timer, connection state, mic/camera toggles, in-call chat, invite link, report/block, end call |
| **Create** | Start a private call, a live room or one of six interactive show formats, with visibility and audio-only options |
| **Inbox** | Invitations (accept/decline), speaking approvals, reminders, host updates and safety notices, with unread counts and a nav badge |
| **Profile** | Identity, hosted sessions, safety shortcuts, account and privacy entry points |
| **Settings** | Theme, privacy, notifications, accessibility (captions, reduced motion, larger text, contrast), blocked accounts, report history, community standards |

The prototype uses an in-memory repository for sessions, rooms, inbox items,
contacts and safety records. App settings are now persisted locally between
launches using `shared_preferences`; the rest of the data is still in-memory
until the account-backed database layer is introduced.

## Vision

Socio aims to be a place where people can connect through shared activities and
structured conversations. A user should be able to:

1. Discover a live room or scheduled community activity.
2. Understand its topic, host, audience, and participation rules before joining.
3. Watch or listen, request a turn to speak, or participate through low-pressure
   interactions such as polls and questions.
4. Start a private call with people they know.
5. Create a live session or interactive show with clear host controls.
6. Report problems and manage their privacy without leaving the experience.

Socio is intended to support positive, age-appropriate community interaction. It
is not designed around anonymous, unmoderated access to strangers.

## Product principles

- **Participation over passive scrolling:** give people meaningful ways to join in.
- **Clear control:** hosts and moderators need understandable tools to manage a session.
- **Safety by design:** moderation, reporting, blocking and privacy are foundational.
- **Respectful communities:** make room for different interests, communication
  styles and confidence levels.
- **Accessible interaction:** support captions, readable layouts, clear feedback
  and alternatives to speaking on camera.
- **Privacy-conscious defaults:** collect only what is needed and make audience
  visibility clear.
- **Reliable experiences:** communicate connection state and recover gracefully
  from interruptions.

## Core experiences

### 1. Discover

A discovery area for live rooms, interactive shows and community events, with
topic browsing, room descriptions, host information, participation expectations,
audience size, session status, search and clear public / invite-only labels.
Private calls never appear here.

### 2. Private video calls

Private conversations with approved contacts or invited participants:
one-to-one and small-group calls, invite links, camera and microphone controls,
a participant list with connection indicators, in-call text chat, leave-call and
end-call actions, and block/report options. Private calls must not be
discoverable as public rooms, and access rules should be enforced by the backend.

### 3. Public live rooms

Host-led conversations with a stage and an audience: host and co-host roles, an
audience view with an optional speaking queue, hand-raise and request-to-speak
flow, host approval before an audience member joins the stage, mute, remove and
report controls, room rules and topic description, and session close controls.

### 4. Interactive shows

Host-led formats with structured participation:

- **The Big Question:** a discussion prompt with audience responses.
- **Quickfire Quiz:** short rounds of knowledge questions.
- **Open Mic Lounge:** a moderated speaking queue for sharing ideas or performances.
- **Community Polls:** audience voting followed by a results reveal.
- **Rapid-Fire Rounds:** timed prompts with clear turn-taking.
- **Team Mode:** participants join teams and collaborate on a challenge.

Each format ships with a round sequence, a short explanation of the rules, and
(for timed rounds) a visible countdown.

## Planned features

| Area | Capability | Status in this repo |
|---|---|---|
| Accounts | Sign-up, sign-in, profile, account recovery | Planned — settings and profile screens exist, no identity provider |
| Discovery | Live feed, categories, search, room details | Prototype implemented |
| Calls | Private one-to-one and small-group calls | Prototype implemented (no media transport) |
| Live rooms | Host, co-host, audience, speaking queue | Prototype implemented |
| Interactions | Polls, questions, reactions, quiz rounds | Prototype implemented; reactions are local only |
| Moderation | Report, block, mute, remove, end session | Client-side rules implemented; no review pipeline |
| Notifications | Invites, reminders, approved speaking requests | In-app inbox only |
| Accessibility | Captions, text alternatives, readable controls | Settings, semantics and reduced motion implemented; captions service planned |
| Scheduling | Create and share upcoming sessions | Upcoming sessions exist in seed data; creation is live-only |
| Community | Follow topics and trusted hosts | Read-only topics on profiles |

## Safety, privacy, and trust

### Participation and access

- Age-aware onboarding and product rules are a requirement for release; the
  prototype copies state the 18+ intent.
- Clear room visibility labels and access requirements.
- Private calls and personal contact details are never exposed in discovery.
- Host approval is required before a listener can speak on stage.
- Leaving any room or call is always one tap away.
- Users are not prompted to share sensitive personal information.

### Moderation

- Report and block controls are reachable from every room, call and profile.
- Hosts and moderators can mute, remove and end sessions.
- Community standards are written in plain language and linked from Discover,
  Profile and Settings.
- Reports produce a reference number and appear in the user's safety history.
- Escalation guidance for immediate risk appears inside the report flow.

### Privacy and security

- Secure transport, token protection and least-privilege backend access are
  requirements for the production build; the prototype has no network at all.
- Recording is never enabled silently; the call screen states that nothing is
  recorded.
- Retention, deletion and visibility rules must be defined before
  user-generated content is stored. The prototype currently stores app settings on-device; session, room, inbox,
contact, block and report data remain in-memory. Production user content must
move to an authenticated backend with documented retention and deletion rules.
- Client-side checks are conveniences only. `SocioRepository` is the single
  authority boundary and is shaped so a server can enforce the same rules.

## User roles

| Role | Typical permissions | Where it lives |
|---|---|---|
| Listener | View a room, use audience interactions, request a speaking turn | `ParticipantRole.listener` |
| Speaker | Participate on stage while allowed by the host | `ParticipantRole.speaker` |
| Host | Create and manage a session, approve speakers, end the session | `ParticipantRole.host` |
| Co-host | Help run the session with host-granted permissions | `ParticipantRole.coHost` |
| Moderator | Apply moderation actions within an assigned scope | `ParticipantRole.moderator` |
| Member | Manage profile, privacy, follows, blocks and reports | Profile and Settings |

Role checks live in `SessionRoomState` (`canModerate`, `canRequestToSpeak`,
`leaveStage`, `reviewRequest`) and are mirrored by the repository, which is the
seam where a server takes over.

## Navigation and information architecture

The app shell has four primary destinations:

- **Discover:** browse rooms, shows, and activities.
- **Calls:** access private calls and invitations.
- **Create:** start a call, live room, or interactive show.
- **Inbox:** view invitations and relevant activity.

The avatar in each page header opens **Profile**, which links to **Settings**
(account, privacy, notifications, accessibility, blocked accounts, safety).

## Technical direction

### Client

- **Framework:** Flutter
- **Language:** Dart
- **UI:** Material 3 with Material 3 Expressive components, expressive shape
  and motion tokens, and motion that respects platform accessibility settings
- **UI dependency:** [`material_3_expressive: ^1.2.5`](https://pub.dev/packages/material_3_expressive)

The app builds against `material_ui`, the standalone Material library that
`material_3_expressive` targets (Flutter 3.47+). `package:flutter/material.dart`
is a separate, deprecated copy of the same widgets in that SDK generation, and
mixing the two would mix two different `ThemeData` types — so every Material
import in this repo is `package:material_ui/material_ui.dart`.

Expressive usage is intentionally contained:

- `M3ENavigationBar` provides the four-destination navigation bar in
  `lib/app/shell/socio_shell.dart`.
- `SocioButton` (`lib/core/widgets/socio_button.dart`) wraps `M3EButton` so no
  feature code depends on the package directly.
- `ExpressiveScope` (`lib/app/theme/expressive_scope.dart`) derives the
  package's tokens from the app's `ThemeData`, keeping one source of truth.

### Architecture

- Presentation, application logic, domain models and data access are separated.
- Asynchronous states are explicit: `AsyncValue` plus shared loading, empty and
  error widgets, with retry affordances.
- Domain rules are pure Dart and unit-tested; `SessionRoomState` is immutable and
  every transition returns a new state.
- `SocioRepository` defines the data boundary. `InMemorySocioRepository`
  implements it with seeded, synthetic content and simulated latency, and is the
  only file to replace when a real backend exists.
- Secrets stay out of source control and out of the app bundle.

### Backend capabilities still to evaluate

Authentication and account management · profiles, contacts and privacy
preferences · room creation, discovery and session state · real-time events
(speaking requests, polls, votes) · WebRTC-based media transport ·
notifications and invitations · reporting, moderation and audit records · secure
storage and data lifecycle management.

## Project structure

```text
socio/
├── lib/
│   ├── main.dart                     # entry point; wires the repository
│   ├── app/
│   │   ├── app_controller.dart       # app-wide state and actions
│   │   ├── socio_app.dart            # MaterialApp, themes, accessibility frame
│   │   ├── socio_scope.dart          # InheritedNotifier for the controller
│   │   ├── session_controller.dart   # loads one room and runs its actions
│   │   ├── accessibility_frame.dart  # text scaling, reduced motion, contrast
│   │   ├── routing/socio_routes.dart # typed navigation helpers
│   │   ├── shell/socio_shell.dart    # four destinations + M3E navigation bar
│   │   └── theme/                    # colour scheme, tokens, motion, M3E bridge
│   ├── core/
│   │   ├── errors/app_failure.dart
│   │   ├── format/socio_format.dart
│   │   └── widgets/                  # buttons, cards, avatars, async states…
│   ├── data/
│   │   ├── socio_repository.dart     # the data boundary
│   │   ├── in_memory_socio_repository.dart
│   │   └── seed/socio_seed.dart      # synthetic people, rooms, shows, inbox
│   ├── domain/
│   │   ├── domain.dart
│   │   └── models/                   # sessions, rooms, rounds, safety, settings
│   └── features/
│       ├── calls/presentation/
│       ├── create/presentation/
│       ├── discover/presentation/
│       ├── inbox/presentation/
│       ├── interactive_shows/presentation/
│       ├── live_rooms/presentation/
│       ├── profile/presentation/
│       └── safety/presentation/
├── test/
│   ├── app/                          # controller behaviour
│   ├── data/                         # repository rules
│   ├── domain/                       # room, speaking and round rules
│   ├── support/fixtures.dart         # synthetic fixtures
│   └── widget/                       # shared async states
├── integration_test/app_flow_test.dart
├── analysis_options.yaml
├── memory.dm                         # decision log
├── pubspec.yaml
└── README.md
```

This is the implemented structure; `assets/` and platform folders are created by
`flutter create .` when the Android and iOS shells are added.

## Development roadmap

### Phase 1 — Product foundation

- [x] Confirm product scope and supported platforms.
- [x] Establish design tokens, typography, colour, spacing and component conventions.
- [x] Build the app shell and primary navigation.
- [x] Add reusable loading, empty and error states.
- [x] Document accessibility and safety requirements (README, `memory.dm`, Settings).

### Phase 2 — Identity and discovery

- [ ] Implement authentication and profile basics.
- [x] Define privacy and visibility settings.
- [x] Build room and event data models.
- [x] Implement discovery feed, search and room details.
- [x] Add invitation and access checks (repository-enforced in the prototype).

### Phase 3 — Calls and live rooms

- [ ] Select and integrate a real-time audio/video solution.
- [x] Implement private call lifecycle and participant controls (UI + rules).
- [x] Implement live room lifecycle and host controls (UI + rules).
- [x] Add speaking requests and approval queue.
- [ ] Add reconnect and network quality handling (states are represented, not driven by real transports).

### Phase 4 — Interactive formats

- [x] Build reusable show session and round models.
- [x] Implement polls, questions, quiz rounds and results.
- [ ] Add team and rapid-fire modes (formats and rounds exist; team scoring is not implemented).
- [x] Add host configuration and audience instructions.
- [ ] Test synchronisation under realistic network conditions.

### Phase 5 — Trust, safety, and release readiness

- [x] Implement reporting and blocking (client-side).
- [ ] Implement moderation tools and audit trails.
- [ ] Review data retention, privacy and consent flows.
- [ ] Add accessibility testing and device coverage.
- [ ] Conduct security review and closed beta testing.
- [ ] Prepare store assets, support processes and release documentation.

## Getting started

### Requirements

- Flutter 3.47 or newer (Dart 3.13+). The expressive UI dependency requires that
  SDK generation because Material widgets live in the `material_ui` package.
- Android and/or iOS toolchain configured for device builds.

Confirm the setup with:

```bash
flutter doctor
```

### Run the app

```bash
git clone https://github.com/adeyemidaniel3366-crypto/Socio.git
cd Socio
flutter pub get
flutter run
```

The repository ships `lib/`, `test/` and `integration_test/`, but no platform
folders yet. To generate them for your machine:

```bash
flutter create .
flutter pub get
flutter run
```

### Static analysis and tests

```bash
dart format .
flutter analyze
flutter test
```

Integration tests need a connected device or emulator:

```bash
flutter test integration_test
```

## Configuration and integrations

No secrets are required today: the prototype runs entirely on
`InMemorySocioRepository`.

When backend and media services are selected:

1. Document required environment values in a safe example file such as
   `.env.example` (listed in `.gitignore` as an allowed exception).
2. Store actual secrets in an approved secret manager or secure CI configuration.
3. Separate development, test and production environments.
4. Document setup and rotation procedures.
5. Ensure builds fail safely when required configuration is missing.
6. Never place service keys in the mobile bundle — proxy privileged calls through
   your own backend.

No production backend, authentication provider, database or video provider is
implied by this README.

## Quality and testing

GitHub Actions runs the Flutter quality pipeline on pushes to `main` and
`improvements/**`, and on pull requests targeting `main`. The workflow checks
Dart formatting, runs `flutter analyze`, and executes the automated test suite.
You can also start it manually from the Actions tab.
Testing should cover more than the happy path. The tests in this repository
cover the rules that are easiest to get wrong:

- **Domain rules** (`test/domain`): speaking-request lifecycle, host approval and
  stage limits, stepping down, mic/camera rules, chat validation, session end,
  round progression, single-vote enforcement, result reveal, response trimming.
- **Data layer** (`test/data`): discovery filters (private calls and invite-only
  rooms hidden, live-first sorting, search), creation validation, call creation,
  inbox responses, blocking, report validation, settings persistence.
- **Application state** (`test/app`): bootstrap, unread counts, settings
  persistence, blocking, report history.
- **Widgets** (`test/widget`): loading/empty/error states and their actions.
- **Device flow** (`integration_test`): primary navigation between the four
  destinations.

Still to add: real-time behaviour (reconnects, duplicate events, concurrent
participation), security tests for authorization boundaries, accessibility scans
and screenshot tests. Do not use real personal data in automated tests — all
fixtures are synthetic.

## Contribution guidelines

Contributions should be small, reviewable and accompanied by tests where
appropriate.

1. Open an issue describing the problem or proposed change.
2. Discuss significant architecture or product changes before implementation.
3. Use clear branch names and descriptive commit messages.
4. Run formatting, analysis and tests before submitting a pull request.
5. Document user-facing behaviour and any new configuration.
6. Never include secrets, private user data or unlicensed assets.

```bash
dart format .
flutter analyze
flutter test
```

## Current limitations

- **No backend.** Sessions, votes, messages, blocks and reports live in memory
  and reset when the app restarts.
- **No media transport.** Calls, rooms and shows simulate participants and
  connection quality; there is no WebRTC, no audio and no video.
- **No accounts.** The signed-in user is seeded; "Sign out" explains that
  accounts arrive with the backend.
- **Client-enforced rules.** Host approval, blocking and visibility rules are
  enforced in the repository and domain layer only. A production build must
  enforce them on the server.
- **Prototype notifications.** Reminders and approvals arrive in the in-app
  inbox only; there is no push channel.
- **Team Mode scoring and reactions** are presentation-only.
- **Local verification status:** the repository changes are committed, but
  Flutter commands have not been run in the authoring environment. Use the
  GitHub Actions quality workflow as the automated verification gate; review
  its run result before merging.

This README records the product direction and intended roadmap. Update it as
decisions are made and features become real.

## License

No license has been selected yet. Until a license is added to the repository, do
not assume that the project is open for reuse, redistribution or modification.
