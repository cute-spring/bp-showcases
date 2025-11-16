require 'sinatra'
require 'json'
require 'time'

set :port, ENV['PORT'] || 4567

before do
  content_type 'application/json'
end

get '/' do
  {
    message: 'Hello from Ruby Buildpack Demo!',
    language: 'Ruby',
    runtime: 'Ruby',
    version: RUBY_VERSION,
    timestamp: Time.now.iso8601
  }.to_json
end

get '/health' do
  {
    status: 'healthy',
    platform: RUBY_PLATFORM,
    engine: RUBY_ENGINE
  }.to_json
end

# 启动信息
puts "Ruby server running on port #{settings.port}"
puts "Buildpack detection: ✅ Ruby detected"
puts "Dependencies installed: ✅ Bundler gems"