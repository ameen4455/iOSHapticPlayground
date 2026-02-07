//
//  HapticPlaygroundUITests.swift
//  HapticPlaygroundUITests
//
//  Created by Ameen Azeez on 07/02/26.
//

import XCTest

final class HapticPlaygroundUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testSmokeUIKitAndCoreFlow() throws {
        let app = XCUIApplication()
        app.launch()

        let uikitButton = app.buttons["uikit-impact-medium-button"]
        XCTAssertTrue(uikitButton.waitForExistence(timeout: 2))
        uikitButton.tap()

        app.tabBars.buttons["Core"].tap()
        let corePlay = app.buttons["core-play-button"]
        XCTAssertTrue(corePlay.waitForExistence(timeout: 2))
        corePlay.tap()
    }
}
