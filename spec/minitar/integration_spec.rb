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


require 'xz'
require 'English'
require 'minitar'
require 'pathname'

# Create XZ-compressed tarballs and unpack them with the system's
# tar(1) utility, and vice-versa. This ensures our library interacts
# with the environment as one expects it to.
RSpec.describe 'this gem' do
  it 'works with Minitar.pack' do
    filename = TestData::TEST_TARBALL_FILENAME
    content  = File.read(TestData::PLAINTEXT_FILENAME)

    XZ::StreamWriter.open(filename) do |txz|
      Dir.chdir(TestData::PARENT_DIRNAME) do # proper file path parts
        Minitar.pack('test-data/lorem_ipsum.txt', txz)
      end
    end

    Dir.mktmpdir('testtarball') do |dir|
      Dir.chdir(dir) do
        system("tar -xJf '#{filename}'")
        expect($CHILD_STATUS).to be_success # TODO: in ruby 2.7+, the line above can have `exception: true`
        expect(Pathname('test-data/lorem_ipsum.txt')).to exist
        expect(File.read('test-data/lorem_ipsum.txt')).to eq(content)
      end
    end
  end

  it 'works with Minitar.unpack' do
    filename = TestData::TEST_TARBALL_FILENAME
    content  = File.read(TestData::PLAINTEXT_FILENAME)

    Dir.chdir(TestData::PARENT_DIRNAME) do # proper file path parts
      system("tar -cJf '#{filename}' test-data/lorem_ipsum.txt")
      expect($CHILD_STATUS).to be_success # TODO: in ruby 2.7+, the line above can have `exception: true`
    end

    Dir.mktmpdir('testtarball') do |dir|
      Dir.chdir(dir) do
        XZ::StreamReader.open(filename) do |txz|
          Minitar.unpack(txz, '.')
        end

        expect(Pathname('test-data/lorem_ipsum.txt')).to exist
        expect(File.read('test-data/lorem_ipsum.txt')).to eq(content)
      end
    end
  end
end
