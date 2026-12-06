require "openssl"

class AuthSession < ApplicationRecord
  TTL = 12.hours

  belongs_to :user, polymorphic: true
  
  def self.start_for(user)
    raw = SecureRandom.urlsafe_base64(32)
    create!(user: user, token_digest: digest(raw), expires_at: Time.current + TTL)
    raw
  end

  def self.find_user(raw)
    return nil if raw.blank?

    session = find_by(token_digest: digest(raw))
    return nil unless session && session.expires_at > Time.current

    session.user
  end

  def self.revoke(raw)
    find_by(token_digest: digest(raw.to_s))&.destroy
  end

  def self.digest(raw)
    OpenSSL::Digest::SHA256.hexdigest(raw.to_s)
  end
end