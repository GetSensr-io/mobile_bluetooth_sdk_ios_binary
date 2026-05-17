// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SensorBioBTSDK",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "SensorBioBTSDK",
            targets: ["SensorBioBTSDK"])
    ],
    targets: [
        .binaryTarget(
            name: "SensorBioBTSDK",
            url: "https://github.com/GetSensr-io/mobile_bluetooth_sdk_ios_binary/releases/download/v7.0.109/SensorBioBTSDK.xcframework.zip",
            checksum: "324eb9498bf8d8517ade0a278a3eb8fe9e1f2c3b6fac29a16e8034872a05be2f"
        )
    ]
)
