// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "SwiftEnterpriseBankingAcademy", products: [.library(name: "BankCore", targets: ["BankCore"]), .executable(name: "bank-demo", targets: ["BankCLI"])], targets: [.target(name: "BankCore"), .executableTarget(name: "BankCLI", dependencies: ["BankCore"]), .testTarget(name: "BankCoreTests", dependencies: ["BankCore"])])
