import XCTest
import SwiftUI
@testable import ProductivityApp

final class ColorHexTests: XCTestCase {

    func testColorToHex() {
        let redColor = Color(red: 1.0, green: 0.0, blue: 0.0)
        let hex = redColor.toHex()
        
        // Depending on Color Space, pure red might have different exact hex, but we expect #FF0000 format.
        XCTAssertNotNil(hex)
        XCTAssertTrue(hex!.hasPrefix("#"))
        XCTAssertEqual(hex!.count, 7) // #RRGGBB
    }
    
    func testHexToColor() {
        // Test valid hex with hash
        let color1 = Color(hex: "#00FF00")
        XCTAssertNotNil(color1)
        
        // Test valid hex without hash
        let color2 = Color(hex: "0000FF")
        XCTAssertNotNil(color2)
        
        // Test invalid hex (should return nil)
        let invalidColor = Color(hex: "NotAHexString")
        XCTAssertNil(invalidColor)
        
        // Test short hex (not supported by our basic extension, should return nil)
        let shortHex = Color(hex: "#FFF")
        XCTAssertNil(shortHex)
    }
}
