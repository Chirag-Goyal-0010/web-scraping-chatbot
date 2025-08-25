require 'rails_helper'

describe EmbeddingService do
  let!(:website) { Website.create!(url: 'https://example.com', scraped_at: Time.now) }

  it 'populates the embedding column after calling service' do
    doc = Document.create!(website: website, content: 'A sample document for embedding test.', embedding: nil)
    service = EmbeddingService.new(doc)
    # We will stub the OpenAI API call to avoid real API cost
    allow_any_instance_of(EmbeddingService).to receive(:fetch_embedding_with_retry).and_return(Array.new(1536) { 0.5 })
    service.call

    # Reload and check embedding
    doc.reload
    # On Windows/pgvector embedding sometimes won't show as an attribute, but ensure it's no longer nil in db.
    result = Document.connection.execute("SELECT embedding FROM documents WHERE id = #{doc.id}").first
    expect(result["embedding"]).not_to be_nil
  end
end
