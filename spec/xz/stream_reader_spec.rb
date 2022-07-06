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

RSpec.describe XZ::StreamReader do
  it 'allows client code to read to a compressed stream originating from a file' do
    File.open(TestData::PLAINTEXT_XZ_FILENAME) do |file|
      reader = XZ::StreamReader.new(file)

      expect(reader.read(11)).to eq('Lorem ipsum')
      expect(reader.read(15)).to eq(' dolor sit amet')

      rest = reader.read
      expect(rest[-28..-1]).to eq("Lorem ipsum dolor sit amet.\n")
      expect(reader.read).to eq('') # We’re at EOF
      expect(reader).to be_eof

      reader.close
    end
  end

  describe '.close' do
    it 'closes the underlying file' do
      File.open(TestData::PLAINTEXT_XZ_FILENAME, 'rb') do |file|
        reader = XZ::StreamReader.new(file)
        reader.read
        reader.close
        expect(file).to be_closed
      end
    end

    # TODO: should move to description of .finish
    it 'does not close the underlying file when .finish is called' do
      File.open(TestData::PLAINTEXT_XZ_FILENAME, 'rb') do |file|
        reader = XZ::StreamReader.new(file)
        reader.read
        reader.finish
        expect(file).not_to be_closed
      end
    end

    it 'finishes the stream and closes the underlying file at the end of the block (in block form)' do
      # XXX: surprising API: I would have expected the method to passthru the block value
      reader = XZ::StreamReader.open(TestData::PLAINTEXT_XZ_FILENAME, &:read)
      expect(reader).to be_finished
      expect(reader.instance_variable_get(:@delegate_io)).to be_closed
    end


    it 'closes the underlying file' do
      reader = XZ::StreamReader.open(TestData::PLAINTEXT_XZ_FILENAME)
      reader.read
      reader.close
      expect(reader.instance_variable_get(:@delegate_io)).to be_closed
    end


    # TODO: should move to description of .finish
    it 'does not close the underlying file when .finish is called (when using open)' do
      reader = XZ::StreamReader.open(TestData::PLAINTEXT_XZ_FILENAME)
      reader.read
      reader.finish
      expect(reader.instance_variable_get(:@delegate_io)).not_to be_closed
    end

    it 'does not close the underlying file when .rewind is called' do
      File.open(TestData::PLAINTEXT_XZ_FILENAME, 'rb') do |file|
        r = XZ::StreamReader.new(file)
        r.read(10)
        r.rewind
        expect(file).not_to be_closed
      end
    end

    it 'does not close the underlying file when .rewind is called (when using open)' do
      XZ::StreamReader.open(TestData::PLAINTEXT_XZ_FILENAME) do |r|
        r.read(10)
        r.rewind
        expect(r.instance_variable_get(:@delegate_io)).not_to be_closed
      end
    end

    it 'is okay to close more than once (open in block form)' do
      XZ::StreamReader.open(TestData::PLAINTEXT_XZ_FILENAME, &:close)
    end
  end

  describe '.finish' do
    it 'finishes the stream but does not close the underlying file' do
      File.open(TestData::PLAINTEXT_XZ_FILENAME, 'rb') do |file|
        r = XZ::StreamReader.new(file)
        r.read
        expect(r.finish).to eq(file)

        expect(r).to be_finished
        expect(file).not_to be_closed
      end
    end

    it 'returns the underlying opened file (with block)' do
      file = nil
      XZ::StreamReader.open(TestData::PLAINTEXT_XZ_FILENAME) do |r|
        r.read
        file = r.finish
      end
      expect(file).to be_kind_of(File) # Return value of #finish
      expect(file).not_to be_closed # XXX: surprising API
      file.close # cleanup
    end

    it 'returns the underlying opened file' do
      reader = XZ::StreamReader.open(TestData::PLAINTEXT_XZ_FILENAME)
      reader.read
      file = reader.finish
      expect(file).to be_kind_of(File)
      expect(file).not_to be_closed
      file.close # cleanup
    end
  end

  describe '.open' do
    it 'opens a filename and yields a stream containing the uncompressed contents' do
      XZ::StreamReader.open(TestData::PLAINTEXT_XZ_FILENAME) do |reader|
        expect(reader.read).to eq(File.read(TestData::PLAINTEXT_FILENAME))
      end
    end

    # TODO: this should be moved to description of .new
    it 'creates a stream containing the uncompressed contents that reads the given file object' do
      File.open(TestData::PLAINTEXT_XZ_FILENAME, 'rb') do |file|
        reader = XZ::StreamReader.new(file)
        expect(reader.read).to eq(File.read(TestData::PLAINTEXT_FILENAME))
        reader.close
      end
    end
  end

  describe '.pos' do
    it 'returns the offset within the uncompressed data (not the compressed data)' do
      text = File.read(TestData::PLAINTEXT_FILENAME)
      XZ::StreamReader.open(TestData::PLAINTEXT_XZ_FILENAME) do |reader|
        reader.read
        expect(reader.pos).to eq(text.bytes.count)
      end
    end
  end

  describe '.rewind' do
    it 'rewinds to the beginning of the stream' do
      File.open(TestData::PLAINTEXT_XZ_FILENAME, 'rb') do |file|
        reader = XZ::StreamReader.new(file)
        text = reader.read(10)
        reader.rewind
        expect(reader.read(10)).to eq(text)
      end
    end

    it 'rewinds to the beginning of the stream (when opening with block)' do
      XZ::StreamReader.open(TestData::PLAINTEXT_XZ_FILENAME) do |reader|
        text = reader.read(10)
        reader.rewind
        expect(reader.read(10)).to eq(text)
      end
    end
  end

  it 'handles default encodings correctly' do
    enc1 = Encoding.default_external
    enc2 = Encoding.default_internal
    verb = $VERBOSE
    $VERBOSE = nil # Disable warnings, because setting
    # Encoding.default_{internal,external} generates a
    # warning. However, setting these is required to test
    # if they're properly honoured by ruby-xz.
    begin
      Encoding.default_external = Encoding::ISO_8859_1

      # Forced binary read must always yield BINARY
      XZ::StreamReader.open(TestData::ISO88591_XZ_FILENAME) do |reader|
        str = reader.read(255)
        expect(str.encoding).to eq(Encoding::BINARY)
      end

      # Now the external encoding needs to be detected
      XZ::StreamReader.open(TestData::ISO88591_XZ_FILENAME) do |reader|
        str = reader.read
        expect(str.encoding).to eq(Encoding::ISO_8859_1)
        expect(str).to be_valid_encoding
      end

      # Request transcode
      XZ::StreamReader.open(TestData::ISO88591_XZ_FILENAME, external_encoding: 'ISO-8859-1',
        internal_encoding: 'UTF-8') do |reader|
        str = reader.read
        expect(str.encoding).to eq(Encoding::UTF_8)
        expect(str).to be_valid_encoding
      end

      # Request transcode via default internal encoding
      Encoding.default_internal = Encoding::UTF_8
      XZ::StreamReader.open(TestData::ISO88591_XZ_FILENAME) do |reader|
        str = reader.read
        expect(str.encoding).to eq(Encoding::UTF_8)
        expect(str).to be_valid_encoding
      end

      # Ensure getc does what it should when asked for multibyte chars
      XZ::StreamReader.open(TestData::ISO88591_XZ_FILENAME) do |reader|
        expect(reader.getc).to eq('B')
        expect(reader.getc).to eq('ä')
        expect(reader.getc).to eq('r')
      end
    ensure
      # Reset to normal for further tests
      Encoding.default_external = enc1
      Encoding.default_internal = enc2
      $VERBOSE = verb
    end
  end

  describe '.set_encoding' do
    specify do
      reader = XZ::StreamReader.open(TestData::ISO88591_XZ_FILENAME)

      reader.set_encoding('UTF-8')
      expect(reader.external_encoding).to eq(Encoding::UTF_8)
      expect(reader.internal_encoding).to be_nil

      reader.set_encoding('ISO-8859-1:UTF-8')
      expect(reader.external_encoding).to eq(Encoding::ISO_8859_1)
      expect(reader.internal_encoding).to eq(Encoding::UTF_8)

      reader.set_encoding(Encoding::UTF_8)
      expect(reader.external_encoding).to eq(Encoding::UTF_8)
      expect(reader.internal_encoding).to be_nil

      reader.set_encoding(Encoding::UTF_8, Encoding::ISO_8859_1)
      expect(reader.external_encoding).to eq(Encoding::UTF_8)
      expect(reader.internal_encoding).to eq(Encoding::ISO_8859_1)

      # TODO: Consider specifying kwargs for this method (and writing tests to prove compatibility)
      reader.set_encoding('ISO-8859-1', invalid: :replace, replace: '?')
      expect(reader.external_encoding).to eq(Encoding::ISO_8859_1)
      expect(reader.internal_encoding).to be_nil

      reader.set_encoding('ISO-8859-1', 'UTF-8', invalid: :replace, replace: '?')
      expect(reader.external_encoding).to eq(Encoding::ISO_8859_1)
      expect(reader.internal_encoding).to eq(Encoding::UTF_8)

      reader.set_encoding('ISO-8859-1:UTF-8', invalid: :replace, replace: '?')
      expect(reader.external_encoding).to eq(Encoding::ISO_8859_1)
      expect(reader.internal_encoding).to eq(Encoding::UTF_8)
    end
  end
end
