class SimilaritySearchController < ApplicationController
  # POST /similarity_search
  # Expects: JSON body { "embedding": [float, float, ...] }
  def create
    query_embedding = params[:embedding]

    unless query_embedding.is_a?(Array) && query_embedding.length == 1536
      render json: { error: "Embedding must be a 1536-element array." }, status: :unprocessable_entity
      return
    end

    results = SimilaritySearchService.search(query_embedding)

    # Respond with minimal document information (customize fields as needed)
    render json: results.map { |doc| { id: doc.id, content: doc.content } }
  end
end