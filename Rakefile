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


require 'bundler/setup'
require 'rdoc/task'
require 'bundler/gem_tasks'
require 'rspec/core/rake_task'

# Documentation
Rake::RDocTask.new do |rd|
  rd.rdoc_files.include('lib/**/*.rb', '*.md', '**/*.rdoc', 'LICENSE', 'AUTHORS')
  rd.title = 'ruby-xz RDocs'
  rd.main = 'README.md'
  rd.rdoc_dir = 'doc'
end

# Testing
RSpec::Core::RakeTask.new(:spec) do |task|
  task.verbose = false
end

task default: [:spec]
