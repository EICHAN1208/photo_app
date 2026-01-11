class User < ApplicationRecord
  has_secure_password
  has_many :photos, dependent: :destroy

  before_validation :normalize_email

  validates :email, presence: true

  private

  def normalize_email
    # メールアドレスは大文字小文字を区別せずに比較できるようにするため保存するときは小文字に必ず変換する
    self.email = email.to_s.strip.downcase
  end
end
