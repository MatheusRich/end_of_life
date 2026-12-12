# frozen_string_literal: true

module EndOfLife
  module Helpers; end

  class CLI
    module Command; end
  end
end

require_relative "end_of_life/version"
require_relative "end_of_life/product"
require_relative "end_of_life/product/registry"
require_relative "end_of_life/helpers/terminal"
require_relative "end_of_life/version_detectors"
require_relative "end_of_life/version_detector"
require_relative "end_of_life/version_detectors/ruby"
require_relative "end_of_life/version_detectors/rails"
require_relative "end_of_life/version_detectors/nodejs"
require_relative "end_of_life/version_detectors/python"
require_relative "end_of_life/api"
require_relative "end_of_life/helpers/text"
require_relative "end_of_life/helpers/time"
require_relative "end_of_life/check"
require_relative "end_of_life/cli/command/registry"
require_relative "end_of_life/cli"
require_relative "end_of_life/github"
require_relative "end_of_life/in_memory_file"
require_relative "end_of_life/repository"
require_relative "end_of_life/result"
require_relative "end_of_life/scanner"
require_relative "end_of_life/schedule"
require_relative "end_of_life/helpers/silent_bundler"
require_relative "end_of_life/parsers/gemfile"
require_relative "end_of_life/parsers/gemfile_lock"
require_relative "end_of_life/parsers/mise_toml"
require_relative "end_of_life/parsers/ruby_version"
require_relative "end_of_life/parsers/tool_versions"
require_relative "end_of_life/product/release"
require_relative "end_of_life/repository/fetcher"
require_relative "end_of_life/repository/search"
require_relative "end_of_life/scanner/report"
require_relative "end_of_life/table"
require_relative "end_of_life/repository/search/query"

module EndOfLife
  extend Product::Registry
  extend Helpers::Terminal

  scans_for :ruby
  scans_for :rails
  scans_for :nodejs, label: "Node.js", aliases: [:node]
  scans_for :python
end
