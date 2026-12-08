//
//  UserTests.swift
//  Organeeza
//
//  Created by Pedro Canute on 05/12/26.
//

import Testing
import Foundation
@testable import Organeeza

struct UserTests {
    @Test func trimmedName() throws {
        let userName = try User(name: "     canuteco     ", studyDayCount: 10, availableMinutesPerDay: 220)
        #expect(userName.name == "canuteco")
    }
    
    @Test func rejectBlankName() throws {
        #expect(throws: UserError.invalidName) {
            try User(name: "  ", studyDayCount: 20, availableMinutesPerDay: 200)
        }
    }
    
    @Test func rejectLongName() throws {
        #expect(throws: UserError.tooLongName) {
            try User(name: String(repeating: "x", count: 101), studyDayCount: 10, availableMinutesPerDay: 200)
        }
    }
    
    @Test func rejectInvalidDayCount() throws {
        #expect(throws: UserError.invalidDayCount) {
            try User(name: "Pedro", studyDayCount: 0, availableMinutesPerDay: 20)
        }
        #expect(throws: UserError.invalidDayCount) {
            try User(name: "Pedro", studyDayCount: -1, availableMinutesPerDay: 20)
        }
    }
    
    @Test func rejectInvalidAvailableMinutesPerDay() throws {
        #expect(throws: UserError.invalidAvailableMinutes) {
            try User(name: "canuteco", studyDayCount: 2, availableMinutesPerDay: 0)
        }
        #expect(throws: UserError.invalidAvailableMinutes) {
            try User(name: "canuteco", studyDayCount: 2, availableMinutesPerDay: -1)
        }
        #expect(throws: UserError.invalidAvailableMinutes) {
            try User(name: "canuteco", studyDayCount: 2, availableMinutesPerDay: 1440)
        }
    }
    
    @Test func createUser() throws {
        let user = try User(name: "canuteco", studyDayCount: 15, availableMinutesPerDay: 330)
        #expect(user.name == "canuteco")
        #expect(user.studyDayCount == 15)
        #expect(user.availableMinutesPerDay == 330)
    }
    
    @Test(arguments: [String(repeating: "x", count: 100)]) func accepts100Characters(name: String) throws {
        let user = try User(name: name, studyDayCount: 10, availableMinutesPerDay: 200)
        #expect(user.name.count == 100)
    }
    
    @Test(arguments: [1, 1439]) func acceptsValidMinuteLimits(minutes: Int) throws {
        let user = try User(name: "Pedro", studyDayCount: 1, availableMinutesPerDay: minutes)
        #expect(user.availableMinutesPerDay == minutes)
    }
}
