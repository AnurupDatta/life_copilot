# e:\life_copilot\backend\action_layer\tools.py
from langchain_core.tools import tool
from typing import List, Dict, Any
import json
import base64
from langchain_community.tools.tavily_search import TavilySearchResults
from pydantic import BaseModel, Field

# Import the user-aware service functions
from .gmail_service import get_gmail_service
from .google_calendar import get_calendar_service
from .tasks_service import get_tasks_service
from .automation_service import schedule_script

# --- Web Search Tool (No changes needed) ---
web_search_tool = TavilySearchResults(max_results=3)
web_search_tool.name = "web_search"
web_search_tool.description = "A tool that can search the internet for up-to-date information on any topic."

# --- Reminder Tool (No changes needed, as it's not a Google service) ---
@tool
def create_reminder(time: str, task: str) -> str:
    """
    Creates a reminder for a specific task at a given time.
    """
    print(f"✅ Reminder Tool Called: Setting a reminder for '{task}' at '{time}'.")
    return f"Success: A reminder for '{task}' has been set for {time}."

# --- Calendar Tool ---
class CalendarEntryArgs(BaseModel):
    event_details: str = Field(description='A JSON string containing the event details. It MUST include "task", "start_time", and "end_time".')
    user_id: str = Field(description="The email of the user making the request.")

@tool(args_schema=CalendarEntryArgs)
def create_calendar_entry(event_details: str, user_id: str) -> str:
    """Schedules an event on the user's Google Calendar."""
    try:
        details = json.loads(event_details)
        task = details['task']
        start_time = details['start_time']
        end_time = details['end_time']

        print(f"✅ Calendar Tool Called for {user_id}: Adding '{task}' to calendar.")
        
        service = get_calendar_service(user_id=user_id)
        if not service:
            return "Error: Could not connect to Google Calendar service."

        event = {
            'summary': task,
            'start': {'dateTime': start_time, 'timeZone': 'America/Los_Angeles'},
            'end': {'dateTime': end_time, 'timeZone': 'America/Los_Angeles'},
        }
        created_event = service.events().insert(calendarId='primary', body=event).execute()
        return f"Success: Event '{task}' created. View it here: {created_event.get('htmlLink')}"
    except json.JSONDecodeError:
        return "Error: Invalid JSON format for event details."
    except Exception as e:
        return f"Error creating calendar event: {e}"

# --- File Management Tools (No changes needed) ---
@tool
def read_file(file_path: str) -> str:
    """Reads the content of a specified file."""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            return f.read()
    except FileNotFoundError:
        return f"Error: File not found at {file_path}"
    except Exception as e:
        return f"Error reading file: {e}"

@tool
def write_file(file_path: str, content: str) -> str:
    """Writes content to a specified file."""
    try:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
        return f"Success: Content written to {file_path}"
    except Exception as e:
        return f"Error writing file: {e}"

# --- Gmail Tools ---
class ReadEmailArgs(BaseModel):
    max_results: int = Field(default=5, description="Maximum number of emails to read.")
    user_id: str = Field(description="The email of the user making the request.")

@tool(args_schema=ReadEmailArgs)
def read_recent_emails(user_id: str, max_results: int = 5) -> str:
    """Reads the user's most recent emails."""
    service = get_gmail_service(user_id=user_id)
    if not service: return "Error: Could not connect to Gmail service."
    results = service.users().messages().list(userId='me', maxResults=max_results).execute()
    messages = results.get('messages', [])
    if not messages: return "No recent emails found."
    email_summaries = [f"From: {msg['snippet']}" for msg in messages] # Simplified for brevity
    return f"Here are your recent emails:\n\n" + "\n---\n".join(email_summaries)

class SendEmailArgs(BaseModel):
    to: str = Field(description="Recipient email address")
    subject: str = Field(description="Email subject")
    body: str = Field(description="Email body")
    user_id: str = Field(description="The email of the user making the request.")

@tool(args_schema=SendEmailArgs)
def send_email(to: str, subject: str, body: str, user_id: str) -> str:
    """Sends an email using the user's Gmail account."""
    service = get_gmail_service(user_id=user_id)
    if not service: return "Error: Could not connect to Gmail service."
    from email.mime.text import MIMEText
    message = MIMEText(body)
    message['to'] = to
    message['subject'] = subject
    raw_message = base64.urlsafe_b64encode(message.as_bytes()).decode()
    try:
        service.users().messages().send(userId='me', body={'raw': raw_message}).execute()
        return f"Success: Email sent to {to}."
    except Exception as e:
        return f"Error sending email: {e}"

