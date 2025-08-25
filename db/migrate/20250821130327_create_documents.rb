class CreateDocuments < ActiveRecord::Migration[7.0]
  def change
    create_table :documents do |t|
      t.references :website, null: false, foreign_key: true
      t.text :content
      t.timestamps
    end

    # This is how you add the vector column for OpenAI embeddings (1536 dimensions)
    add_column :documents, :embedding, :vector, limit: 1536
  end
end