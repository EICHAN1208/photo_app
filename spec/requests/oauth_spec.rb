RSpec.describe "Oauth", type: :request do
  it "認可コードからアクセストークンを取得してセッションに保存する" do
    allow(OauthTokenClient).to receive(:fetch).with("auth-code").and_return("access-token")

    get oauth_callback_path, params: { code: "auth-code" }

    expect(response).to redirect_to(photos_path)
    expect(request.session[:oauth_access_token]).to eq("access-token")
  end
end
