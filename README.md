# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...


## Project Architecture

This project implements a website content scraping and retrieval-augmented chatbot system. The components interact as follows:

### Rails (Backend API Layer)

- **API:** Exposes endpoints for scraping, embedding, search, and chat operations.
- **Scraper:** Gathers text content from specified websites, cleans and splits the text.
- **Embeddings:** Uses OpenAI's `text-embedding-3-small` API to convert text segments into vector embeddings.
- **RAG Flow:** Handles user chat requests by retrieving relevant text snippets from the database and feeding them to OpenAI's Chat Completion API for contextual answering.

### PostgreSQL + pgvector (Vector Database)

- **Embeddings Store:** Stores original text chunks and their corresponding embedding vectors in tables using the `vector` extension.
- **Similarity Search:** Enables efficient similarity search on embeddings for semantic retrieval.

### React (Frontend)

- **Chatbot Interface:** Provides an interactive chatbot UI for users to ask questions.
- **API Integration:** Sends user queries to the Rails backend; displays responses returned by the backend.

### System Workflow

```
[ Scraper (Rails) ]
        ↓
[ Embedding API (Rails calls OpenAI) ]
        ↓
[ Vector Store (Postgres+pgvector) ]
        ↓
[ Vector Similarity Search (Rails) ]
        ↓
[ RAG Answer Generation (Rails calls OpenAI) ]
        ↓
[ React Chatbot UI (user interaction) ]
```

---

**Key Technologies**

- **Ruby on Rails:** Backend API, scraping, embedding, RAG logic.
- **PostgreSQL 15 + pgvector:** Storage and similarity search of textual embeddings.
- **React:** Modern, interactive chatbot frontend.
- **OpenAI APIs:** Embedding generation and context-aware chatbot responses.

---

*For development and deployment details, see project setup instructions below.*