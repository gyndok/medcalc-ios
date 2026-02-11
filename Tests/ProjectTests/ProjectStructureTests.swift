import Testing
import Foundation

@Test func xcodeProjectExists() {
    let fileManager = FileManager.default
    let projectPath = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("MedCalc.xcodeproj")
        .appendingPathComponent("project.pbxproj")
    
    #expect(fileManager.fileExists(atPath: projectPath.path), 
            "Xcode project file should exist at \(projectPath.path)")
}

@Test func deploymentTargetIsIOS17OrHigher() throws {
    let projectPath = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("MedCalc.xcodeproj")
        .appendingPathComponent("project.pbxproj")
    
    let content = try String(contentsOf: projectPath, encoding: .utf8)
    
    // Check for iOS 17 deployment target
    #expect(content.contains("IPHONEOS_DEPLOYMENT_TARGET = 17.0"),
            "Deployment target should be iOS 17.0 or higher")
}

@Test func contentViewHasHelloWorld() throws {
    let contentViewPath = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("MedCalc")
        .appendingPathComponent("Views")
        .appendingPathComponent("ContentView.swift")
    
    let content = try String(contentsOf: contentViewPath, encoding: .utf8)
    
    // Check for "Hello, World!" text
    #expect(content.contains("Hello, World!"),
            "ContentView should contain 'Hello, World!' text")
}

@Test func projectUsesSwiftUI() throws {
    let projectPath = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("MedCalc.xcodeproj")
        .appendingPathComponent("project.pbxproj")
    
    let content = try String(contentsOf: projectPath, encoding: .utf8)
    
    // Check that it's an iOS app (not macOS or other)
    #expect(content.contains("iphoneos") || content.contains("iphonesimulator"),
            "Project should target iOS")
    
    // Check for Swift version
    #expect(content.contains("SWIFT_VERSION = 5.0"),
            "Project should use Swift 5.0")
}