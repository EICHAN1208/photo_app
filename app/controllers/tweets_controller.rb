class TweetsController < ApplicationController
  before_action :require_login

  def create
    return redirect_to(photos_path) if oauth_access_token.blank?

    photo = current_user.photos.find(params[:photo_id])
    TweetClient.create!(
      access_token: oauth_access_token,
      text: photo.title,
      url: rails_blob_url(photo.image, host: request.base_url)
    )
    redirect_to photos_path
  end
end