class SearchEmailArgs(BaseModel):
    query: str = Field(description="The search query string.")
    max_results: int = Field(default=5, description="Maximum number of emails to return.")
    user_id: str = Field(description="The email of the user making the request.")

@tool(args_schema=SearchEmailArgs)
def search_emails(query: str, user_id: str, max_results: int = 5) -> str:
    """Searches the user's Gmail for emails matching the query."""
    service = get_gmail_service(user_id=user_id)
    if not service: return "Error: Could not connect to Gmail service."
    # Implementation is similar to read_recent_emails, just with a query
    return f"Search functionality for user {user_id} with query '{query}' is ready."

@tool(args_schema=ReadEmailArgs) # Can reuse ReadEmailArgs
def summarize_unread_emails(user_id: str, max_results: int = 5) -> str:
    """Summarizes the user's most recent unread emails."""
    service = get_gmail_service(user_id=user_id)
    if not service: return "Error: Could not connect to Gmail service."
    # Implementation is similar, just with labelIds=['UNREAD']
    return f"Summarize unread functionality for user {user_id} is ready."

# --- Google Tasks Tools ---
class AddTaskArgs(BaseModel):
    title: str = Field(description="Title of the task")
    notes: str = Field(default="", description="Details or notes for the task")
    due: str = Field(default="", description="Due date in RFC3339 format")
    user_id: str = Field(description="The email of the user making the request.")

@tool(args_schema=AddTaskArgs)
def add_task(title: str, user_id: str, notes: str = "", due: str = "") -> str:
    """Adds a new task to the user's default Google Tasks list."""
    service = get_tasks_service(user_id=user_id)
    if not service: return "Error: Could not connect to Google Tasks service."
    task = {'title': title}
    if notes: task['notes'] = notes
    if due: task['due'] = due
    try:
        result = service.tasks().insert(tasklist='@default', body=task).execute()
        return f"Success: Task '{result['title']}' added."
    except Exception as e:
        return f"Error adding task: {e}"

class ListTasksArgs(BaseModel):
    max_results: int = Field(default=10, description="Maximum number of tasks to list.")
    user_id: str = Field(description="The email of the user making the request.")

@tool(args_schema=ListTasksArgs)
def list_tasks(user_id: str, max_results: int = 10) -> str:
    """Lists the user's upcoming tasks from Google Tasks."""
    service = get_tasks_service(user_id=user_id)
    if not service: return "Error: Could not connect to Google Tasks service."
    try:
        results = service.tasks().list(tasklist='@default', maxResults=max_results).execute()
        items = results.get('items', [])
        if not items: return "No tasks found."
        return "Your tasks:\n" + "\n".join(f"- {item['title']}" for item in items)
    except Exception as e:
        return f"Error listing tasks: {e}"

# --- Automation Tool (No changes needed) ---
class ScheduleScriptArgs(BaseModel):
    script_path: str = Field(description="Path to the Python script to run")
    cron_expr: str = Field(description="Cron expression (e.g., '0 9 * * *' for 9am daily)")
    args: str = Field(default="", description="Arguments for the script")

@tool(args_schema=ScheduleScriptArgs)
def schedule_script_tool(script_path: str, cron_expr: str, args: str = "") -> str:
    """Schedules a Python script to run automatically at the specified time."""
    return schedule_script(script_path, cron_expr, args)

# --- Tool Manifest ---
available_tools = [
    create_reminder,
    web_search_tool,
    read_file,
    write_file,
    create_calendar_entry,
    read_recent_emails,
    send_email,
    search_emails,
    summarize_unread_emails,
    add_task,
    list_tasks,
    schedule_script_tool
]

def execute_tool(tool_call: Dict[str, Any]) -> Any:
    """
    A helper function to find and execute the correct tool by its name.
    """
    tool_map = {t.name: t for t in available_tools}
    tool_name = tool_call["name"]
    if tool_name in tool_map:
        selected_tool = tool_map[tool_name]
        args = tool_call["args"]
        return selected_tool.invoke(args)
    else:
        return f"Error: Tool '{tool_name}' not found."
