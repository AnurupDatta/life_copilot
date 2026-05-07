# Life Copilot – AI Operating System

## Overview

Life Copilot is a next-generation AI Operating System that acts as your personal digital assistant. It automates tasks, manages your calendar, emails, reminders, and tasks, and integrates with Google services, Pinecone vector memory, and more. The backend is built with FastAPI, orchestrates multi-agent LLM workflows (Groq API), and supports advanced automation with APScheduler.

---

## Features

- **Conversational AI**: Natural language interface powered by Groq LLM (Llama 3.1-8b-instant)
- **Google Calendar Integration**: Schedule and manage events
- **Gmail Integration**: Read, send, search, and summarize emails
- **Google Tasks Integration**: Add and list tasks
- **Reminders**: Set reminders for important tasks
- **File Management**: Read and write files in a secure workspace
- **Web Search**: Up-to-date information via Tavily
- **Task Automation**: Schedule scripts and workflows with APScheduler
- **Long-term Memory**: Pinecone vector store for persistent user preferences and facts
- **Session Management**: Multi-session support with FastAPI

---

## Tech Stack

- **Python 3.10+**
- **FastAPI**: RESTful backend API
- **LangChain & LangGraph**: Multi-agent orchestration and tool binding
- **Groq API**: LLM-powered planning, reasoning, and tool-calling
- **Google APIs**: Calendar, Gmail, Tasks (OAuth2)
- **Pinecone**: Vector memory for long-term context
- **APScheduler**: Background job scheduling for automation
- **Tavily**: Web search integration
- **Pydantic**: Data validation and tool schemas

---

## How It Works

### 1. User Interaction

- Users interact via natural language (API or UI).
- Each session is tracked with a unique session ID.

### 2. Orchestration & Agents

- **PlannerAgent**: Decides if a tool is needed, plans actions, and invokes tools.
- **ResponderAgent**: Converts tool outputs into user-friendly responses.
- **MemorySaverAgent**: Extracts and stores user facts/preferences in Pinecone.
- **Orchestrator**: Manages agent workflow and state transitions.

### 3. Tool Layer

- Tools are defined for each integration (calendar, email, tasks, reminders, file, web search, automation).
- Each tool uses Pydantic schemas for robust argument validation.
- Tools are registered and exposed to the LLM for tool-calling.

### 4. Google Services Integration

- **OAuth2** is used for secure access to Google Calendar, Gmail, and Tasks.
- Service helpers manage authentication and token refresh.
- Calendar, email, and task actions are performed via Google APIs.

### 5. Pinecone Vector Memory

- User facts, preferences, and conversation context are embedded and stored in Pinecone.
- Enables long-term memory and context recall for personalized responses.

### 6. Task Automation (APScheduler)

- Users can schedule Python scripts or workflows using natural language (e.g., "Run backup.py every day at 2am").
- APScheduler manages background jobs and executes scripts at the right time.

### 7. LLM Reasoning (Groq API)

- Groq's Llama 3.1-8b-instant model plans, reasons, and decides when to call tools.
- Tool outputs are rephrased and returned to the user.

### 8. FastAPI Backend

- Handles all API requests, session management, and agent orchestration.
- Exposes endpoints for user interaction and integration with frontends.

---

## Folder Structure

```
backend/
├── action_layer/
│   ├── tools.py
│   ├── gmail_service.py
│   ├── google_calendar.py
│   ├── tasks_service.py
│   └── automation_service.py
├── brain/
│   ├── agents.py
│   ├── orchestrator.py
│   └── ...
├── memory_system/
│   └── long_term_memory.py
├── main.py
├── requirements.txt
└── ...
```

---

## How to Run

1. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```
2. **Set up Google Cloud project:**
   - Enable Calendar, Gmail, and Tasks APIs
   - Download `credentials.json` and place in backend root
3. **Run the backend:**
   ```bash
   uvicorn backend.main:app --reload
   ```
4. **Authenticate Google services:**
   - On first run, follow the OAuth flow in your browser
5. **Interact via API or UI**

---

## Example API Usage

```json
POST /v1/input
{
  "text": "Schedule a meeting with Bob tomorrow at 3pm",
  "session_id": "my_session"
}
```

---

## Extending the System

- Add new tools by defining them in `tools.py` and registering in `available_tools`
- Integrate more services (e.g., Notion, Slack, WhatsApp)
- Build a web or desktop UI for end users
- Add more automation templates and workflows

---

## Developed and Founded By

ANURUP DATTA
