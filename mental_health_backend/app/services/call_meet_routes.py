from fastapi import APIRouter

router = APIRouter(prefix="/api", tags=["ZegoCalls"])

# DEPRECATED: Call logic is now integrated directly into live_session_routes.py and zego_socket.py.
# This file is kept to avoid import errors if it's still registered in main.py.
