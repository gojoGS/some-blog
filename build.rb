#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"
require "pathname"

ROOT = Pathname.new(__dir__).expand_path
CONTENT_DIR = ROOT.join("content")
TEMPLATES_DIR = ROOT.join("templates")
OUTPUT_DIR = ROOT.join("dist", "html")

ASSET_FILES = %w[style.css favicon.ico manifest.webmanifest service-worker.js].freeze
ASSET_DIRS = %w[img vendor fonts].freeze

if ARGV.first == "clean"
  FileUtils.rm_rf(ROOT.join("dist").to_s)
  puts "Cleaned #{ROOT.join("dist").relative_path_from(ROOT)}"
  exit
end

unless ARGV.empty? || ARGV.first == "build"
  abort "Usage: ruby build.rb [build|clean]"
end

%w[asciidoctor tilt erb].each do |gem_name|
  begin
    require gem_name
  rescue LoadError
    abort "Missing gem '#{gem_name}'. Install with: gem install asciidoctor tilt erb"
  end
end

sources = Dir.glob(CONTENT_DIR.join("*.adoc").to_s).sort
abort "No .adoc files found in #{CONTENT_DIR}" if sources.empty?

FileUtils.rm_rf(OUTPUT_DIR.to_s)
FileUtils.mkdir_p(OUTPUT_DIR.to_s)

sources.each do |source|
  Asciidoctor.convert_file source,
    backend: "html",
    safe: :unsafe,
    to_dir: OUTPUT_DIR.to_s,
    mkdirs: true,
    template_dirs: [TEMPLATES_DIR.to_s],
    base_dir: CONTENT_DIR.to_s
end

ASSET_FILES.each do |name|
  source = ROOT.join(name)
  abort "Missing asset: #{source}" unless source.file?
  FileUtils.cp(source.to_s, OUTPUT_DIR.join(name).to_s)
end

ASSET_DIRS.each do |name|
  source = ROOT.join(name)
  abort "Missing asset directory: #{source}" unless source.directory?
  FileUtils.cp_r(source.to_s, OUTPUT_DIR.join(name).to_s)
end

puts "Built #{sources.length} page(s) into #{OUTPUT_DIR.relative_path_from(ROOT)}"
