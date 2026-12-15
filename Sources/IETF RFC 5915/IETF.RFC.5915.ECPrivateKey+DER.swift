public import IETF_RFC_5480
public import ISO_8824
public import ISO_8825

extension IETF.RFC.`5915`.ECPrivateKey: ISO.`8825`.DER.ImplicitlyTaggable {
    public static var defaultIdentifier: ISO.`8824`.Identifier {
        .sequence
    }

    public init(derEncoded node: ISO.`8825`.Node, withIdentifier identifier: ISO.`8824`.Identifier) throws(ISO.`8824`.Error) {
        self = try ISO.`8825`.DER.sequence(node, identifier: identifier) { (nodes: inout ISO.`8825`.Node.Collection.Iterator) throws(ISO.`8824`.Error) -> Self in
            let version = try IETF.RFC.`5915`.ECPrivateKey.Version(Int(derEncoded: &nodes))
            let privateKey = try ISO.`8824`.OctetString(derEncoded: &nodes)
            guard !privateKey.bytes.isEmpty else {
                throw ISO.`8824`.Error.invalidASN1Object(reason: "The privateKey of an ECPrivateKey holds at least one octet")
            }
            let parameters = try ISO.`8825`.DER.optionalExplicitlyTagged(&nodes, tagNumber: 0, tagClass: .contextSpecific) { node throws(ISO.`8824`.Error) in
                try IETF.RFC.`5480`.Curve(ISO.`8824`.ObjectIdentifier(derEncoded: node))
            }
            let bits = try ISO.`8825`.DER.optionalExplicitlyTagged(&nodes, tagNumber: 1, tagClass: .contextSpecific) { node throws(ISO.`8824`.Error) in
                try ISO.`8824`.BitString(derEncoded: node)
            }
            let publicKey = try bits.map { (bits: ISO.`8824`.BitString) throws(ISO.`8824`.Error) -> IETF.RFC.`5480`.ECPoint in
                guard bits.paddingBits == 0 else {
                    throw ISO.`8824`.Error.invalidASN1Object(reason: "An ECPoint fills whole octets of the publicKey")
                }
                return try IETF.RFC.`5915`.point(octets: bits.bytes, curve: parameters)
            }
            return Self(version: version, privateKey: Array(privateKey.bytes), parameters: parameters, publicKey: publicKey)
        }
    }

    public func serialize(into coder: inout ISO.`8825`.DER.Serializer, withIdentifier identifier: ISO.`8824`.Identifier) throws(ISO.`8824`.Error) {
        try coder.appendConstructedNode(identifier: identifier) { (coder: inout ISO.`8825`.DER.Serializer) throws(ISO.`8824`.Error) in
            try coder.serialize(self.version.number)
            try coder.serialize(ISO.`8824`.OctetString(contentBytes: self.privateKey[...]))
            if let parameters = self.parameters {
                try coder.serialize(parameters.objectIdentifier, explicitlyTaggedWithTagNumber: 0, tagClass: .contextSpecific)
            }
            if let publicKey = self.publicKey {
                try coder.serialize(ISO.`8824`.BitString(bytes: publicKey.octets[...]), explicitlyTaggedWithTagNumber: 1, tagClass: .contextSpecific)
            }
        }
    }
}

extension IETF.RFC.`5915` {
    static func point(octets: ArraySlice<UInt8>, curve: IETF.RFC.`5480`.Curve?) throws(ISO.`8824`.Error) -> IETF.RFC.`5480`.ECPoint {
        if let curve {
            return try IETF.RFC.`5480`.ECPoint(octets: octets, curve: curve)
        }
        let coordinates = Array(octets.dropFirst())
        switch octets.first {
        case 0x04 where !coordinates.isEmpty && coordinates.count.isMultiple(of: 2):
            let size = coordinates.count / 2
            return .uncompressed(x: Array(coordinates[..<size]), y: Array(coordinates[size...]))

        case 0x02 where !coordinates.isEmpty:
            return .compressed(x: coordinates, parity: .even)

        case 0x03 where !coordinates.isEmpty:
            return .compressed(x: coordinates, parity: .odd)

        default:
            throw ISO.`8824`.Error.invalidASN1Object(reason: "An ECPoint is 0x04 with two coordinates of one size, or 0x02 or 0x03 with one")
        }
    }
}
