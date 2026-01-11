RSpec.describe "Photos", type: :request do
  def attach_image(record, name: "test.jpg")
    record.image.attach(
      io: StringIO.new("fake image"),
      filename: name,
      content_type: "image/jpeg"
    )
  end

  def with_uploaded_image
    file = Tempfile.new([ "upload", ".jpg" ])
    file.binmode
    file.write("fake image")
    file.rewind
    uploaded = Rack::Test::UploadedFile.new(file.path, "image/jpeg")
    yield uploaded
  ensure
    file.close
    file.unlink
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

  it "OAuth認可ページへのリンクを表示する" do
    User.create!(email: "owner@example.com", password: "password123")
    post session_path, params: { email: "owner@example.com", password: "password123" }

    get photos_path

    expected_url = "http://unifa-recruit-my-tweet-app.ap-northeast-1.elasticbeanstalk.com/oauth/authorize" \
                   "?client_id=uMhnGczNXsaJDVCTCV3r19CcCokdzmrk2IgmLYiVLPs" \
                   "&response_type=code" \
                   "&redirect_uri=http%3A%2F%2Flocalhost%3A3000%2Foauth%2Fcallback" \
                   "&scope=write_tweet"

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(expected_url)
    expect(response.body).to include("OAuth認可ページへ")
  end

  it "アクセストークンがある場合はツイートボタンが表示される" do
    user = User.create!(email: "owner@example.com", password: "password123")
    photo = Photo.new(title: "ツイート対象", user: user)
    attach_image(photo, name: "tweet.jpg")
    photo.save!

    post session_path, params: { email: "owner@example.com", password: "password123" }
    get photos_path

    expect(response.body).not_to include("ツイートする")

    get photos_path, headers: { "rack.session" => { user_id: user.id, oauth_access_token: "token" } }

    expect(response.body).to include("ツイートする")
  end

  it "写真をアップロードできる" do
    user = User.create!(email: "owner@example.com", password: "password123")
    post session_path, params: { email: "owner@example.com", password: "password123" }

    with_uploaded_image do |uploaded|
      post photos_path, params: { photo: { title: "新しい写真", image: uploaded } }
    end

    expect(response).to redirect_to(photos_path)
    expect(Photo.count).to eq(1)
    photo = Photo.last
    expect(photo.title).to eq("新しい写真")
    expect(photo.user).to eq(user)
    expect(photo.image).to be_attached
  end

  it "タイトル未入力はエラーになる" do
    User.create!(email: "owner@example.com", password: "password123")
    post session_path, params: { email: "owner@example.com", password: "password123" }

    with_uploaded_image do |uploaded|
      post photos_path, params: { photo: { title: "", image: uploaded } }
    end

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("タイトルを入力してください")
    expect(Photo.count).to eq(0)
  end

  it "画像未入力はエラーになる" do
    User.create!(email: "owner@example.com", password: "password123")
    post session_path, params: { email: "owner@example.com", password: "password123" }

    post photos_path, params: { photo: { title: "新しい写真" } }

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("画像を入力してください")
    expect(Photo.count).to eq(0)
  end

  it "タイトルが30文字を超えるとエラーになる" do
    User.create!(email: "owner@example.com", password: "password123")
    post session_path, params: { email: "owner@example.com", password: "password123" }

    with_uploaded_image do |uploaded|
      post photos_path, params: { photo: { title: "a" * 31, image: uploaded } }
    end

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("タイトルは30文字以内で入力してください")
    expect(Photo.count).to eq(0)
  end
end
