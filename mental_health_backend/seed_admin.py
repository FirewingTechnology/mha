import os
import bcrypt
from pymongo import MongoClient
from dotenv import load_dotenv

load_dotenv()

MONGODB_URI = os.getenv("MONGODB_URI")
client = MongoClient(MONGODB_URI)
db = client["mental_health"]
admin_collection = db["admin"]

email = "admin@mentalhealth.app"
password = "Admin@123456"
hashed = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')

admin = admin_collection.find_one({"email": email})
if admin:
    print("Admin exists! Resetting password...")
    admin_collection.update_one({"email": email}, {"$set": {"password": hashed, "role": "admin"}})
else:
    print("Creating new admin...")
    admin_collection.insert_one({
        "email": email,
        "username": "admin",
        "password": hashed,
        "role": "admin",
        "firstName": "Super",
        "lastName": "Admin",
        "isApproved": True,
        "isActive": True
    })

print("Success! You can now log in.")
client.close()
