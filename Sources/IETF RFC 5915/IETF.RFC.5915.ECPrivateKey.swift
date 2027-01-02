internal import CPU
public import IETF_RFC_5480

extension IETF.RFC.`5915` {
    @frozen public struct ECPrivateKey: Hashable {
        public var version: IETF.RFC.`5915`.ECPrivateKey.Version

        public var privateKey: [UInt8]

        public var parameters: IETF.RFC.`5480`.Curve?

        public var publicKey: IETF.RFC.`5480`.ECPoint?

        public init(
            version: IETF.RFC.`5915`.ECPrivateKey.Version = .ecPrivkeyVer1,
            privateKey: [UInt8],
            parameters: IETF.RFC.`5480`.Curve? = nil,
            publicKey: IETF.RFC.`5480`.ECPoint? = nil
        ) {
            CPU.Secret.mark(privateKey.span.bytes)
            self.version = version
            self.privateKey = privateKey
            self.parameters = parameters
            self.publicKey = publicKey
        }
    }
}
