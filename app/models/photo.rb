class Photo < ApplicationRecord
  belongs_to :user
  has_one_attached :image

  validates :title, presence: { message: "を入力してください" }, length: { maximum: 30, message: "は30文字以内で入力してください" }
  validate :image_attached

  private

  def image_attached
    return if image.attached?

    errors.add(:image, "を入力してください")
  end
end
