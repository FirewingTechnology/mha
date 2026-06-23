import axios from 'axios';

const API = axios.create({
  baseURL: 'https://mental-health-backend-5mt2.onrender.com', // Reverted to deployed backend
  timeout: 60000, // 60 seconds timeout to account for Render free tier cold-start delays
});

API.interceptors.request.use((req) => {
  const token = localStorage.getItem('adminToken');
  if (token) {
    req.headers.Authorization = `Bearer ${token}`;
  }
  return req;
});

API.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response && error.response.status === 401) {
      // Token is invalid or expired
      localStorage.removeItem('adminToken');
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);

export default API;
