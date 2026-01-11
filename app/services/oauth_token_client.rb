require "json"
require "net/http"

class OauthTokenClient
  TOKEN_URL = "http://unifa-recruit-my-tweet-app.ap-northeast-1.elasticbeanstalk.com/oauth/token".freeze
  CLIENT_ID = "uMhnGczNXsaJDVCTCV3r19CcCokdzmrk2IgmLYiVLPs".freeze
  CLIENT_SECRET = "XTu4MirYaM7kaV67bPx3GbQupNn9XaaQjB1ntr1nlc4".freeze
  REDIRECT_URI = "http://localhost:3000/oauth/callback".freeze
  GRANT_TYPE = "authorization_code".freeze

  def self.fetch(code)
    return nil if code.blank?

    uri = URI(TOKEN_URL)
    response = Net::HTTP.post_form(
      uri,
      {
        code: code,
        client_id: CLIENT_ID,
        client_secret: CLIENT_SECRET,
        redirect_uri: REDIRECT_URI,
        grant_type: GRANT_TYPE
      }
    )

    return nil unless response.is_a?(Net::HTTPSuccess)

    body = JSON.parse(response.body)
    body["access_token"]
  rescue JSON::ParserError, Errno::ECONNREFUSED, SocketError
    nil
  end
end
