import ISO_8824_1

extension IETF.RFC.`5915`.ECPrivateKey {
    @frozen public enum Version: Hashable, CaseIterable {
        case ecPrivkeyVer1
    }
}

extension IETF.RFC.`5915`.ECPrivateKey.Version {
    public var number: Int {
        switch self {
        case .ecPrivkeyVer1: 1
        }
    }

    init(_ number: Int) throws(ISO.`8824`.`1`.Error) {
        guard let version = Self.allCases.first(where: { $0.number == number }) else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(reason: "ECPrivateKey has version 1 (ecPrivkeyVer1), not \(number)")
        }
        self = version
    }
}
