# e:\life_copilot\backend\memory_system\long_term_memory.py
import os
from langchain_pinecone import PineconeVectorStore
from langchain_community.embeddings import HuggingFaceEmbeddings
from datetime import datetime, timezone # Import datetime

# 1. Initialize the embedding model
model_name = "sentence-transformers/all-MiniLM-L6-v2"
embeddings = HuggingFaceEmbeddings(model_name=model_name)

# 2. Define the Pinecone index name
index_name = "life-copilot"

# 3. Create the Vector Store object
vectorstore = PineconeVectorStore(index_name=index_name, embedding=embeddings)

def add_memory(text: str):
    """
    Adds a piece of text to the long-term memory (Pinecone) with a timestamp.
    """
    print(f"🧠 Adding to long-term memory: '{text}'")
    # Get the current time in a universal format (UTC)
    current_time_utc = datetime.now(timezone.utc).isoformat()
    # Add the text with metadata containing the timestamp
    vectorstore.add_texts([text], metadatas=[{"created_at": current_time_utc}])

def search_memories(query: str, k: int = 5) -> list[dict]:
    """
    Searches for the most relevant memories from Pinecone and returns them with metadata.
    
    Returns:
        A list of dictionaries, each containing the memory text and its metadata.
    """
    print(f"🧠 Searching long-term memory for: '{query}'")
    # The standard `similarity_search` returns Document objects which have a `metadata` attribute.
    docs = vectorstore.similarity_search(query, k=k)
    
    # Return a list of dictionaries with the content and metadata for each document
    return [
        {"content": doc.page_content, "metadata": doc.metadata or {}}
        for doc in docs
    ]