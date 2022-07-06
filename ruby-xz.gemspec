# -*- mode: ruby -*-
# frozen_string_literal: true

# Basic liblzma-bindings for Ruby.
#
# Copyright © 2011-2022 Alex Gittemeier et al.
#
# See AUTHORS for the full list of contributors.
#
# Permission is hereby granted, free of charge, to any person obtaining a
# copy of this software and associated documentation files (the ‘Software’),
# to deal in the Software without restriction, including without limitation
# the rights to use, copy, modify, merge, publish, distribute, sublicense,
# and/or sell copies of the Software, and to permit persons to whom the Software
# is furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED ‘AS IS’, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
# THE SOFTWARE.

require_relative 'lib/xz/version'

GEMSPEC = Gem::Specification.new do |spec|
  spec.name        = 'ruby-xz'
  spec.version     = XZ::VERSION
  spec.summary     = 'XZ compression via liblzma for Ruby, using fiddle.'
  spec.description = <<~DESCRIPTION
    These are simple Ruby bindings for the liblzma library
    (http://tukaani.org/xz/), which is best known for the
    extreme compression ratio its native XZ format achieves.
    Since fiddle is used to implement the bindings, no compilation
    is needed.
  DESCRIPTION
  spec.authors     = ['Alex Gittemeier', 'Marvin Gülker']
  spec.email       = 'me@a.lexg.dev'
  spec.license     = 'MIT'

  spec.metadata['homepage_uri']          = 'https://github.com/win93/ruby-xz'
  spec.metadata['source_code_uri']       = 'https://github.com/win93/ruby-xz/tree/stable'
  spec.metadata['documentation_uri']     = 'https://www.rubydoc.info/gems/ruby-xz'
  spec.metadata['bug_tracker_uri']       = 'https://github.com/win93/ruby-xz/issues'
  spec.metadata['changelog_uri']         = 'https://github.com/win93/ruby-xz/blob/stable/HISTORY.rdoc'
  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.homepage = spec.metadata['homepage_uri']

  spec.files = Dir['lib/**/*.rb'] + %w[README.md HISTORY.rdoc LICENSE AUTHORS]

  spec.extra_rdoc_files.concat %w[README.md HISTORY.rdoc LICENSE AUTHORS]
  spec.rdoc_options << '-t' << 'ruby-xz RDocs' << '-m' << 'README.md'

  spec.required_ruby_version = '>= 2.3.0'
  spec.platform              = Gem::Platform::RUBY
  spec.post_install_message  = 'Version 1.0.0 of ruby-xz breaks the API. Read HISTORY.rdoc and adapt your code to the new API.'

  spec.add_development_dependency 'minitar', '~> 0.6'
  spec.add_development_dependency 'rake', '~> 13.0'
  spec.add_development_dependency 'rspec', '~> 3.11'
  spec.add_development_dependency 'rubocop', '~> 1.31'
  spec.add_development_dependency 'rubocop-rake', '~> 0.6.0'
  spec.add_development_dependency 'rubocop-rspec', '~> 2.12'
  spec.add_development_dependency 'simplecov', '~> 0.21.2'
end
