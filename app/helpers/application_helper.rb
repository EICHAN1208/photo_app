module ApplicationHelper
  def oauth_authorize_url
    base_url = "http://unifa-recruit-my-tweet-app.ap-northeast-1.elasticbeanstalk.com/oauth/authorize"
    query = {
      client_id: "uMhnGczNXsaJDVCTCV3r19CcCokdzmrk2IgmLYiVLPs",
      response_type: "code",
      redirect_uri: "http://localhost:3000/oauth/callback",
      scope: "write_tweet"
    }

    "#{base_url}?#{query.to_query}"
  end
end
