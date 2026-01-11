RSpec.describe Photo, type: :model do
  def build_photo(title: "テスト", attach: true)
    photo = Photo.new(title: title, user: User.create!(email: "owner@example.com", password: "password123"))
    if attach
      photo.image.attach(
        io: StringIO.new("fake image"),
        filename: "test.jpg",
        content_type: "image/jpeg"
      )
    end
    photo
  end

  it "タイトル未入力は無効" do
    photo = build_photo(title: "", attach: true)
    expect(photo).not_to be_valid
    expect(photo.errors[:title]).to be_present
  end

  it "画像未添付は無効" do
    photo = build_photo(title: "テスト", attach: false)
    expect(photo).not_to be_valid
    expect(photo.errors[:image]).to be_present
  end

  it "タイトルが30文字を超えると無効" do
    photo = build_photo(title: "a" * 31, attach: true)
    expect(photo).not_to be_valid
    expect(photo.errors[:title]).to be_present
  end
end
