RSpec.describe User, type: :model do
  it "メールアドレスを小文字化して保存する" do
    user = User.create!(email: "TEST@EXAMPLE.COM", password: "password123")
    expect(user.email).to eq("test@example.com")
  end
end
