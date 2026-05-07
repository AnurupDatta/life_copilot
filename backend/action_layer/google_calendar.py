# e:\life_copilot\backend\action_layer\google_calendar.py
from googleapiclient.discovery import build
from googleapiclient.errors import HttpError
from .credentials_manager import get_user_credentials # <-- IMPORT THE NEW MANAGER

# This defines the permissions our app is requesting.
SCOPES = ["https://www.googleapis.com/auth/calendar"]

def get_calendar_service(user_id: str): # <-- ACCEPT user_id
    """
    Authenticates for a specific user and returns a calendar service object.
    """
    # Use the credentials manager to get user-specific credentials
    creds = get_user_credentials(user_id,)
    
    try:
        # Build the service object that we can use to make API calls
        service = build("calendar", "v3", credentials=creds)
        print(f"✅ Google Calendar service created for user {user_id}.")
        return service
    except HttpError as error:
        print(f"An error occurred creating calendar service for {user_id}: {error}")
        return None