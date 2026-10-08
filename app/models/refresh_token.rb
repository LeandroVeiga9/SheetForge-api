require "digest"

class RefreshToken < ApplicationRecord
  belongs_to :user

  validates :token_digest, presence: true, uniqueness: true
  validates :expires_at, presence: true

  scope :active, -> { where(revoked_at: nil).where("expires_at > ?", Time.current) }

  # Gera um novo refresh token para o usuário.
  # Retorna [registro, token_bruto]. O token bruto só existe aqui — no banco
  # guardamos apenas o digest, então ele não pode ser recuperado depois.
  def self.generate_for(user, ttl: 30.days)
    raw = SecureRandom.urlsafe_base64(48)
    record = create!(
      user: user,
      token_digest: digest(raw),
      expires_at: ttl.from_now
    )
    [ record, raw ]
  end

  # Localiza um refresh token ativo a partir do valor bruto.
  def self.find_active(raw)
    return nil if raw.blank?

    active.find_by(token_digest: digest(raw))
  end

  def self.digest(raw)
    Digest::SHA256.hexdigest(raw)
  end

  def revoke!
    update!(revoked_at: Time.current)
  end

  def active?
    revoked_at.nil? && expires_at.future?
  end
end
