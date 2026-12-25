# PiceaCompanion iOS/iPadOS

SwiftUI prototype based on a clean-room feature inventory of the authorized local APK analysis.

## Build

Open `ios/PiceaCompanion.xcodeproj` in Xcode on macOS, select the `PiceaCompanion` scheme, configure your Apple signing team, and run on an iPhone/iPad or simulator.

GitHub Actions workflow `iOS Build` produces a simulator ZIP and an **unsigned** arm64 iPhone IPA. The unsigned IPA must be signed with an Apple Developer certificate and provisioning profile before installing on a physical device.
