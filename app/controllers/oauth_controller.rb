class OauthController < ApplicationController
  def callback
    access_token = OauthTokenClient.fetch(params[:code].to_s)
    session[:oauth_access_token] = access_token if access_token.present?
    redirect_to photos_path
  end
end
