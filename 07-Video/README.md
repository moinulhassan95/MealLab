# Module 07 — Video

**Concept:** Manage playback as a lifecycle-driven feature, not just a player view.

## Build
Play a short instructional clip or supported recipe video with AVKit. Add picture-in-picture when the source and product flow make it useful. HLS may use a stable public sample stream; do not assume arbitrary provider YouTube URLs may be embedded or redistributed.

## Concepts
AVPlayer state, AVKit presentation, PiP lifecycle, HLS, interruptions, buffering/error UI, subtitles and accessibility, background playback policy, and SwiftUI/WebKit integration only where the installed SDK supports it.

## Exercises
Pause/resume across navigation and interruptions, simulate a failed stream, and compare captions authored in the source with system-generated subtitle features available on supported OS/device combinations.

## Acceptance criteria
Playback has clear loading/error states, PiP is optional and tested on supported hardware, and the source's terms and playback behavior are respected.

## Run and check

Open `Video.xcodeproj` in Xcode with the iOS 27 SDK. The app uses the sibling MealLabCore package.

Select your own short recipe video in Photos. Play, scrub, pause, switch clips and try an unavailable iCloud asset. AVKit offers captions when the source contains them. Check Picture in Picture, background playback and interruption recovery on a supported phone. The player uses a temporary copy and removes it when replaced or dismissed.
