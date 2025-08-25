require 'securerandom'

# First, ensure at least one Website exists
website = Website.first || Website.create!(url: "https://example.com", scraped_at: Time.current)

# How many dummy documents to create?
n_docs = 5

n_docs.times do |i|
  content = "Test content ##{i+1} - #{SecureRandom.hex(8)}"

  # Generate a random 1536-dimensional embedding array as floats between -1 and 1
  embedding_array = Array.new(1536) { rand(-1.0..1.0) }

  # Format as pgvector compatible string: [v1,v2,v3,...]
  embedding_str = "[" + embedding_array.join(",") + "]"

  # Insert via raw SQL
  Document.connection.execute(
    "INSERT INTO documents (website_id, content, embedding, created_at, updated_at)
     VALUES (#{website.id}, #{ActiveRecord::Base.connection.quote(content)}, '#{embedding_str}', NOW(), NOW())"
  )
end

puts "Seeded #{n_docs} dummy documents with random embeddings!"