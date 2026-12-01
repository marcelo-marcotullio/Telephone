//
//  RegistrationStatusTests.swift
//  Telephone
//
//  Copyright © 2026 Telephone status widget contributors
//
//  Telephone is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  Telephone is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//

import XCTest

final class RegistrationStatusTests: XCTestCase {
    func testAppendsAccountWithNewIdentifier() {
        var sut = RegistrationStatus()

        sut.update(account("a", .registered))
        sut.update(account("b", .offline))

        XCTAssertEqual(sut.accounts, [account("a", .registered), account("b", .offline)])
    }

    func testReplacesAccountWithSameIdentifierKeepingPosition() {
        var sut = RegistrationStatus()
        sut.update(account("a", .connecting))
        sut.update(account("b", .offline))

        sut.update(account("a", .registered))

        XCTAssertEqual(sut.accounts, [account("a", .registered), account("b", .offline)])
    }

    func testRemovesAccountByIdentifier() {
        var sut = RegistrationStatus()
        sut.update(account("a", .registered))
        sut.update(account("b", .unavailable))

        sut.removeAccount(id: "a")

        XCTAssertEqual(sut.accounts, [account("b", .unavailable)])
    }

    func testSurvivesEncodingAndDecoding() throws {
        var sut = RegistrationStatus(isAppRunning: true, updated: Date(timeIntervalSince1970: 1_000))
        sut.update(account("a", .unavailable))

        let result = try JSONDecoder().decode(RegistrationStatus.self, from: JSONEncoder().encode(sut))

        XCTAssertEqual(result, sut)
    }

    private func account(_ id: String, _ state: RegistrationStatus.State) -> RegistrationStatus.Account {
        RegistrationStatus.Account(id: id, name: "Account \(id)", state: state)
    }
}
