import Foundation
import CryptoKit

struct CryptoService {
    static func aesGCMDecrypt(key: Data, nonce: Data, aad: Data? = nil, ciphertextAndTag: Data) throws -> Data {
        let symmetricKey = SymmetricKey(data: key)
        let sealedBox = try AES.GCM.SealedBox(nonce: AES.GCM.Nonce(data: nonce), ciphertext: ciphertextAndTag.dropLast(16), tag: ciphertextAndTag.suffix(16))
        return try AES.GCM.open(sealedBox, using: symmetricKey, authenticating: aad ?? Data())
    }

    static func aesGCMEncrypt(key: Data, nonce: Data, aad: Data? = nil, plaintext: Data) throws -> Data {
        let sealed = try AES.GCM.seal(plaintext, using: SymmetricKey(data: key), nonce: AES.GCM.Nonce(data: nonce), authenticating: aad ?? Data())
        return sealed.ciphertext + sealed.tag
    }
}
