class SessionsController < ApplicationController
  def new
    @email = params[:email].to_s
  end

  def create
    email = params[:email].to_s.strip
    password = params[:password].to_s

    @errors = []
    @errors << "メールアドレスを入力してください。" if email.empty?
    @errors << "パスワードを入力してください。" if password.empty?

    if @errors.any?
      @email = email
      render :new, status: :unprocessable_content
      return
    end

    user = User.find_by("lower(email) = ?", email.downcase)
    if user&.authenticate(password)
      session[:user_id] = user.id
      redirect_to photos_path
    else
      @errors << "メールアドレスまたはパスワードが正しくありません。"
      @email = email
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    reset_session
    redirect_to new_session_path
  end
end
