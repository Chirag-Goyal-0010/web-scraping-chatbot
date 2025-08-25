require "openai"

client = OpenAI::Client.new
response = client.embeddings(
  parameters: {
    model: "text-embedding-3-small",
    input: "Hello world"
  }
)
puts response.inspect
