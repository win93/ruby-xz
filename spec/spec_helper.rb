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
require 'simplecov'

SimpleCov.start do
  enable_coverage :branch if respond_to?(:enable_coverage) # XXX: ruby 2.3 compatibility

  coverage_dir File.join(__dir__, 'coverage')
end

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true # default in RSpec 4
    expectations.syntax = :expect
  end
  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true # default in RSpec 4
  end
  config.shared_context_metadata_behavior = :apply_to_host_groups # default in Rspec 4

  # enable fit, fdescribe, fcontext
  config.filter_run_when_matching :focus

  # Enable flags like --only-failures and --next-failure
  # Should be enabled only if the entire suite takes too long
  # config.example_status_persistence_file_path = 'spec/.status'

  config.disable_monkey_patching!
  config.warnings = true

  # Print the 10 slowest examples and example groups at the
  # end of the spec run, to help surface which specs are running
  # particularly slow.
  # config.profile_examples = 3

  # Run specs in random order to surface order dependencies. If you find an
  # order dependency and want to debug it, you can fix the order by providing
  # the seed, which is printed after each run.
  #     --seed 1234
  config.order = :random
  Kernel.srand config.seed
end

module TestData
  PARENT_DIRNAME = File.expand_path('test-data/..', __dir__)
  PLAINTEXT_FILENAME = File.expand_path('test-data/lorem_ipsum.txt', __dir__)
  PLAINTEXT_XZ_FILENAME = File.expand_path('test-data/lorem_ipsum.txt.xz', __dir__)
  ISO88591_XZ_FILENAME = File.expand_path('test-data/iso88591.txt.xz', __dir__)
  LIVE_TEST_FILENAME = File.expand_path('test-data/lorem2.txt.xz', __dir__)
  TEST_TARBALL_FILENAME = File.expand_path('test-data/testtarball.tar.xz', __dir__)
end
