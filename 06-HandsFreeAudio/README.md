# Module 06 — Hands-free audio

**Concept:** Coordinate live speech input and spoken output with Swift concurrency and audio-session lifecycle.

## Build
Cooking mode reads a recipe step aloud and accepts a small command set such as next, repeat, pause, and start timer. Include touch controls as an equal path.

## Concepts
SpeechAnalyzer/SpeechTranscriber availability and assets, microphone and speech permissions, async sequences, command parsing, AVAudioSession, speech synthesis, interruptions, cancellation, and Now Playing integration where useful.

## Exercises
Test partial/ambiguous recognition, backgrounding, audio interruptions, denied permission, unavailable language/model, and voice-over use.

## Acceptance criteria
Voice mode starts only by user action, clearly indicates listening, handles cancellation and permission failures, and always has touch controls. Physical-device checks are documented.

## Run and check

Open `HandsFreeAudio.xcodeproj` in Xcode with the iOS 27 SDK. The app uses the sibling MealLabCore package.

Tap Repeat to hear the current step. Tap Listen for one English command. Test Next, Repeat, Pause and Start Timer, then deny microphone access and use the same touch actions. The one-minute display is foreground only.

Check audio routing, interruption, backgrounding and VoiceOver on a phone. This example uses SFSpeechRecognizer, which may require network access. Only final transcripts trigger commands.
