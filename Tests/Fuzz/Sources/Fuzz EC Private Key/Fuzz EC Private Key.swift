import IETF_RFC_5915
import ISO_8824_1
import ISO_8825_1

/// Reads an ECPrivateKey. What was read is written back byte for byte.
@c(LLVMFuzzerTestOneInput)
public func fuzz(_ data: UnsafePointer<UInt8>?, _ size: Int) -> CInt {
    // SAFETY: libFuzzer gives `size` bytes at `data`, alive for this call.
    let bytes = unsafe [UInt8](UnsafeBufferPointer(start: data, count: size))

    let value: IETF.RFC.`5915`.ECPrivateKey
    do throws(ISO.`8824`.`1`.Error) {
        value = try IETF.RFC.`5915`.ECPrivateKey(derEncoded: bytes)
    } catch {
        return 0
    }

    var serializer = ISO.`8825`.`1`.DER.Serializer()
    do throws(ISO.`8824`.`1`.Error) {
        try serializer.serialize(value)
    } catch {
        preconditionFailure("a value that was read is not written: \(error)")
    }
    precondition(serializer.serializedBytes == bytes, "bytes that were read are not the DER of what they say")
    return 0
}
