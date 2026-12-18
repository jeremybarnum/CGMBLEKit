//
//  AuthRequestTxMessage.swift
//  xDrip5
//
//  Created by Nathan Racklyeft on 11/22/15.
//  Copyright © 2015 Nathan Racklyeft. All rights reserved.
//

import Foundation


/// Which of the transmitter's display slots a login takes: the phone app's (where Loop on the phone
/// listens beside the Dexcom app), or the receiver's (a Dexcom receiver, a pump, or a watch reading
/// the transmitter itself).
public enum TransmitterSlot: UInt8 {
    case receiver = 0x01
    case phoneApp = 0x02
}

struct AuthRequestTxMessage: TransmitterTxMessage {
    let singleUseToken: Data
    let endByte: UInt8

    init(slot: TransmitterSlot = .phoneApp) {
        endByte = slot.rawValue
        let uuid = UUID().uuid

        singleUseToken = Data([uuid.0, uuid.1, uuid.2, uuid.3,
                               uuid.4, uuid.5, uuid.6, uuid.7])
    }

    var data: Data {
        var data = Data(for: .authRequestTx)
        data.append(singleUseToken)
        data.append(endByte)
        return data
    }
}
