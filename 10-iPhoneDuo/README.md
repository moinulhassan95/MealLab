# Module 10 — iPhone Duo

**Concept:** Design from the app's current available region and adapt when the device changes shape.

## Build
A cooking screen that can show a compact one-column flow, a wider ingredients-and-steps arrangement, and a tabletop media/timer layout when space permits.

## Concepts
SwiftUI size proposals, adaptive layouts, ArrangementView, reserved regions for physical divisions/occlusions, vertical toolbar placement, resizing, and optional hinge state as input. Use hinge notifications for hinge-driven interaction; use available layout/reserved-region APIs for layout decisions.

## Exercises
Resize continuously, switch poses during a cooking session, test folded/unfolded display regions, and ensure current step/timers survive layout changes. Add a manual posture control for environments without a physical Duo.

## Acceptance criteria
No fixed pixel dimensions or orientation checks determine layout. Controls avoid reserved regions and app state persists while the view arrangement changes.

## Run and check

Open `iPhoneDuo.xcodeproj` in Xcode with the iOS 27 SDK. The app uses the sibling MealLabCore package.

Start the minute timer and advance to step two. Toggle tabletop mode, resize the window and return to compact width. The countdown and current step should stay the same.

CookingView owns the step and deadline. Its child views only display them. A compact screen scrolls as one page. A regular width puts ingredients beside controls. On iOS 27.1 or later, a reserved region takes priority and ArrangementView splits the two panes along the physical separation.

Try a real divided display to check control placement. The tabletop toggle lets you practice on a single screen. This countdown is visual only.
