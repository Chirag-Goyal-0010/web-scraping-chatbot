# Web Scraper Chatbot Project - Developer/AI Onboarding & Issue Resolution Log

## Project Overview

This is a Retrieval-Augmented Generation (RAG) chatbot platform with a Ruby on Rails backend and a React frontend, focused on scraping website content, generating OpenAI embeddings, and enabling semantic search and chat via a PostgreSQL database with the `pgvector` extension.

---

## Key Technologies & Tools 

- **Backend:** Ruby on Rails (API mode) for scraping, processing, OpenAI calls, similarity queries, and API endpoints.
- **Database:** PostgreSQL 15 (Dockerized) with [pgvector](https://github.com/pgvector/pgvector).  
  **Windows caveat:** ActiveRecord can't map Ruby arrays to pgvector columns directly; raw SQL is used for vector inserts/updates.
- **Frontend:** React (`frontend/`) – chatbot UI scaffolded.
- **Embedding & Chat APIs:** OpenAI  
  - Embeddings: `text-embedding-3-small`  
  - Chat: Chat Completions API
- **Key Ruby Gems:**  
  - `pg`, `pgvector` (for database/vector support)  
  - `nokogiri`, `httparty` (for scraping and parsing)
  - `rspec-rails` (testing/specs)
  - **`openai` v0.19.0** (for embeddings and chat APIs, official gem only)
- **Containers/DevOps:**  
  - **Docker** (for both Rails app and Postgres, required due to Windows integration issues)  
  - Example **Docker Compose** config provided for orchestration
- **Operating System:**  
  - **Windows** (special troubleshooting for Rails + pgvector, see notes below)

---

## Status Highlights – Issue Journey & Resolution (Day 4+)

### Gem & Environment Troubleshooting
- **Gem conflicts on Windows:** Early issues from mixing `openai` and `ruby-openai` gems (method/signature errors, e.g. `unknown keyword: :access_token`).
- **Solution:** Removed all conflicting gems, rebuilt Docker image with only `openai`, confirmed via `bundle exec irb` inside the container.
- **API key loading:** Saw `api_key required` error; solved by ensuring `OPENAI_API_KEY` is passed via Docker env flags (`-e OPENAI_API_KEY=sk-...`).

### OpenAI Embedding API Fixes
- **Error:** `Missing model parameter` from OpenAI despite code specifying parameters as a hash.
- **Diagnosis:** In `openai` v0.19.0, `.create` expects flat keyword arguments, not nested `parameters:` hash.
- **Fix:** Changed from `.create(parameters: {model:..., input:...})` to `.create(model: ..., input: ...)`.
- **Type mismatch:** The gem returns a response object (not a hash); replaced `.dig(...)` with correct `resp.data[0].embedding` accessor.

### Embedding Insertion/Verification
- **Retry logic:** Exponential backoff with jitter coded in `EmbeddingService#create_embedding_with_retry` for all API calls.
- **Raw SQL:** Still required for embedding insert/update due to pgvector-Rails limitations on Windows.
- **Rake task:** `rake embed:documents` iterates over docs with `nil` embedding, generates and updates embeddings.
- **DB check:** Embeddings successfully visible (and checkable) in the DB after rake run and via Rails console.

### Testing/Validation
- **RSpec:** Unit and service specs in place for core pipeline logic (scraping, similarity, etc).
- Add test (if not yet): Document embedding population check after embed task.

---

## Project Workflow (Current)

1. **Web scraping:** Use CLI Rake task to scrape
   ```shell
   rake scrape:url["https://example.com"]
   ```
   - Calls `ScraperService`, cleans text (HTTParty + Nokogiri), creates `Website` & `Document`.
   - Robust for bad URLs/content; cleans unwanted tags.
2. **Embeddings generation:**
   - Run: `rake embed:documents` (in Docker)
   - Splits content, calls OpenAI API with retries, stores output with raw SQL.
   - *See logs & Rails console for verification.*
3. **Vector similarity search:**
   - SQL-based logic via `SimilaritySearchService`/API controller
   - Uses `ORDER BY embedding <-> '[query_vec]'`
   - Endpoint: `POST /similarity_search` (tested with Postman)
4. **Testing:**
   - RSpec covers core embed/similarity logic & edge cases.
5. **Upcoming:** Retrieved chunks & user Q → OpenAI Chat Completion API → React UI for full chatbot loop.

---

## Troubleshooting Results & Learnings

### Common Issues & Solutions
1. **Gem Loading Issues on Windows Host:**
   - Caused by accidental `ruby-openai` installation or gem path cache conflicts.
   - Resolved: Clean gems, use only `openai` in Docker.
2. **Docker Environment Build Issues:**
   - Fixed by ensuring Gemfile is copied before app source and running `bundle install` in Dockerfile.
3. **Incorrect Client Initialization:**
   - Used `api_key:` param instead of old `access_token:` syntax.
4. **Missing API Key Error:**
   - Added Docker env `-e OPENAI_API_KEY=...`.
5. **OpenAI API Error: Missing model param:**
   - Fixed embedding API call by using proper keyword args.
6. **Response parsing error:**
   - Used correct response object access: `resp.data[0].embedding`.

**Key Takeaways:**
- Always isolate Ruby/OpenAI inside Docker for Windows + Rails + pgvector.
- Use correct gem version and parameter style for all OpenAI API calls.
- Pass API keys through explicit Docker env variables.
- Use raw SQL for embedding vector columns on Windows.

---

## Outstanding Next Steps

- [x] Scraping & CLI document pipeline tested
- [x] Embedding API calls + DB population working (with retries, proper object access)
- [x] Similarity search pipeline (SQL + controller) tested & covered
- [x] Troubleshooting workflow documented in this README
- [x] Confirmed embedding insertion & query/validation steps
- [ ] (Optional) Add/expand RSpec for embedding pipeline validation
- [ ] (Upcoming) Implement chat endpoint for end-to-end QA
- [ ] (Upcoming) Integrate React frontend chatbot UI
- [ ] (Optional) Future features: auth, observability, production scaling, etc.

---

## Security & Env Management
- **Do not commit API keys.** Always use Docker env variables/secrets.
- Rotate keys if leaked.
- For prod use, add proper secrets management & secure networking in compose configs.

---

## Docker Compose Example

```yaml
version: '3'
services:
  db:
    image: custom-pgvector:pg15
    ports:
      - "5433:5432"
  web:
    build: .
    env_file:
      - .env
    ports:
      - "3000:3000"
    depends_on:
      - db
```

---

## Dev Notes / Miscellaneous Logs
- For scraping, migration, embedding, and RSpec examples, see related source files:
    - Scraper logic: `app/services/scraper_service.rb`
    - Embedding pipeline: `lib/tasks/embed.rake`, `app/services/embedding_service.rb`
    - Migrations: `db/migrate/`
    - Seeds and vector SQL: `db/seeds.rb`
    - Tests: `spec/services/`, `spec/requests/`
- For vector column quirks & manual SQL: inspect `db/seeds.rb` and embedding service source.
- Ignore "unknown OID" or pgvector/array Rails warnings on Windows—DB still works fine via SQL.

---

**Ready for ongoing AI, embed, and chat feature work! Please see issue logs above for troubleshooting walk-throughs and all critical fixes.**
