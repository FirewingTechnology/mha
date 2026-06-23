import os

base_dir = r"c:\Users\Lenovo\Downloads\mha\mha\mental_health_admin\src"
dirs = ["api", "components", "pages", "pages/professionals", "layouts"]

for d in dirs:
    os.makedirs(os.path.join(base_dir, d), exist_ok=True)

# 1. API Config
with open(os.path.join(base_dir, "api", "axios.js"), "w") as f:
    f.write("""import axios from 'axios';

const API = axios.create({
  baseURL: 'https://mental-health-backend-5mt2.onrender.com', // Replace with dynamic env var later
});

API.interceptors.request.use((req) => {
  const token = localStorage.getItem('adminToken');
  if (token) {
    req.headers.Authorization = `Bearer ${token}`;
  }
  return req;
});

export default API;
""")

# 2. App.jsx
with open(os.path.join(base_dir, "App.jsx"), "w") as f:
    f.write("""import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { ToastContainer } from 'react-toastify';
import 'react-toastify/dist/ReactToastify.css';
import AdminLayout from './layouts/AdminLayout';
import SignIn from './pages/SignIn';
import Dashboard from './pages/Dashboard';
import ProfessionalList from './pages/professionals/ProfessionalList';

function App() {
  const isAuthenticated = !!localStorage.getItem('adminToken');

  return (
    <BrowserRouter>
      <ToastContainer position="top-right" autoClose={3000} theme="colored" />
      <Routes>
        <Route path="/login" element={isAuthenticated ? <Navigate to="/dashboard" /> : <SignIn />} />
        
        <Route path="/" element={isAuthenticated ? <AdminLayout /> : <Navigate to="/login" />}>
          <Route index element={<Navigate to="/dashboard" />} />
          <Route path="dashboard" element={<Dashboard />} />
          <Route path="psychiatrists" element={<ProfessionalList role="psychiatrist" title="Psychiatrists" color="primary" />} />
          <Route path="counselors" element={<ProfessionalList role="counselor" title="Counselors" color="accent" />} />
          <Route path="mentors" element={<ProfessionalList role="mentor" title="Mentors" color="secondary" />} />
          <Route path="business-coaches" element={<ProfessionalList role="business_coach" title="Business Coaches" color="status-break" />} />
          <Route path="buddies" element={<ProfessionalList role="buddy" title="Buddies" color="status-in-session" />} />
        </Route>
      </Routes>
    </BrowserRouter>
  );
}

export default App;
""")

# 3. main.jsx
with open(os.path.join(base_dir, "main.jsx"), "w") as f:
    f.write("""import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App.jsx';
import './index.css';

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
)
""")

# 4. SignIn.jsx
with open(os.path.join(base_dir, "pages", "SignIn.jsx"), "w") as f:
    f.write("""import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { toast } from 'react-toastify';
import API from '../api/axios';

export default function SignIn() {
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const navigate = useNavigate();

  const handleLogin = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      const res = await API.post('/api/admin/login', {
        username,
        password,
        role: 'admin'
      });
      if (res.data.success) {
        localStorage.setItem('adminToken', res.data.data.token);
        localStorage.setItem('adminUser', JSON.stringify(res.data.data.user));
        toast.success('Welcome back, Admin!');
        window.location.href = '/dashboard';
      } else {
        toast.error(res.data.message || 'Login failed');
      }
    } catch (err) {
      toast.error('Invalid credentials');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-bg-light px-4">
      <div className="max-w-md w-full card p-8">
        <div className="text-center mb-8">
          <div className="h-16 w-16 bg-primary/10 text-primary rounded-full flex items-center justify-center mx-auto mb-4">
            <svg className="w-8 h-8" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z" />
            </svg>
          </div>
          <h2 className="text-2xl font-bold text-text-main">Admin Portal</h2>
          <p className="text-text-muted mt-2">Sign in to manage the platform</p>
        </div>
        <form onSubmit={handleLogin} className="space-y-6">
          <div>
            <label className="block text-sm font-medium text-text-main mb-2">Username</label>
            <input 
              type="text" 
              className="input-field" 
              value={username} 
              onChange={(e)=>setUsername(e.target.value)} 
              required
            />
          </div>
          <div>
            <label className="block text-sm font-medium text-text-main mb-2">Password</label>
            <input 
              type="password" 
              className="input-field" 
              value={password} 
              onChange={(e)=>setPassword(e.target.value)} 
              required
            />
          </div>
          <button type="submit" disabled={loading} className="w-full btn-primary">
            {loading ? 'Authenticating...' : 'Sign In'}
          </button>
        </form>
      </div>
    </div>
  );
}
""")

print("Files written successfully.")
