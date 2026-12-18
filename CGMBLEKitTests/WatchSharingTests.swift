//
//  WatchSharingTests.swift
//  CGMBLEKit
//
//  Read on Apple Watch: the phone keeps listening on the phone app's slot; its watch reads the
//  transmitter itself on the receiver's slot, from the phone's export.
//

import XCTest
@testable import CGMBLEKit

class WatchSharingTests: XCTestCase {

    func testLoginTakesThePhoneAppSlotUnlessToldOtherwise() {
        XCTAssertEqual(AuthRequestTxMessage().data.last, 0x02)
        XCTAssertEqual(AuthRequestTxMessage(slot: .receiver).data.last, 0x01)
        XCTAssertEqual(AuthRequestTxMessage(slot: .receiver).data.count, 10)
    }

    func testAStateSavedBeforeTheWatchSettingsReadsAsBefore() {
        let state = TransmitterManagerState(rawValue: ["transmitterID": "8G1234", "shouldSyncToRemoteService": true])!
        XCTAssertFalse(state.readOnAppleWatch)
        XCTAssertFalse(state.readsAsReceiver)
        XCTAssertTrue(state.passiveModeEnabled)
        XCTAssertNil(state.rawValue["readOnAppleWatch"])
        XCTAssertNil(state.rawValue["readsAsReceiver"])
    }

    func testTheWatchSettingsAreSaved() {
        var state = TransmitterManagerState(transmitterID: "8G1234")
        state.readOnAppleWatch = true
        let restored = TransmitterManagerState(rawValue: state.rawValue)!
        XCTAssertTrue(restored.readOnAppleWatch)
        XCTAssertFalse(restored.readsAsReceiver)
    }

    func testTheExportLeavesThePhoneSettingsBehind() {
        var phone = TransmitterManagerState(transmitterID: "8G1234", sensorStartOffset: 1234)
        phone.readOnAppleWatch = true
        phone.reportedSensorIssue = "warmup"
        let exported = phone.exported
        XCTAssertEqual(exported.transmitterID, "8G1234")
        XCTAssertEqual(exported.sensorStartOffset, 1234)
        XCTAssertFalse(exported.readOnAppleWatch)
        XCTAssertNil(exported.reportedSensorIssue)
    }

    func testTheWatchCopyReadsActivelyOnTheReceiverSlotAndDoesNotUpload() {
        var phone = TransmitterManagerState(transmitterID: "8G1234", shouldSyncToRemoteService: true)
        phone.readOnAppleWatch = true
        let copy = TransmitterManagerState.adopted(from: phone.exported.rawValue)!
        XCTAssertTrue(copy.readsAsReceiver)
        XCTAssertFalse(copy.passiveModeEnabled)
        XCTAssertFalse(copy.shouldSyncToRemoteService)
        XCTAssertFalse(copy.readOnAppleWatch)
        // Saved and restored on the watch, it stays a receiver.
        let relaunched = TransmitterManagerState(rawValue: copy.rawValue)!
        XCTAssertTrue(relaunched.readsAsReceiver)
        XCTAssertFalse(relaunched.passiveModeEnabled)
    }

    func testAnExportWithoutATransmitterIsNotAdopted() {
        XCTAssertNil(TransmitterManagerState.adopted(from: ["shouldSyncToRemoteService": true]))
    }
}
