# Module 05 — Encryption

**Concept:** Understand encryption at rest and secure sharing by combining established cryptographic primitives correctly.

## Build
Encrypt a private family recipe card with CryptoKit AES-GCM and manage its key through Keychain. As a stretch, create an encrypted envelope for a recipient using CryptoKit HPKE and sign provenance where the chosen API supports it.

## Concepts
Authenticated encryption, key generation and rotation, Keychain access control, public-key recipient workflows, serialization, recovery limitations, and the difference between encryption and authentication.

## Exercises
Round-trip a recipe, reject a tampered ciphertext, rotate a key, and document how a recipient obtains their private key. Compare a classical HPKE suite with a post-quantum suite exposed by the installed CryptoKit SDK.

## Acceptance criteria
No custom cryptographic algorithm is written. The README states key lifecycle, recovery limits, supported API availability, and which threat the design does not address.

## What I learned
_To be updated during implementation._
