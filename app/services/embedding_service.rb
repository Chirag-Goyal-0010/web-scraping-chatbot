require "openai"

class EmbeddingService
  MAX_CHUNK_SIZE = 1500  # ~1500 tokens for the model, tune as needed

  def initialize(api_key: ENV["OPENAI_API_KEY"])
    @client = OpenAI::Client.new(api_key: api_key)
  end

  # Splits a string into approximately MAX_CHUNK_SIZE word chunks
  def split_text(content)
    words = content.split(/\s+/)
    return [] if words.empty?
    words.each_slice(MAX_CHUNK_SIZE).map { |w| w.join(" ") }
  end

  # Calls OpenAI with exponential backoff retries
  def create_embedding_with_retry(text, max_retries: 4)
    puts "Calling OpenAI embedding for text: #{text[0..50]}..."
    retries = 0
    begin
      resp = @client.embeddings.create(
  model: "text-embedding-3-small",
  input: text
)
      resp.data[0].embedding
    rescue => e
      retries += 1
      if retries <= max_retries
        sleep 2**retries + rand # exponential backoff with jitter
        retry
      else
        raise e
      end
    end
  end

  # Embeds and updates a Document, chunk 1 only (see "extending" comments)
  def embed_document!(document)
    chunks = split_text(document.content)
    if chunks.empty?
    puts "Document ##{document.id} has empty content, skipping."
    return nil
    end
    # For RAG/pgvector demo, just use the first chunk (or extend for all)
    embedding = create_embedding_with_retry(chunks.first)
    arr_str = "[" + embedding.join(",") + "]"
    Document.connection.execute(
      "UPDATE documents SET embedding = '#{arr_str}' WHERE id = #{document.id}"
    )
    embedding
  end
end
