# Socio — project memory

A short decision log so the next contributor does not have to reverse-engineer
the prototype. Newest decisions last.

## Product

- Four primary destinations: Discover, Calls, Create, Inbox. Profile and
  settings hang off the avatar in each page header.
- A session is one of three kinds: private call, live room, interactive show.
  All three share the same room state so host controls, reporting and blocking
  behave identically.
- Speaking is always opt-in and host-approved. There is no path from "listener"
  to "on stage" that skips `SessionRoomState.reviewRequest`.
- Private calls are never discoverable. `SocioSession.isDiscoverable` is the
  single rule the repository applies.

## Architecture

- `lib/domain` holds models and rules and imports nothing from Flutter, so the
  rules are unit-tested directly.
- `lib/data` owns the `SocioRepository` interface and one in-memory
  implementation. Screens never touch collections directly; they call the
  repository, which is shaped like a server API (async, permission-checked).
- `lib/app` owns app-wide state (`AppController`), theme, accessibility frame,
  routing helpers and the shell.
- Feature folders own their pages and their controllers. `SessionController`
  is shared by live rooms, shows and calls because all three operate on
  `SessionRoomState`.
- Asynchronous UI is explicit through `AsyncValue<T>` plus the shared
  `SocioLoading` / `SocioErrorView` / `SocioEmptyView` widgets.

## SDK and packages

- Material widgets come from `material_ui` (the standalone Material library for
  Flutter 3.47+), not `package:flutter/material.dart`, because
  `material_3_expressive` is built against `material_ui`. Mixing the two would
  mix two different `ThemeData` types.
- `material_3_expressive: ^1.2.5` supplies the expressive navigation bar and
  button. Its surface area is deliberately small: `M3ENavigationBar` in the
  shell and `M3EButton` inside `SocioButton`. Everything else is Material.
- No state-management package, networking package or media SDK has been added
  yet. Each of those needs an evaluation before adoption (see README).

## Accessibility

- Reduced motion is honoured twice: the platform setting and the in-app
  switch both flow through `AccessibilityFrame`.
- Every icon-only control has a tooltip or semantics label. Stage tiles carry a
  spoken label that includes role and mute state.
- Avatars are initials-based, not colour-only indicators; colour is a
  secondary cue.

## Known gaps

- No authentication, persistence, networking, WebRTC, captions service or
  moderation pipeline. The in-memory repository resets on restart.
- Blocking and reporting are client-enforced. A server must be the authority.
- The prototype has no photo/asset pipeline; every image is a gradient.
