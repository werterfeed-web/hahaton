require "openssl"
require "base64"

class DeviceSignature
  def self.verify(public_key_b64, message, signature_b64)
    key = OpenSSL::PKey.read(Base64.strict_decode64(public_key_b64))
    raw = Base64.strict_decode64(signature_b64)
    return false unless raw.bytesize == 64

    r = OpenSSL::BN.new(raw.byteslice(0, 32), 2)
    s = OpenSSL::BN.new(raw.byteslice(32, 32), 2)
    der = OpenSSL::ASN1::Sequence([
      OpenSSL::ASN1::Integer(r),
      OpenSSL::ASN1::Integer(s)
    ]).to_der

    key.verify("SHA256", der, message)
  rescue ArgumentError, OpenSSL::OpenSSLError
    false
  end
end