import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { ToastContainer } from 'react-toastify';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import 'react-toastify/dist/ReactToastify.css';

import AdminLayout from './layouts/AdminLayout';
import SignIn from './pages/SignIn';
import Dashboard from './pages/Dashboard';
import Realtime from './pages/Realtime';
import RevenueAnalytics from './pages/RevenueAnalytics';
import UserAnalytics from './pages/UserAnalytics';
import AppointmentIntelligence from './pages/AppointmentIntelligence';
import ProfessionalPerformance from './pages/ProfessionalPerformance';
import GeographicIntelligence from './pages/GeographicIntelligence';
import FounderAI from './pages/FounderAI';

// User & Professional Hubs
import UserDirectory from './pages/UserDirectory';
import User360 from './pages/User360';
import ProfessionalsHub from './pages/ProfessionalsHub';

// Finance & Operations
import FinanceExplorer from './pages/FinanceExplorer';
import RefundsManager from './pages/RefundsManager';
import AuditLogsViewer from './pages/AuditLogsViewer';
import SafetyCenter from './pages/SafetyCenter';
import EmotionalIntelligence from './pages/EmotionalIntelligence';
import OperationalIntelligence from './pages/OperationalIntelligence';

// Support & Content
import TicketDashboard from './pages/TicketDashboard';
import ContentHub from './pages/ContentHub';
import BroadcastCenter from './pages/BroadcastCenter';
import CommandCenter from './pages/CommandCenter';
import RoleManagement from './pages/RoleManagement';

// Executive OS & Compliance
import FounderOS from './pages/FounderOS';
import MedicalOpsCenter from './pages/MedicalOpsCenter';
import ComplianceExplorer from './pages/ComplianceExplorer';
import FraudEngine from './pages/FraudEngine';

// Live Consultations
import LiveSessionMonitor from './pages/LiveSessionMonitor';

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
            
            {/* Overview */}
            <Route path="dashboard" element={<Dashboard />} />
            <Route path="realtime" element={<Realtime />} />
            <Route path="live-sessions" element={<LiveSessionMonitor />} />
            
            {/* Users & CRM */}
            <Route path="users" element={<UserDirectory />} />
            <Route path="users/:userId" element={<User360 />} />
            <Route path="patient-360/:patientId" element={<User360 />} />
            <Route path="patient-360" element={<UserDirectory />} />
            <Route path="appointments" element={<AppointmentIntelligence />} />
            <Route path="user-analytics" element={<UserAnalytics />} />
            <Route path="geography" element={<GeographicIntelligence />} />
            
            {/* Categorized Professionals */}
            <Route path="psychiatrists" element={<ProfessionalsHub role="psychiatrist" title="Psychiatrists" />} />
            <Route path="counselors" element={<ProfessionalsHub role="counselor" title="Counselors" />} />
            <Route path="mentors" element={<ProfessionalsHub role="mentor" title="Mentors" />} />
            <Route path="buddies" element={<ProfessionalsHub role="buddy" title="Buddies" />} />
            <Route path="professionals" element={<ProfessionalsHub role="psychiatrist" title="Psychiatrists" />} />
            <Route path="leaderboard" element={<ProfessionalPerformance />} />
            
            {/* Finance & Transactions */}
            <Route path="finance-explorer" element={<FinanceExplorer />} />
            <Route path="refunds" element={<RefundsManager />} />
            <Route path="analytics" element={<RevenueAnalytics />} />
            
            {/* Security & Audit */}
            <Route path="safety" element={<SafetyCenter />} />
            <Route path="audit-logs" element={<AuditLogsViewer />} />
            <Route path="fraud-engine" element={<FraudEngine />} />
            <Route path="medical-ops" element={<MedicalOpsCenter />} />
            <Route path="compliance" element={<ComplianceExplorer />} />
            <Route path="ops-intelligence" element={<OperationalIntelligence />} />
            <Route path="roles" element={<RoleManagement />} />

            {/* Support & Content */}
            <Route path="support" element={<TicketDashboard />} />
            <Route path="content-hub" element={<ContentHub />} />
            <Route path="broadcasts" element={<BroadcastCenter />} />

            {/* Executive AI */}
            <Route path="emotion-intelligence" element={<EmotionalIntelligence />} />
            <Route path="insights" element={<FounderAI />} />
            <Route path="founder-command" element={<CommandCenter />} />
            <Route path="founder-os" element={<FounderOS />} />

            <Route path="*" element={<Navigate to="/dashboard" replace />} />
          </Route>
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </BrowserRouter>
    </QueryClientProvider>
  );
}

export default App;
