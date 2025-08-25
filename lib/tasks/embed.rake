namespace :embed do
  desc "Generate embeddings for all Documents without embeddings"
  task documents: :environment do
    service = EmbeddingService.new
    Document.where(embedding: nil).find_each(batch_size: 10) do |document|
      puts "Embedding document ##{document.id}: '#{document.content.truncate(40)}'..."
      service.embed_document!(document)
      puts "Done embedding document ##{document.id}"
    end
    puts "Embeddings generated for all documents with nil embeddings."
  end
end
