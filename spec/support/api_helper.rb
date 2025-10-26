# frozen_string_literal: true

module RequestAPI
  def body_json
    json = JSON.parse(response.body)
  rescue StandardError
    {}
  end

  def auth_header(user = nil, include_content_type: true)
    user ||= create(:user)
    auth = user.create_new_auth_token
    header = auth

    if include_content_type
      header = header.merge({ 'Content-Type' => 'application/json', 'Accept' => 'application/json' })
    end

    header
  end

  def unauthenticated_header(merge_with: {})
    default_header = { 'Content-Type' => 'application/json', 'Accept' => 'application/json' }
    default_header.merge(merge_with)
  end
end

RSpec.configure do |config|
  config.include(RequestAPI, type: :request)
end
