# mobile_bluetooth_sdk_ios_binary

Binary (XCFramework) distribution of [`mobile_bluetooth_sdk_ios`](https://github.com/GetSensr-io/mobile_bluetooth_sdk_ios) — the Sensor Bio Bluetooth transport SDK. Each tagged release wraps a specific source version as a precompiled `.xcframework` exposed via a single `.binaryTarget` in `Package.swift`.

## Consumption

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

Then in Swift:

```swift
import SensorBioBTSDK

let sdk = SB_BTSDK()
print(SB_BTSDK.Version)
```

## Versioning

Binary release tags mirror the source repo's tags exactly — `v7.0.109` here wraps `v7.0.109` in [`mobile_bluetooth_sdk_ios`](https://github.com/GetSensr-io/mobile_bluetooth_sdk_ios). To find out which source commit a binary release contains, look up the same tag in the source repo.

## Platform support

- iOS 15.0+ (device `arm64`, simulator `arm64`)

`x86_64` simulator slices are not currently shipped. macOS slices are not currently shipped (the source SDK supports `.macOS(.v13)` but the binary distribution is iOS-only for now).

## Building a new release

See [`scripts/build-xcframework.sh`](scripts/build-xcframework.sh). End-to-end, a new release is:

1. Tag the source repo (`mobile_bluetooth_sdk_ios`) at the new version, e.g. `v7.0.110`.
2. Run `scripts/build-xcframework.sh --source-repo /path/to/mobile_bluetooth_sdk_ios --tag v7.0.110` from this repo. The script produces `build/SensorBioBTSDK.xcframework`, zips it, and prints the SHA-256 checksum.
3. Update [`Package.swift`](Package.swift) with the new URL + checksum, commit + push.
4. Tag this repo at the matching version, push the tag, and publish a GitHub Release with `SensorBioBTSDK.xcframework.zip` attached.

(A driver `scripts/release.sh` that automates steps 2–4 is planned for Phase 6.15d.)
