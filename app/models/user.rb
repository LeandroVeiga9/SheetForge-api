class User < ApplicationRecord
  has_secure_password

  has_many :refresh_tokens, dependent: :destroy
  has_many :characters, dependent: :destroy

  EMAIL_REGEX = /\A[^\s@]+@[^\s@]+\.[^\s@]+\z/

  before_validation :normalize_email

  validates :name, presence: true, length: { minimum: 2 }
  validates :email,
            presence: true,
            uniqueness: { case_sensitive: false },
            format: { with: EMAIL_REGEX }
  # has_secure_password já valida presença da senha na criação.
  validates :password, length: { minimum: 6 }, allow_nil: true

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
