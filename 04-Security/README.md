# Module 04 — Security

**Concept:** Use platform security services to protect private profile data and make privacy visible.

## Build
A family profile containing preferences and restricted ingredients, gated by Face ID/Touch ID. Add a privacy cover when the app backgrounds and protect files using suitable platform data protection.

## Concepts
LocalAuthentication, Keychain access control, biometric enrollment changes, cancellation, data protection, App Transport Security, privacy-safe logging, and App Attest as a server trust concept.

## Exercises
Test success, failure, cancellation, no-enrollment, and changed-biometry paths. Document what data is protected and what remains visible.

## Acceptance criteria
Private fields are not shown before successful local authentication. Authentication is not treated as server identity. No private values enter logs. Certificate pinning is an optional threat-model comparison, not a default.

## What I learned
_To be updated during implementation._
