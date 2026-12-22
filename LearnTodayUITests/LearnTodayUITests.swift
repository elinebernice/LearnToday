//
// LearnTodayUITests.swift
// LearnTodayUITests
//
// Created by Eline Tagsip on 11/15/26.
//

import XCTest

final class LearnTodayUITests: XCTestCase {

        override func setUpWithError() throws {
                    // In UI tests it is usually best to stop immediately when a failure occurs.
                    continueAfterFailure = false
        }

        override func tearDownWithError() throws {
        }

        @MainActor
        func testHomeScreenShowsLearningCategories() throws {
                    let app = XCUIApplication()
                    app.launch()

                    XCTAssertTrue(app.staticTexts["What do you want to learn?"].waitForExistence(timeout: 5))
                    XCTAssertTrue(app.staticTexts["English"].exists)
                    XCTAssertTrue(app.staticTexts["Swift"].exists)
        }

        @MainActor
        func testEnglishCategoryShowsPracticeOptions() throws {
                    let app = XCUIApplication()
                    app.launch()

                    app.staticTexts["English"].tap()

                    XCTAssertTrue(app.staticTexts["Vocabulary"].waitForExistence(timeout: 5))
                    XCTAssertTrue(app.staticTexts["Grammar"].exists)
                    XCTAssertTrue(app.staticTexts["Writing"].exists)
                    XCTAssertTrue(app.staticTexts["Interview Practice"].exists)
        }

        @MainActor
        func testLaunchPerformance() throws {
                    // This measures how long it takes to launch your application.
                    measure(metrics: [XCTApplicationLaunchMetric()]) {
                                    XCUIApplication().launch()
                    }
        }
}
