# Module 11 — Widgets & Live Activities

**Concept:** Extend a small set of app actions and useful state onto system surfaces with explicit process and data boundaries.

## Build
A “Tonight's meal” widget and a timer Live Activity. App Intents/App Shortcuts open a recipe, start a cooking session, or create a timer.

## Concepts
WidgetKit timelines, ActivityKit lifecycle, App Intents, deep links, shared containers, extension process boundaries, interactive widgets, and capability-gated newer App Intents APIs.

## Exercises
Start an action from a widget while the app is closed; update/cancel a timer; test stale timeline data; and ensure app and extension writes cannot conflict.

## Acceptance criteria
Widgets present useful stale-safe information, actions route to the right app state, and cross-process writes are coordinated.

## Run and check

Open `WidgetsLiveActivities.xcodeproj` in Xcode with the iOS 27 SDK. The app uses the sibling MealLabCore package.

Add Tonight’s meal to the Home Screen. Close the app and tap the card or run the Tonight’s recipe shortcut. Both should open tomato toast. Go back, start a timer, lock the phone, then add a minute and end it.

Dinner is a fixed teaching recipe compiled into both targets. The widget never reads app defaults or writes meal data. The shortcut runs in the app. Only the app changes the Live Activity through ActivityKit.

The system counts down to the published date. At zero the display can remain until dismissed. Use Module 08 for an audible alarm. Check Live Activities permissions on a device.
