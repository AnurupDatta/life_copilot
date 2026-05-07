# e:\life_copilot\backend\action_layer\gmail_service.py
from googleapiclient.discovery import build
from .credentials_manager import get_user_credentials # <-- IMPORT THE NEW MANAGER

SCOPES = [
    'https://www.googleapis.com/auth/gmail.readonly',
    'https://www.googleapis.com/auth/gmail.send'
]

def get_gmail_service(user_id: str): # <-- ACCEPT user_id
    """
    Authenticates for a specific user and returns a Gmail service object.
    """
    # Use the credentials manager to get user-specific credentials
    creds = get_user_credentials(user_id)
    
    try:
        service = build('gmail', 'v1', credentials=creds)
        print(f"✅ Gmail service created for user {user_id}.")
        return service
    except Exception as e:
        print(f"An error occurred creating Gmail service for {user_id}: {e}")
        return None