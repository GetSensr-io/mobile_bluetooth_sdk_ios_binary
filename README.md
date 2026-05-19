# mobile_bluetooth_sdk_ios_binary

> ⚠️ **Archived 2026-05-19. Superseded by [`mobile_sensorbio_sdk_ios_binary`](https://github.com/GetSensr-io/mobile_sensorbio_sdk_ios_binary).**
>
> Phase 3 of the SDK's binary-distribution refactor (2026-05-18) moved away from SwiftPM `.binaryTarget` distribution toward CocoaPods + xcframeworks. The BLE SDK is now shipped as a sibling `.xcframework` inside `mobile_sensorbio_sdk_ios_binary/SensorBio/` and vendored by that repo's umbrella `SensorBioSDK.podspec` — customers no longer need a separate dep for the BT SDK.
>
> If you were pinning `.package(url: ".../mobile_bluetooth_sdk_ios_binary.git", from: "7.0.x")`, replace with:
>
> ```ruby
> # In your Podfile:
> pod 'SensorBioSDK',
>   :git => 'git@github.com:GetSensr-io/mobile_sensorbio_sdk_ios_binary.git',
>   :tag => 'v0.2.0'
> ```
>
> The `SensorBioBTSDK` symbols still ship — just as part of the SensorBioSDK CocoaPod, not as a standalone SwiftPM target.
>
> The BT SDK source itself still lives at [`mobile_bluetooth_sdk_ios`](https://github.com/GetSensr-io/mobile_bluetooth_sdk_ios) (now dual-published as a Swift Package and a CocoaPod via the podspec landed in [#19](https://github.com/GetSensr-io/mobile_bluetooth_sdk_ios/pull/19)).

---

## Historical content

Binary (XCFramework) distribution of [`mobile_bluetooth_sdk_ios`](https://github.com/GetSensr-io/mobile_bluetooth_sdk_ios) — the Sensor Bio Bluetooth transport SDK. Each tagged release wraps a specific source version as a precompiled `.xcframework` exposed via a single `.binaryTarget` in `Package.swift`.

### Consumption (historical, no longer recommended)

```swift
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "YourApp",
    platforms: [.iOS(.v15)],
    dependencies: [
        .package(
            url: "https://github.com/GetSensr-io/mobile_bluetooth_sdk_ios_binary.git",
            from: "7.0.109"
        )
    ],
    targets: [
        .target(
            name: "YourApp",
            dependencies: [
                .product(name: "SensorBioBTSDK", package: "mobile_bluetooth_sdk_ios_binary")
            ]
        )
    ]
)
```

### Versioning

Binary release tags mirror the source repo's tags exactly — `v7.0.109` here wraps `v7.0.109` in [`mobile_bluetooth_sdk_ios`](https://github.com/GetSensr-io/mobile_bluetooth_sdk_ios). The last release here was `v7.0.109`; subsequent BT SDK versions ship inside the SensorBioSDK binary repo.

### Platform support (historical)

- iOS 15.0+ (device `arm64`, simulator `arm64`)
