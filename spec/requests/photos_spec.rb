RSpec.describe "Photos", type: :request do
  def attach_image(record, name: "test.jpg")
    record.image.attach(
      io: StringIO.new("fake image"),
      filename: name,
      content_type: "image/jpeg"
    )
  end

  it "未ログイン時はログイン画面へリダイレクトする" do
    get photos_path
    expect(response).to redirect_to(new_session_path)
  end

  it "ログインユーザーの写真を新しい順で表示する" do
    user = User.create!(email: "owner@example.com", password: "password123")
    other = User.create!(email: "other@example.com", password: "password123")

    older = Photo.new(title: "古い写真", user: user, created_at: 2.days.ago)
    attach_image(older, name: "older.jpg")
    older.save!

    newer = Photo.new(title: "新しい写真", user: user, created_at: 1.day.ago)
    attach_image(newer, name: "newer.jpg")
    newer.save!

    foreign = Photo.new(title: "他人の写真", user: other, created_at: 1.hour.ago)
    attach_image(foreign, name: "foreign.jpg")
    foreign.save!

    post session_path, params: { email: "owner@example.com", password: "password123" }
    get photos_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("新しい写真")
    expect(response.body).to include("古い写真")
    expect(response.body).not_to include("他人の写真")

    newer_index = response.body.index("新しい写真")
    older_index = response.body.index("古い写真")
    expect(newer_index).to be < older_index
  end
end
