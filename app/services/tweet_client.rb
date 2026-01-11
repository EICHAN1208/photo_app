require "json"
require "net/http"

class TweetClient
  TWEET_URL = "http://unifa-recruit-my-tweet-app.ap-northeast-1.elasticbeanstalk.com/api/tweets".freeze

  def self.create!(access_token:, text:, url:)
    uri = URI(TWEET_URL)
    request = Net::HTTP::Post.new(uri)
    request["Content-Type"] = "application/json"
    request["Authorization"] = "Bearer #{access_token}"
    request.body = JSON.generate({ text: text, url: url })

    response = Net::HTTP.start(uri.hostname, uri.port) do |http|
      http.request(request)
    end

    response.is_a?(Net::HTTPCreated)
  rescue Errno::ECONNREFUSED, SocketError
    false
  end
end
