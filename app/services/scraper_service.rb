require "httparty"
require "nokogiri"

class ScraperService
  class ScraperError < StandardError; end

  # Main entrypoint: fetches a URL, extracts text and stores Document.
  def self.scrape(url)
    response = nil
    begin
      response = HTTParty.get(url, timeout: 10)
    rescue StandardError => e
      raise ScraperError, "Network error for #{url}: #{e.class} - #{e.message}"
    end

    unless response.success? && response.headers["content-type"].to_s.include?("html")
      raise ScraperError, "URL does not return HTML content: #{url} (Content-Type: #{response.headers['content-type']})"
    end

    html = Nokogiri::HTML(response.body)

    # Remove unwanted tag contents.
    html.search("script, style, nav, footer, header, aside").remove
    text = html.at("body")&.inner_text || ""
    text = text.gsub(/\s+/, " ").strip

    # Save or link Website and Document
    website = Website.find_or_create_by!(url: url)
    doc = Document.create!(
      website: website,
      content: text
      # (embedding is nil for now, until pipeline updates)
    )
    doc
  rescue Nokogiri::SyntaxError
    raise ScraperError, "Failed to parse HTML at #{url}"
  end
end
