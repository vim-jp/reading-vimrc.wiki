#!/usr/bin/env ruby
# -*- coding: utf-8 -*-
#
# USAGE:
# - Just remove read vimrc
#     ruby update_wiki.rb
# - Add vimrc request
#     ruby update_wiki.rb https://github.com/haya14busa/dotfiles/blob/master/.vimrc
#

require 'net/http'
require 'uri'
require 'open-uri'
require 'yaml'

def add_request(urls)
  # Add request
  request_vimrcs = urls.map {|url|
    url_path_split = url.split('/')
    raw_url = (url_path_split[0..1] +
              ['raw.githubusercontent.com'] +
              url_path_split[3..4] +
              url_path_split[6..-1]
              ).join('/')
    {
      url: url,
      author_name: url_path_split[3],
      author_url: url_path_split[0..3].join('/'),
      raw_url: raw_url,
      length: Net::HTTP.get(URI.parse(raw_url)).split("\n").length,
    }
  }
  requester_name = `git config --get github.user`.chomp

  update_request do |lines|
    index = lines.find_index {|line| line =~ /^\.\.\./ }
    [
      lines[0...index],
      request_vimrcs.map {|vimrc|
        "#{vimrc[:author_name]} | #{vimrc[:length]} | #{requester_name} | | [リンク](#{vimrc[:url]})"
      },
      lines[index..-1],
    ].flatten(1)
  end
end

def remove_last
  uri = URI.parse('https://raw.githubusercontent.com/vim-jp/reading-vimrc/gh-pages/_data/archives.yml')
  result = YAML.load(open(uri).read)
  auther_names = result.map {|entry| entry['author']['name'] }.join('|')

  update_request do |lines|
    lines.reject {|line| line =~ /^(?:#{auther_names})\s+\|/ }
  end
end

def update_request(&block)
  # Target File
  request_file = File::expand_path("#{File::dirname(__FILE__)}/Request.md")

  IO.write(request_file, block.call(IO.readlines(request_file).map(&:chomp)).map {|l| "#{l}\r\n"}.join())
end

if ARGV.empty?
  remove_last
else
  add_request(ARGV)
end

# Finally
puts 'Successfully updating Request.md'
puts 'Make sure the update is correct with git diff or whatever :)'
