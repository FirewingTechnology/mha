from locust import HttpUser, task, between
import random
import string

def random_string(length=8):
    return ''.join(random.choices(string.ascii_letters + string.digits, k=length))

class MentalHealthAppUser(HttpUser):
    wait_time = between(1, 5)
    token = None

    def on_start(self):
        # We need a token to do authenticated stuff. 
        # In a real load test, we'd either create a user or use pre-existing credentials.
        # For this test, we'll hit the public health endpoint as a baseline.
        pass

    @task(3)
    def check_health(self):
        self.client.get("/health")
        
    @task(2)
    def get_professionals(self):
        self.client.get("/api/professionals")

    @task(1)
    def check_liveness(self):
        self.client.get("/liveness")
        
    @task(1)
    def get_doctors_list(self):
        self.client.get("/api/doctors?limit=10&page=1")

    @task(1)
    def attempt_login_fail(self):
        self.client.post("/api/login", json={
            "role": "user",
            "username": f"test_{random_string()}@example.com",
            "password": "wrongpassword123"
        })
