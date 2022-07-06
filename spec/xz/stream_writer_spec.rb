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

# For this test-case, please note that we do not check whether the compressed
# string is bit-perfect equal to a fixed string, because different compression
# options and different versions of liblzma can influence the result. Hence, we
# only test whether the decompressing again with XZ.decompress produces the
# original string.
RSpec.describe XZ::StreamWriter do
  it 'allows client code to write to a compressed stream that ultimately writes to a file' do
    text   = File.read(TestData::PLAINTEXT_FILENAME)
    text1  = text[0...10]
    text2  = text[10..-1]

    File.open(TestData::LIVE_TEST_FILENAME, 'wb') do |file|
      writer = XZ::StreamWriter.new(file)

      expect(writer.write(text1)).to eq(text1.bytes.count)
      expect(writer.write(text2)).to eq(text2.bytes.count)
      writer.close

      expect(File.stat(TestData::LIVE_TEST_FILENAME).size).to be < text.bytesize
      expect(writer).to be_finished
      expect(writer).to be_closed
      expect { writer.write('foo') }.to raise_error(IOError)
    end

    expect(XZ.decompress(File.binread(TestData::LIVE_TEST_FILENAME))).to eq(text)
  end

  describe '.close' do
    # TODO: should move to description of .finish
    it 'does not close the underlying file when .finish is called' do
      File.open(TestData::LIVE_TEST_FILENAME, 'wb') do |file|
        w = XZ::StreamWriter.new(file)
        w.write('Foo')
        w.finish
        expect(file).not_to be_closed
      end
    end

    it 'finishes the stream and closes the underlying file when .close is called' do
      File.open(TestData::LIVE_TEST_FILENAME, 'wb') do |file|
        w = XZ::StreamWriter.new(file)
        w.write('Foo')
        w.close
        expect(w).to be_finished
        expect(file).to be_closed
      end
    end

    it 'finishes the stream and closes the underlying file at the end of the block (in block form)' do
      # XXX: surprising API: I would have expected the method to passthru the block value
      writer = XZ::StreamWriter.open(TestData::LIVE_TEST_FILENAME) {|w| w.write('Foo') }
      expect(writer).to be_finished
      expect(writer.instance_variable_get(:@delegate_io)).to be_closed
    end

    it 'finishes the streamand closes the underlying file' do
      writer = XZ::StreamWriter.new(File.open(TestData::LIVE_TEST_FILENAME, 'wb'))
      writer.write('Foo')
      writer.close
      expect(writer).to be_finished
      expect(writer.instance_variable_get(:@delegate_io)).to be_closed
    end

    it 'is okay to close more than once (open in block form)' do
      # Test double closing (this should not raise)
      XZ::StreamWriter.open(TestData::LIVE_TEST_FILENAME) do |w|
        w.write('Foo')
        w.close
      end
    end
  end

  describe '.finish' do
    it 'returns the underlying file' do
      File.open(TestData::LIVE_TEST_FILENAME, 'wb') do |file|
        w = XZ::StreamWriter.new(file)
        w.write('Foo')

        expect(w.finish).to eq(file)
        expect(file).not_to be_closed # TODO: (remove) this is already asserted elsewhere
      end
    end

    it 'returns the underlying opened file (with block)' do
      file = nil
      XZ::StreamWriter.open(TestData::LIVE_TEST_FILENAME) do |w|
        w.write('Foo')
        file = w.finish
      end
      expect(file).to be_kind_of(File) # Return value of #finish
      expect(file).not_to be_closed # XXX: surprising API
      file.close # cleanup
    end

    it 'returns the underlying opened file' do
      writer = XZ::StreamWriter.open(TestData::LIVE_TEST_FILENAME)
      writer.write('Foo')
      file = writer.finish
      expect(file).to be_kind_of(File)
      expect(file).not_to be_closed
      file.close # cleanup
    end
  end

  it 'produces a .xz file that round-trips with XZ.decompress' do
    text = File.read(TestData::PLAINTEXT_FILENAME)

    XZ::StreamWriter.open(TestData::LIVE_TEST_FILENAME) do |file|
      file.write(text)
    end

    expect(XZ.decompress(File.binread(TestData::LIVE_TEST_FILENAME))).to eq(text)
  end
end
