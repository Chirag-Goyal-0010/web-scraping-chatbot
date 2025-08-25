namespace :scrape do
  desc "Scrape a website and store its cleaned text. Usage: rake scrape:url['https://example.com']"
  task :url, [ :url ] => :environment do |t, args|
    url = args[:url]
    if url.blank?
      puts "ERROR: Please provide a URL. Usage: rake scrape:url['https://example.com']"
      exit 1
    end

    begin
      puts "Starting scrape for #{url}..."
      doc = ScraperService.scrape(url)
      puts "Scrape complete!"
      puts "Stored Document ID: #{doc.id}, Website ID: #{doc.website_id}"
      puts "Document content excerpt (first 500 chars):"
      puts doc.content[0, 500]
    rescue ScraperService::ScraperError => e
      puts "Scraper Error: #{e.message}"
    rescue StandardError => e
      puts "Unknown Error: #{e.class} - #{e.message}"
    end
  end
end
