from fastapi import APIRouter

router = APIRouter(prefix="/queue", tags=["Live Queue"])

# DEPRECATED: Queue logic is now integrated directly into live_session_routes.py and zego_socket.py via Redis.
# This file is kept to avoid import errors if it's still registered in main.py.
