import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { ToastContainer } from 'react-toastify';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import 'react-toastify/dist/ReactToastify.css';

import AdminLayout from './layouts/AdminLayout';
import SignIn from './pages/SignIn';
import Dashboard from './pages/Dashboard';
import Realtime from './pages/Realtime';
import ProfessionalsManagement from './pages/professionals/ProfessionalsManagement';
import RevenueAnalytics from './pages/RevenueAnalytics';
import UserAnalytics from './pages/UserAnalytics';
import AppointmentIntelligence from './pages/AppointmentIntelligence';
import ProfessionalPerformance from './pages/ProfessionalPerformance';
import GeographicIntelligence from './pages/GeographicIntelligence';
import FounderAI from './pages/FounderAI';

// Phase 3 Pages
import Patient360 from './pages/Patient360';
import FinanceExplorer from './pages/FinanceExplorer';
import OperationalIntelligence from './pages/OperationalIntelligence';

// Phase 4 Pages
import TicketDashboard from './pages/TicketDashboard';
import ContentHub from './pages/ContentHub';
import BroadcastCenter from './pages/BroadcastCenter';
import CommandCenter from './pages/CommandCenter';
import RoleManagement from './pages/RoleManagement';

// Phase 5 Pages
import FounderOS from './pages/FounderOS';
import MedicalOpsCenter from './pages/MedicalOpsCenter';
import ComplianceExplorer from './pages/ComplianceExplorer';
import FraudEngine from './pages/FraudEngine';

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      refetchOnWindowFocus: false,
      staleTime: 5 * 60 * 1000,
    },
  },
});

function App() {
  const isAuthenticated = !!localStorage.getItem('adminToken');

  return (
    <QueryClientProvider client={queryClient}>
      <BrowserRouter>
        <ToastContainer position="top-right" autoClose={3000} theme="colored" />
        <Routes>
          <Route path="/login" element={isAuthenticated ? <Navigate to="/dashboard" /> : <SignIn />} />
          
          <Route path="/" element={isAuthenticated ? <AdminLayout /> : <Navigate to="/login" />}>
            <Route index element={<Navigate to="/dashboard" />} />
            <Route path="dashboard" element={<Dashboard />} />
            <Route path="realtime" element={<Realtime />} />
            
            <Route path="analytics" element={<RevenueAnalytics />} />
            <Route path="user-analytics" element={<UserAnalytics />} />
            <Route path="appointments" element={<AppointmentIntelligence />} />
            <Route path="leaderboard" element={<ProfessionalPerformance />} />
            <Route path="geography" element={<GeographicIntelligence />} />
            <Route path="insights" element={<FounderAI />} />
            
            <Route path="patient-360/:patientId" element={<Patient360 />} />
            <Route path="patient-360" element={<Patient360 />} />
            <Route path="finance-explorer" element={<FinanceExplorer />} />
            <Route path="ops-intelligence" element={<OperationalIntelligence />} />

            <Route path="support" element={<TicketDashboard />} />
            <Route path="content-hub" element={<ContentHub />} />
            <Route path="broadcasts" element={<BroadcastCenter />} />
            <Route path="founder-command" element={<CommandCenter />} />
            <Route path="roles" element={<RoleManagement />} />

            <Route path="founder-os" element={<FounderOS />} />
            <Route path="medical-ops" element={<MedicalOpsCenter />} />
            <Route path="compliance" element={<ComplianceExplorer />} />
            <Route path="fraud-engine" element={<FraudEngine />} />

            <Route path="professionals" element={<ProfessionalsManagement />} />
            <Route path="*" element={<Navigate to="/dashboard" replace />} />
          </Route>
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </BrowserRouter>
    </QueryClientProvider>
  );
}

export default App;
