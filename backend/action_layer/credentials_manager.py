# In e:\life_copilot\backend\action_layer\credentials_manager.py

import os
from google.oauth2.credentials import Credentials
from google.auth.transport.requests import Request
from google_auth_oauthlib.flow import InstalledAppFlow

TOKEN_DIR = "user_tokens"
if not os.path.exists(TOKEN_DIR):
    os.makedirs(TOKEN_DIR)

# --- SOLUTION: COMBINE ALL SCOPES HERE ---
ALL_SCOPES = [
    'https://www.googleapis.com/auth/calendar',
    'https://www.googleapis.com/auth/tasks',
    'https://www.googleapis.com/auth/gmail.readonly',
    'https://www.googleapis.com/auth/gmail.send'
]

def get_user_credentials(user_id: str): # <-- REMOVE scopes from parameters
    """
    Gets or creates Google API credentials for a specific user.
    'user_id' should be the user's email address.
    """
    creds = None
    token_path = os.path.join(TOKEN_DIR, f"{user_id}.json")

    if os.path.exists(token_path):
        # Always load with all scopes to ensure compatibility
        creds = Credentials.from_authorized_user_file(token_path, ALL_SCOPES)

    if not creds or not creds.valid:
        if creds and creds.expired and creds.refresh_token:
            print(f"Refreshing expired credentials for {user_id}...")
            creds.refresh(Request())
        else:
            print(f"No valid credentials for {user_id}. Starting authentication flow for ALL scopes...")
            flow = InstalledAppFlow.from_client_secrets_file(
                "credentials.json", ALL_SCOPES) # <-- USE ALL_SCOPES
            creds = flow.run_local_server(port=0)
        
        with open(token_path, "w") as token:
            print(f"Saving credentials for {user_id} to {token_path}...")
            token.write(creds.to_json())
    
    return creds