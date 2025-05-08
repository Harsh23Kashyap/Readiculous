import os
import openai
from openai import OpenAI
from typing import List
import numpy as np
import tiktoken
from sklearn.metrics.pairwise import cosine_similarity
import pickle
import hashlib
import PyPDF2
import json

def load_api_key() -> str:
    """Load OpenAI API key from keys.json file."""
    try:
        # Get the directory of the current script
        script_dir = os.path.dirname(os.path.abspath(__file__))
        keys_path = os.path.join(script_dir, "keys.json")
        
        with open(keys_path, 'r') as f:
            keys = json.load(f)
            return keys.get("OPEN_AI_API_KEY", "")
    except Exception as e:
        print(f"Warning: Could not load API key from keys.json: {e}")
        return ""

# --- SETUP ---
client = OpenAI(api_key=load_api_key())
encoding = tiktoken.get_encoding("cl100k_base")

def num_tokens(text: str) -> int:
    return len(encoding.encode(text))

def split_text(text: str, max_tokens: int = 300) -> List[str]:
    words = text.split()
    chunks = []
    chunk = []
    token_count = 0
    for word in words:
        word_tokens = num_tokens(word)
        if token_count + word_tokens > max_tokens:
            chunks.append(" ".join(chunk))
            chunk = []
            token_count = 0
        chunk.append(word)
        token_count += word_tokens
    if chunk:
        chunks.append(" ".join(chunk))
    return chunks

def get_embedding(text: str, model: str = "text-embedding-3-small") -> List[float]:
    try:
        response = client.embeddings.create(model=model, input=text)
        return response.data[0].embedding
    except Exception as e:
        print(f"Error getting embedding: {e}")
        return []

class SemanticStore:
    def __init__(self):
        self.embeddings: List[np.ndarray] = []
        self.chunks: List[str] = []

    def store_embeddings(self, text: str):
        self.chunks = split_text(text)
        self.embeddings = [np.array(get_embedding(chunk)) for chunk in self.chunks]

    def retrieve_relevant_chunks(self, query: str, top_k: int = 3) -> List[str]:
        query_embedding = np.array(get_embedding(query))
        similarities = cosine_similarity([query_embedding], self.embeddings)[0]
        top_indices = similarities.argsort()[-top_k:][::-1]
        return [self.chunks[i] for i in top_indices]

    def smart_answer(self, query: str, top_k: int = 3) -> str:
        relevant_chunks = self.retrieve_relevant_chunks(query, top_k)
        context = "\n\n".join(relevant_chunks)
        system_prompt = (
            "You are a helpful assistant. Only use the provided context to answer the question. Do not make up facts. If unsure, say 'Not enough information'. Be concise, specific, and accurate."
        )
        messages = [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": f"Context:\n{context}\n\nQuestion: {query}"}
        ]
        try:
            response = client.chat.completions.create(
                model="gpt-4",
                messages=messages,
                temperature=0.2,
                max_tokens=200
            )
            return response.choices[0].message.content.strip()
        except Exception as e:
            print(f"Error getting completion: {e}")
            return "Sorry, I couldn't generate an answer at this time."

# --- CACHING HELPERS ---

def get_pdf_hash(file_path: str) -> str:
    """Create a hash based on the PDF file path and its last modified time."""
    try:
        # Get file stats
        stats = os.stat(file_path)
        # Combine file path and last modified time
        hash_input = f"{file_path}_{stats.st_mtime}"
        return hashlib.md5(hash_input.encode("utf-8")).hexdigest()
    except Exception as e:
        print(f"Error creating hash: {e}")
        # Fallback to just the file path if stats can't be read
        return hashlib.md5(file_path.encode("utf-8")).hexdigest()

def save_embeddings_to_cache(store: SemanticStore, pdf_hash: str):
    """Save embeddings to cache using PDF hash."""
    cache_dir = "embedding_cache"
    os.makedirs(cache_dir, exist_ok=True)
    cache_path = os.path.join(cache_dir, f"embedding_cache_{pdf_hash}.pkl")
    try:
        with open(cache_path, "wb") as f:
            pickle.dump(store, f)
    except Exception as e:
        print(f"Error saving to cache: {e}")

def load_embeddings_from_cache(pdf_hash: str) -> SemanticStore:
    """Load embeddings from cache using PDF hash."""
    cache_path = os.path.join("embedding_cache", f"embedding_cache_{pdf_hash}.pkl")
    try:
        with open(cache_path, "rb") as f:
            return pickle.load(f)
    except FileNotFoundError:
        return None
    except Exception as e:
        print(f"Error loading from cache: {e}")
        return None

def create_and_store_embeddings(doc_text: str, pdf_path: str = None) -> SemanticStore:
    """Create and store embeddings, using PDF path for caching if available."""
    if pdf_path:
        pdf_hash = get_pdf_hash(pdf_path)
        cached_store = load_embeddings_from_cache(pdf_hash)
        if cached_store:
            # print("✅ Loaded embeddings from cache.")
            return cached_store
    
    store = SemanticStore()
    store.store_embeddings(doc_text)
    
    if pdf_path:
        save_embeddings_to_cache(store, pdf_hash)
        # print("💾 Saved embeddings to cache.")
    
    return store

def get_smart_answer(store: SemanticStore, query: str) -> str:
    return store.smart_answer(query)

def read_pdf_text(file_path: str) -> str:
    """
    Reads text from a PDF file and returns it as a string.

    :param file_path: The path to the PDF file.
    :return: The extracted text from the PDF.
    """
    text = ""
    try:
        with open(file_path, "rb") as file:
            reader = PyPDF2.PdfReader(file)
            for page in reader.pages:
                text += page.extract_text() or ""
    except Exception as e:
        print(f"Error reading PDF file: {e}")
    return text

def get_answer_from_pdf(file_path: str, query: str) -> str:
    """Get answer from PDF using cached embeddings if available."""
    doc_text = read_pdf_text(file_path)
    store = create_and_store_embeddings(doc_text, file_path)
    return get_smart_answer(store, query)

# --- USAGE EXAMPLE ---
if __name__ == "__main__":
    # Example with a PDF file
    pdf_path = "/Users/Harsh/Desktop/Documentation.pdf"
    query = "What does the project directory look like"
    
    answer = get_answer_from_pdf(pdf_path, query)
    print("🔍 Smart Answer:")
    print(answer)
