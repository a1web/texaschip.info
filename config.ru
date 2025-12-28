require "rubygems"
gem "sinatra", "~> 0.9"
require "app"

set :run, false
set :environment, :production
run Sinatra::Application