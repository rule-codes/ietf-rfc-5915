public import IETF_RFC_5480
public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5915`.ECPrivateKey: ISO.`8825`.`1`.DER.ImplicitlyTaggable {
    public static var defaultIdentifier: ISO.`8824`.`1`.Identifier {
        .sequence
    }

    public init(derEncoded node: ISO.`8825`.`1`.Node, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(ISO.`8824`.`1`.Error) {
        self = try ISO.`8825`.`1`.DER.sequence(node, identifier: identifier) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(ISO.`8824`.`1`.Error) -> Self in
            let version = try IETF.RFC.`5915`.ECPrivateKey.Version(Int(derEncoded: &nodes))
            let privateKey = try ISO.`8824`.`1`.OctetString(derEncoded: &nodes)
            guard !privateKey.bytes.isEmpty else {
                throw ISO.`8824`.`1`.Error.invalidASN1Object(reason: "The privateKey of an ECPrivateKey holds at least one octet")
            }
            let parameters = try ISO.`8825`.`1`.DER.optionalExplicitlyTagged(&nodes, tagNumber: 0, tagClass: .contextSpecific) { node throws(ISO.`8824`.`1`.Error) in
                try IETF.RFC.`5480`.Curve(ISO.`8824`.`1`.ObjectIdentifier(derEncoded: node))
            }
            let bits = try ISO.`8825`.`1`.DER.optionalExplicitlyTagged(&nodes, tagNumber: 1, tagClass: .contextSpecific) { node throws(ISO.`8824`.`1`.Error) in
                try ISO.`8824`.`1`.BitString(derEncoded: node)
            }
            let publicKey = try bits.map { (bits: ISO.`8824`.`1`.BitString) throws(ISO.`8824`.`1`.Error) -> IETF.RFC.`5480`.ECPoint in
                guard bits.paddingBits == 0 else {
                    throw ISO.`8824`.`1`.Error.invalidASN1Object(reason: "An ECPoint fills whole octets of the publicKey")
                }
                if let parameters {
                    return try IETF.RFC.`5480`.ECPoint(octets: bits.bytes, curve: parameters)
                }
                return try IETF.RFC.`5480`.ECPoint(octets: bits.bytes)
            }
            return Self(version: version, privateKey: Array(privateKey.bytes), parameters: parameters, publicKey: publicKey)
        }
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(ISO.`8824`.`1`.Error) {
        try coder.appendConstructedNode(identifier: identifier) { (coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) in
            try coder.serialize(self.version.number)
            try coder.serialize(ISO.`8824`.`1`.OctetString(contentBytes: ArraySlice(self.privateKey)))
            if let parameters = self.parameters {
                try coder.serialize(parameters.objectIdentifier, explicitlyTaggedWithTagNumber: 0, tagClass: .contextSpecific)
            }
            if let publicKey = self.publicKey {
                try coder.serialize(ISO.`8824`.`1`.BitString(bytes: ArraySlice(publicKey.octets)), explicitlyTaggedWithTagNumber: 1, tagClass: .contextSpecific)
            }
        }
    }
}
