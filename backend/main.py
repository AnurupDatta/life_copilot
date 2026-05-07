# e:\life_copilot\backend\main.py

# --- ADD THIS AT THE VERY TOP ---
from dotenv import load_dotenv
# Load environment variables from .env file before anything else
load_dotenv()
# ---------------------------------

from fastapi import FastAPI, Depends, HTTPException, status
from pydantic import BaseModel
from typing import List, Dict

from .brain.orchestrator import app as agent_executor
from langchain_core.messages import HumanMessage
from .security import get_current_user

app = FastAPI(
    title="Life Copilot API",
    description="The core backend for the Personal AI Operating System.",
    version="0.1.0",
)

# In-memory storage for conversation histories.
# In a production app, you would replace this with a database (e.g., Redis, PostgreSQL).
conversation_memory: Dict[str, List] = {}

# Define a limit for the conversation history to prevent token overflow
CONVERSATION_WINDOW_SIZE = 10 # Keeps the last 10 messages (5 user, 5 AI)

class ChatRequest(BaseModel):
    text: str
    # The user's email will be used as the session_id, passed from the frontend
    session_id: str 

@app.post("/chat")
async def chat_endpoint(request: ChatRequest, user: dict = Depends(get_current_user)):
    """
    Processes user chat input by running it through the conversational agent.
    Manages conversation history and injects the user_id for tool access.
    """
    user_email = user.get("email")
    if not user_email:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Could not validate credentials or email is missing.",
        )

    # Ensure the session_id from the request matches the authenticated user
    if request.session_id != user_email:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Session ID does not match authenticated user.",
        )

    print(f"Received input: '{request.text}' for user: {user_email}")

    # 1. Retrieve the conversation history for this user
    current_history = conversation_memory.get(user_email, [])

    # 2. Trim the history to the window size to avoid token limit errors
    if len(current_history) > CONVERSATION_WINDOW_SIZE:
        print(f"History trimming: Before={len(current_history)} messages")
        current_history = current_history[-CONVERSATION_WINDOW_SIZE:]
        print(f"History trimming: After={len(current_history)} messages")

    # 3. Add the new user message to the history
    current_history.append(HumanMessage(content=request.text))

    # 4. Prepare the input for the LangGraph agent
    # The 'user_id' is crucial for the tools to know which user's credentials to use
    graph_input = {
        "messages": current_history,
        "user_id": user_email
    }

    # 5. Invoke the agent to get the final state
    try:
        final_state = agent_executor.invoke(graph_input)
        
        # 6. The final user-facing response is the content of the last AI message.
        final_response_message = final_state["messages"][-1]
        final_response_content = final_response_message.content
        
        # 7. Update the conversation memory with the new full history from the agent's run
        conversation_memory[user_email] = final_state["messages"]

        print(f"Final response for user {user_email}: {final_response_content}")

        # 8. Return the agent's response
        return {
            "status": "completed",
            "response": final_response_content,
            "session_id": user_email,
        }
    except Exception as e:
        print(f"Error during agent execution for user {user_email}: {e}")
        # Check for the specific Groq error for token limits
        if "Request too large" in str(e):
             raise HTTPException(
                status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
                detail=f"Request size exceeds model's limit. Please try a shorter message. Error: {e}"
            )
        # Handle other potential errors during agent execution
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"An unexpected error occurred during agent execution: {e}"
        )

@app.get("/")
async def root():
    """Root endpoint to check if the API is running."""
    return {"message": "Life Copilot API is running."}