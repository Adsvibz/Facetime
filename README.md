# FaceQueue

A native SwiftUI iOS app that manages a manually controlled FaceTime call queue.

## Features
- Paste phone numbers separated by newlines, commas, semicolons, spaces, or tabs.
- Basic normalization (`00` becomes `+`), duplicate removal, and local persistence.
- Replace or append to the queue.
- Open the current number using the `facetime://` URL scheme.
- Next, Pause, Resume, and Stop controls.

## Important iOS limitation
FaceQueue does not automate taps inside FaceTime, detect when a FaceTime call ends, or place calls in the background. The user must initiate/confirm calls as iOS requires and tap **Next** after returning to FaceQueue.

## Open in Xcode
1. Open `FaceQueue.xcodeproj` on a Mac with Xcode.
2. Change the bundle identifier from `com.example.FaceQueue` to a unique identifier.
3. Select your Apple development team under Signing & Capabilities if building locally.
4. Build for a physical iPhone.

## GitHub Actions
The workflow at `.github/workflows/build-ipa.yml` runs on GitHub-hosted macOS and creates an **unsigned IPA artifact**.

An unsigned IPA is not installable as-is. To install on a device, it must be signed with a valid Apple Development/Ad Hoc certificate and matching provisioning profile, or signed later with a supported sideloading tool. The workflow intentionally does not contain certificates or signing secrets.

## Suggested next step for signed IPA
Add a separate signing workflow using:
- `P12_BASE64`: base64-encoded `.p12` signing certificate
- `P12_PASSWORD`: certificate password
- `PROVISION_PROFILE_BASE64`: base64-encoded provisioning profile
- a unique bundle identifier matching the provisioning profile

Never commit certificates, private keys, or provisioning profiles to the repository.
