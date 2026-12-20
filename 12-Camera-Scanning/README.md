# Module 12 — Camera & scanning (optional)

**Concept:** Turn real-world input into reviewable structured data.

## Build
Optionally scan a packaged food barcode and look up a matching product, or capture recipe text and use Vision text recognition to create an editable draft.

## Concepts
Camera authorization, Vision barcode/text recognition, OCR confidence and correction, external dataset terms, data provenance, and human confirmation.

## Exercises
Try poor lighting, partial labels, unknown barcodes, OCR mistakes, network loss, and ingredient aliases. Confirm current Open Food Facts API/license/attribution terms before integration.

## Acceptance criteria
Scanned data is a suggestion until reviewed; source and uncertainty are visible; missing data is not interpreted as absence of allergens.

## Run and check

Open `CameraScanning.xcodeproj` in Xcode with the iOS 27 SDK. The app uses the sibling MealLabCore package.

Take a picture of a recipe or choose a saved photo in the simulator. Try a handwritten quantity such as 1/2 cup. Compare the draft to the photo, correct the quantity and confirm. Scan another image and check that the previous confirmed text stays until you confirm again.

Camera returns image data. Scanner uses Vision to read lines locally and shows the lowest line confidence before editing. A high score can still hide a mistake. The confirmed text lasts only for this session.

Deny camera access and try Photos. Try an image with no words. This lesson follows the recipe text option and does not query a barcode service.
