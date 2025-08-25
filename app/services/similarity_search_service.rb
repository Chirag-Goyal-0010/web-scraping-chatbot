class SimilaritySearchService
  def self.call(query_embedding, limit: 5)
    search(query_embedding, limit: limit)
  end

  def self.search(query_embedding, limit: 5)
    unless query_embedding.is_a?(Array) && query_embedding.length == 1536 &&
           query_embedding.all? { |n| n.is_a?(Numeric) }
      raise ArgumentError, "Embedding must be an array of 1536 numbers"
    end

    embedding_str = '[' + query_embedding.join(',') + ']'
    sql = <<-SQL.squish
      SELECT * FROM documents
      ORDER BY embedding <-> '#{embedding_str}'
      LIMIT #{limit};
    SQL
    Document.find_by_sql(sql)
  end
end