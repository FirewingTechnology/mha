import urllib.request, json, urllib.error, os

api_key = os.getenv("GROQ_API_KEY")
if not api_key:
    print("ERROR: GROQ_API_KEY environment variable is not set. Set GROQ_API_KEY before running this script.")
    exit(1)

req = urllib.request.Request(
    'https://api.groq.com/openai/v1/chat/completions',
    data=json.dumps({
        'model': 'llama-3.3-70b-versatile',
        'messages': [
            {'role': 'system', 'content': 'You are Nivara AI'},
            {'role': 'assistant', 'content': 'Hello there'},
            {'role': 'user', 'content': 'hi'}
        ],
        'temperature': 0.7,
        'max_tokens': 1024
    }).encode('utf-8'),
    headers={
        'Authorization': f'Bearer {api_key}',
        'Content-Type': 'application/json',
        'User-Agent': 'Mozilla/5.0'
    }
)
try:
    with urllib.request.urlopen(req) as response:
        print(response.read().decode())
except urllib.error.HTTPError as e:
    print(f"Error {e.code}: {e.read().decode()}")

