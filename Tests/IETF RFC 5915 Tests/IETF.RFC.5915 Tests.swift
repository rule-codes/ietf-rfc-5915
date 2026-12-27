import IETF_RFC_5480
import ISO_8824_1
import ISO_8825_1
import Testing

@testable import IETF_RFC_5915

enum `IETF.RFC.5915 Tests` {}

extension `IETF.RFC.5915 Tests` {
    @Suite struct `ECPrivateKey` {}
    @Suite struct `Version` {}
}

func octets(_ hex: String) -> [UInt8] {
    var result: [UInt8] = []
    var index = hex.startIndex
    while index < hex.endIndex {
        let next = hex.index(index, offsetBy: 2)
        if let octet = UInt8(hex[index..<next], radix: 16) { result.append(octet) }
        index = next
    }
    return result
}

func der<Value: ISO.`8825`.`1`.DER.Serializable>(_ value: Value) throws(Value.ASN1Failure) -> [UInt8] {
    var serializer = ISO.`8825`.`1`.DER.Serializer()
    try serializer.serialize(value)
    return serializer.serializedBytes
}

let p256Scalar = octets("c9668d91e9bf6f86bb9555650a363027773a4529cb35a66202a3c4ca6ce2f2fe")
let p256X = octets("50330ecefc12fad675c705bdfe5ad074d03e63f63169576afbd6c3fdf9d0c5de")
let p256Y = octets("1356f82244427b10939b735af3f223e90876cc8eb19e8ff3876127040c9e0d2c")

let p256 = octets(
    "30770201010420c9668d91e9bf6f86bb9555650a363027773a4529cb35a66202a3c4ca6ce2f2fe"
        + "a00a06082a8648ce3d030107"
        + "a1440342000450330ecefc12fad675c705bdfe5ad074d03e63f63169576afbd6c3fdf9d0c5de"
        + "1356f82244427b10939b735af3f223e90876cc8eb19e8ff3876127040c9e0d2c"
)

let p256InPKCS8 = octets(
    "306b0201010420c9668d91e9bf6f86bb9555650a363027773a4529cb35a66202a3c4ca6ce2f2fe"
        + "a1440342000450330ecefc12fad675c705bdfe5ad074d03e63f63169576afbd6c3fdf9d0c5de"
        + "1356f82244427b10939b735af3f223e90876cc8eb19e8ff3876127040c9e0d2c"
)

let p384 = octets(
    "3081a4020101043030e9e60f7b22a121523a29e41bc8feb58c05a04a82c8e1032e04f787c291830e787946bbdc72f3acd06479d611c5fca4"
        + "a00706052b81040022"
        + "a164036200043c509157708b697294e46f294eff7699a8290b2b3f315a34921f2353bfdab9c1aebb711924030b352229586045e3947"
        + "35fcbe1ad9e1123c9c20d70505d82b75172dbbafad6a20cb62044f6c170db6bcb2cde25c9a0bd406277931dfa203445cc"
)

extension `IETF.RFC.5915 Tests`.`ECPrivateKey` {
    @Test
    func `An OpenSSL P-256 key reads with its scalar, curve and public point`() throws {
        let key = try IETF.RFC.`5915`.ECPrivateKey(derEncoded: p256)
        #expect(key.version == .ecPrivkeyVer1)
        #expect(key.privateKey == p256Scalar)
        #expect(key.parameters == .secp256r1)
        #expect(key.publicKey == .uncompressed(x: p256X, y: p256Y))
        #expect(try der(key) == p256)
    }

    @Test
    func `The key inside the PKCS 8 form reads without parameters`() throws {
        let key = try IETF.RFC.`5915`.ECPrivateKey(derEncoded: p256InPKCS8)
        #expect(key.parameters == nil)
        #expect(key.privateKey == p256Scalar)
        #expect(key.publicKey == .uncompressed(x: p256X, y: p256Y))
        #expect(try der(key) == p256InPKCS8)
    }

    @Test
    func `An OpenSSL P-384 key reads on secp384r1 with 48-octet values`() throws {
        let key = try IETF.RFC.`5915`.ECPrivateKey(derEncoded: p384)
        #expect(key.parameters == .secp384r1)
        #expect(key.privateKey.count == 48)
        guard case .uncompressed(let x, let y) = key.publicKey else {
            Issue.record("expected an uncompressed point")
            return
        }
        #expect(x.count == 48)
        #expect(y.count == 48)
        #expect(try der(key) == p384)
    }

    @Test
    func `A key with only its scalar writes and reads back`() throws {
        let key = IETF.RFC.`5915`.ECPrivateKey(privateKey: p256Scalar)
        let encoded = try der(key)
        #expect(encoded == octets("30250201010420") + p256Scalar)
        #expect(try IETF.RFC.`5915`.ECPrivateKey(derEncoded: encoded) == key)
    }

    @Test
    func `A compressed public key without a curve keeps its parity`() throws {
        let key = IETF.RFC.`5915`.ECPrivateKey(privateKey: p256Scalar, publicKey: .compressed(x: p256X, parity: .odd))
        #expect(try IETF.RFC.`5915`.ECPrivateKey(derEncoded: der(key)) == key)
    }

    @Test
    func `Version 2 is refused`() {
        var encoded = p256
        encoded[4] = 0x02
        #expect(throws: ISO.`8824`.`1`.Error.self) { try IETF.RFC.`5915`.ECPrivateKey(derEncoded: encoded) }
    }

    @Test
    func `An empty privateKey is refused`() {
        #expect(throws: ISO.`8824`.`1`.Error.self) {
            try IETF.RFC.`5915`.ECPrivateKey(derEncoded: octets("3005020101" + "0400"))
        }
    }

    @Test
    func `implicitCurve in the parameters is refused`() {
        #expect(throws: ISO.`8824`.`1`.Error.self) {
            try IETF.RFC.`5915`.ECPrivateKey(derEncoded: octets("30290201010420") + p256Scalar + octets("a0020500"))
        }
    }

    @Test
    func `A public point of the wrong size for the named curve is refused`() throws {
        let key = IETF.RFC.`5915`.ECPrivateKey(privateKey: p256Scalar, parameters: .secp384r1, publicKey: .uncompressed(x: p256X, y: p256Y))
        #expect(throws: ISO.`8824`.`1`.Error.self) { try IETF.RFC.`5915`.ECPrivateKey(derEncoded: der(key)) }
    }

    @Test
    func `A publicKey whose bits do not fill whole octets is refused`() {
        var encoded = p256
        encoded[encoded.count - 66] = 0x01
        #expect(throws: ISO.`8824`.`1`.Error.self) { try IETF.RFC.`5915`.ECPrivateKey(derEncoded: encoded) }
    }

    @Test
    func `A public point that is not an ECPoint is refused`() {
        for encoding in [[UInt8](), [0x04], [0x04, 0x01, 0x02, 0x03], [0x05, 0x01]] {
            #expect(throws: ISO.`8824`.`1`.Error.self) { try IETF.RFC.`5480`.ECPoint(octets: encoding) }
        }
    }
}

extension `IETF.RFC.5915 Tests`.`Version` {
    @Test
    func `ecPrivkeyVer1 is version 1`() throws {
        #expect(IETF.RFC.`5915`.ECPrivateKey.Version.ecPrivkeyVer1.number == 1)
        #expect(try IETF.RFC.`5915`.ECPrivateKey.Version(1) == .ecPrivkeyVer1)
        #expect(throws: ISO.`8824`.`1`.Error.self) { try IETF.RFC.`5915`.ECPrivateKey.Version(0) }
    }
}
