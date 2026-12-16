#!/usr/bin/env ruby
# frozen_string_literal: true

require "pathname"

ROOT = Pathname.new(__dir__).expand_path
WEB_ROOT = ROOT.join("dist", "html")
PORT = ENV.fetch("PORT", "3201").to_i
HOST = ENV.fetch("HOST", "127.0.0.1")

abort "No built site at #{WEB_ROOT.relative_path_from(ROOT)}. Run: ruby build.rb" unless WEB_ROOT.directory?

begin
  require "webrick"
rescue LoadError
  abort "Missing gem 'webrick'. Install with: gem install --user-install webrick"
end

server = WEBrick::HTTPServer.new(
  Port: PORT,
  BindAddress: HOST,
  DocumentRoot: WEB_ROOT.to_s,
  DirectoryIndex: ["index.html"],
  DoNotReverseLookup: true,
  AccessLog: [[$stdout, WEBrick::AccessLog::COMMON_LOG_FORMAT]],
  Logger: WEBrick::Log.new($stderr, WEBrick::Log::INFO)
)

%w[INT TERM].each { |signal| trap(signal) { server.shutdown } }

puts "Serving #{WEB_ROOT.relative_path_from(ROOT)} at http://#{HOST}:#{PORT}"
server.start
