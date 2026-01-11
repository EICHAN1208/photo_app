RSpec.describe "Sessions", type: :request do
  let!(:user) { User.create!(email: "test@example.com", password: "password123") }

  describe "GET /" do
    it "ログイン画面を表示する" do
      get root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("ログイン")
    end
  end

  describe "POST /session" do
    it "メール未入力でエラーになる" do
      post session_path, params: { email: "", password: "password123" }
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("メールアドレスを入力してください。")
    end

    it "パスワード未入力でエラーになる" do
      post session_path, params: { email: "test@example.com", password: "" }
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("パスワードを入力してください。")
    end

    it "不正な認証情報でエラーになる" do
      post session_path, params: { email: "test@example.com", password: "wrong" }
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("メールアドレスまたはパスワードが正しくありません。")
    end

    it "メールの大文字小文字を区別せずログインできる" do
      post session_path, params: { email: "TEST@EXAMPLE.COM", password: "password123" }
      expect(response).to redirect_to(photos_path)
    end
  end
end
