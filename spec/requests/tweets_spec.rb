RSpec.describe "Tweets", type: :request do
  def attach_image(record, name: "test.jpg")
    record.image.attach(
      io: StringIO.new("fake image"),
      filename: name,
      content_type: "image/jpeg"
    )
  end

  it "ツイート投稿後に写真一覧へリダイレクトする" do
    user = User.create!(email: "owner@example.com", password: "password123")
    photo = Photo.new(title: "ツイート対象", user: user)
    attach_image(photo, name: "tweet.jpg")
    photo.save!

    host! "localhost:3000"
    expected_url = Rails.application.routes.url_helpers.rails_blob_url(
      photo.image,
      host: "http://localhost:3000"
    )

    allow(TweetClient).to receive(:create!).with(
      access_token: "token",
      text: "ツイート対象",
      url: expected_url
    ).and_return(true)

    post tweets_path,
         params: { photo_id: photo.id },
         headers: { "rack.session" => { user_id: user.id, oauth_access_token: "token" } }

    expect(response).to redirect_to(photos_path)
  end
end
