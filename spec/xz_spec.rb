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
require 'tempfile'

RSpec.describe XZ do
  let(:test_xz) do
    "\xFD7zXZ\x00\x00\x04\xE6\xD6\xB4F\x02\x00!\x01" \
      "\x16\x00\x00\x00t/\xE5\xA3\xE0\x00\x13\x00\x10]\x00\x18" \
      "\fB\x92jg\xBC\x0E\xD132a\xD6|\x00\x00\x00" \
      "\x0F:\xFE\xFB\"1\xB8\xB6\x00\x01,\x14\xF8\nm\x03" \
      "\x1F\xB6\xF3}\x01\x00\x00\x00\x00\x04YZ"
  end

  describe 'self.decompress' do
    it 'decompresses an XZ archive' do
      expect(XZ.decompress(test_xz)).to eq('01234567890123456789')
    end

    it 'decompresses to Encoding.default_external by default' do
      expect(XZ.decompress(test_xz).encoding).to eq(Encoding.default_external)
    end

    it 'encodes the data with ISO-8859-1 when specified via `external_encoding:`' do
      str = XZ.decompress(test_xz, external_encoding: 'ISO-8859-1')
      expect(str.encoding).to eq(Encoding::ISO_8859_1)
    end

    it 'transcodes the data when internal and external encodings are both specified' do
      str = XZ.decompress(test_xz, external_encoding: 'ISO-8859-1', internal_encoding: 'UTF-16LE')
      expect(str.encoding).to eq(Encoding::UTF_16LE)
    end

    it 'requires an external encoding if transcoding is requested (i.e. by specifying `internal_encoding:`)' do
      expect { XZ.decompress(test_xz, internal_encoding: 'UTF-8') }.to raise_error(ArgumentError)
    end

    it 'raises XZ::LZMAError when provided invalid input' do
      corrupt_xz = test_xz.dup
      corrupt_xz[20] = "\x13"
      expect { XZ.decompress(corrupt_xz) }.to raise_error(XZ::LZMAError)
    end
  end


  describe 'self.compress' do
    it 'compresses a string into an XZ archive that can be read by the system `xzcat`' do
      str = '01234567890123456789'
      tmp = XZ.compress(str)
      expect(tmp[0, 5].bytes.to_a).to eq("\xFD7zXZ".bytes.to_a)

      IO.popen('xzcat', 'w+') do |io|
        io.write(tmp)
        io.close_write
        expect(io.read).to eq(str)
      end
      expect($CHILD_STATUS).to be_success # TODO: in ruby 2.5+, we can test Process.last_status instead
    end

    it 'accepts compression levels 0 upto 9, with and without extreme option' do
      str = 'Once upon a time, there was...'

      0.upto(9) do |i|
        [true, false].each do |extreme|
          compressed = XZ.compress(str, level: i, extreme: extreme)
          expect(XZ.decompress(compressed)).to eq(str)
        end
      end
    end

    it 'refuses compression levels larger than 9' do
      expect { XZ.compress('foo', level: 10) }.to raise_error(ArgumentError)
      expect { XZ.compress('foo', level: 15) }.to raise_error(ArgumentError)
    end

    it 'produces output that round-trips via self.decompress' do
      str = 'Once upon a time, there was...'
      expect(XZ.decompress(XZ.compress(str))).to eq(str)
    end
  end

  describe 'self.compress_file' do
    it 'saves a compressed version of one file to a different file' do
      Tempfile.open('in') do |in_file|
        in_file.write('01234567890123456789')
        in_file.close

        Tempfile.open('out') do |out_file|
          out_file.close

          XZ.compress_file(in_file.path, out_file.path)

          out_file.open
          expect(out_file.read[0, 5].bytes.to_a).to eq("\xFD7zXZ".bytes.to_a)
        end
      end
    end
  end

  describe 'self.decompress_file' do
    it 'saves a decompressed version of an .xz file to a different file' do
      Tempfile.open('in') do |in_file|
        in_file.write(test_xz)
        in_file.close

        Tempfile.open('out') do |out_file|
          out_file.close

          XZ.decompress_file(in_file.path, out_file.path)

          out_file.open
          expect(out_file.read).to eq('01234567890123456789')
        end
      end
    end
  end
end
