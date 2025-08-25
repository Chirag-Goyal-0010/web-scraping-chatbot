require 'rails_helper'

RSpec.describe SimilaritySearchService do
  describe '.call' do
    let(:embedding_dim) { 1536 }
    let(:query_embedding) { Array.new(embedding_dim) { rand(-1.0..1.0) } }

    before do
      @website = Website.create!(url: 'http://example.com', scraped_at: Time.now)
    end

    def insert_document(content, embedding)
      embedding_str = '[' + embedding.join(',') + ']'
      Document.connection.execute(
        "INSERT INTO documents (website_id, content, embedding, created_at, updated_at)
         VALUES (#{@website.id}, #{ActiveRecord::Base.connection.quote(content)}, '#{embedding_str}', NOW(), NOW())"
      )
    end

    it 'returns the top 5 most similar documents, in similarity order' do
      # Insert 6, one exactly matching the query, others random
      insert_document('Perfect match', query_embedding)
      5.times { |i| insert_document("Doc#{i}", Array.new(embedding_dim) { rand(-1.0..1.0) }) }

      results = described_class.call(query_embedding)
      expect(results.size).to eq(5)
      expect(results.first.content).to eq('Perfect match') # Closest must be first
    end

    it 'returns all documents if fewer than 5 exist' do
      3.times { |i| insert_document("Doc#{i}", Array.new(embedding_dim) { rand(-1.0..1.0) }) }
      results = described_class.call(query_embedding)
      expect(results.size).to eq(3)
    end

    it 'returns empty array when no documents exist' do
      results = described_class.call(query_embedding)
      expect(results).to eq([])
    end

    it 'raises ArgumentError for non-Array input' do
      expect { described_class.call("not an array") }.to raise_error(ArgumentError)
      expect { described_class.call(nil) }.to raise_error(ArgumentError)
    end

    it 'raises ArgumentError for array with wrong size' do
      expect { described_class.call([ 0.2, 0.1 ]) }.to raise_error(ArgumentError)
    end

    it 'handles zero/one and negative value edge embeddings' do
      insert_document('zeros', Array.new(embedding_dim, 0.0))
      insert_document('ones', Array.new(embedding_dim, 1.0))
      insert_document('negs', Array.new(embedding_dim, -1.0))
      # Just test for successful execution, not order here
      expect { described_class.call(query_embedding) }.not_to raise_error
    end

    it 'properly escapes and does not allow SQL injection' do
      # Embedding malicious string should not break SQL!
      expect {
        described_class.call([ 1 ] * (embedding_dim - 1) + [ "1); DROP TABLE documents; --" ])
      }.to raise_error(ArgumentError) # since length is off anyway, but also testing sanity
    end

    it 'correctly ranks a nearly-matching embedding as second' do
  insert_document('Perfect match', query_embedding)
  near_match = query_embedding.dup
  near_match[0] += 0.01
  insert_document('Almost match', near_match)
  4.times { |i| insert_document("Doc#{i}", Array.new(embedding_dim) { rand(-1.0..1.0) }) }

  results = described_class.call(query_embedding)
  expect(results[0].content).to eq('Perfect match')
  expect(results[1].content).to eq('Almost match')
end
  end
end
