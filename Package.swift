// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "BlocksKit",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "BlocksKit", targets: ["BlocksKit"])
    ],
    targets: [
        .target(
            name: "BlocksKit",
            path: "BlocksKit",
            publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("include/BlocksKit"),
                // A failed assertion must not crash a released app
                .define("NS_BLOCK_ASSERTIONS", to: "1", .when(configuration: .release))
            ]
        )
    ]
)
