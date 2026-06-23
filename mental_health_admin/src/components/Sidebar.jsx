import React from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import { 
  LayoutDashboard,
  Activity,
  LineChart,
  Wallet,
  Users,
  Search,
  CalendarDays,
  TrendingUp,
  Award,
  ShieldCheck,
  Ticket,
  Bell,
  FileText,
  HeartPulse,
  Lock,
  Settings,
  BrainCircuit,
  LogOut,
  BarChart3,
  DollarSign,
  ShieldAlert,
  LifeBuoy,
  Radio,
  Shield,
  Zap,
  CheckCircle,
  Crosshair
} from 'lucide-react';
import { cn } from '../lib/utils';

export default function Sidebar() {
  const navigate = useNavigate();
  const handleLogout = () => {
    localStorage.removeItem('adminToken');
    localStorage.removeItem('adminUser');
    navigate('/login');
  };

  const navGroups = [
    {
      title: "Overview",
      items: [
        { name: 'Executive Dashboard', path: '/dashboard', icon: LayoutDashboard },
        { name: 'Realtime Command Center', path: '/realtime', icon: Activity },
      ]
    },
    {
      title: "Finance & Revenue",
      items: [
        { name: 'Business Analytics', path: '/analytics', icon: LineChart },
        { name: 'Wallet & Transactions', path: '/finance-explorer', icon: Wallet },
      ]
    },
    {
      title: "Users & CRM",
      items: [
        { name: 'User Analytics', path: '/user-analytics', icon: Users },
        { name: 'Geographic Intelligence', path: '/geography', icon: BarChart3 },
        { name: 'Patient 360', path: '/patient-360', icon: Search },
      ]
    },
    {
      title: "Finance & Operations",
      items: [
        { name: 'Medical Ops Center', path: '/medical-ops', icon: Activity },
        { name: 'Finance Explorer', path: '/finance-explorer', icon: DollarSign },
        { name: 'Ops Intelligence', path: '/ops-intelligence', icon: ShieldAlert },
      ]
    },
    {
      title: "Support & Content",
      items: [
        { name: 'Support Tickets', path: '/support', icon: LifeBuoy },
        { name: 'Content Hub', path: '/content-hub', icon: FileText },
        { name: 'Broadcast Center', path: '/broadcasts', icon: Radio },
      ]
    },
    {
      title: "Operations",
      items: [
        { name: 'Appointment Intelligence', path: '/appointments', icon: CalendarDays },
        { name: 'Operational Analytics', path: '/operations', icon: TrendingUp },
      ]
    },
    {
      title: "Professionals",
      items: [
        { name: 'Performance Leaderboard', path: '/leaderboard', icon: Award },
        { name: 'Approvals & Management', path: '/professionals', icon: ShieldCheck },
      ]
    },
    {
      title: "Support & Comms",
      items: [
        { name: 'Support Center', path: '/support', icon: Ticket },
        { name: 'Notification Campaigns', path: '/notifications', icon: Bell },
      ]
    },
    {
      title: "Content",
      items: [
        { name: 'Resource Management', path: '/resources', icon: FileText },
      ]
    },
    {
      title: "System",
      items: [
        { name: 'Monitoring Health', path: '/monitoring', icon: HeartPulse },
        { name: 'Security Center', path: '/security', icon: Lock },
        { name: 'Role Management', path: '/roles', icon: Settings },
      ]
    },
    {
      title: "AI & Reports",
      items: [
        { name: 'AI Insights', path: '/insights', icon: BrainCircuit },
        { name: 'Founder Command', path: '/founder-command', icon: BrainCircuit },
        { name: 'Founder OS', path: '/founder-os', icon: Zap },
      ]
    },
    {
      title: "Security & Compliance",
      items: [
        { name: 'Compliance Center', path: '/compliance', icon: CheckCircle },
        { name: 'Fraud Engine', path: '/fraud-engine', icon: Crosshair },
      ]
    },
    {
      title: "Platform Settings",
      items: [
        { name: 'Role Management', path: '/roles', icon: Shield },
        { name: 'System Settings', path: '/settings', icon: Settings },
      ]
    }
  ];

  return (
    <div className="w-64 bg-card border-r h-screen flex flex-col fixed left-0 top-0 text-foreground shadow-sm">
      <div className="h-16 flex items-center px-6 border-b border-border bg-card">
        <BrainCircuit className="w-6 h-6 text-primary mr-2" />
        <h1 className="text-xl font-bold bg-gradient-to-r from-primary to-accent bg-clip-text text-transparent">
          NIVARA
        </h1>
      </div>

      <div className="px-4 py-3 border-b">
        <div className="relative">
          <Search className="absolute left-2.5 top-2.5 h-4 w-4 text-muted-foreground" />
          <input
            type="text"
            placeholder="Global search..."
            className="w-full bg-muted/50 border-none rounded-md pl-9 pr-4 py-2 text-sm focus:outline-none focus:ring-1 focus:ring-primary transition-all"
            onChange={(e) => {
              // TODO: Implement global search dropdown logic fetching from /api/admin/search?q=
            }}
          />
        </div>
      </div>

      <div className="flex-1 overflow-y-auto py-4 scrollbar-thin scrollbar-thumb-muted">
        {navGroups.map((group, idx) => (
          <div key={idx}>
            <h2 className="px-3 text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">
              {group.title}
            </h2>
            <div className="space-y-1">
              {group.items.map((item) => (
                <NavLink
                  key={item.name}
                  to={item.path}
                  className={({ isActive }) =>
                    cn(
                      "flex items-center gap-3 px-3 py-2 rounded-md text-sm font-medium transition-colors",
                      isActive 
                        ? "bg-secondary text-secondary-foreground" 
                        : "text-muted-foreground hover:bg-secondary/50 hover:text-foreground"
                    )
                  }
                >
                  <item.icon className="w-4 h-4 shrink-0" />
                  <span className="truncate">{item.name}</span>
                </NavLink>
              ))}
            </div>
          </div>
        ))}
      </div>
      
      <div className="p-4 border-t shrink-0">
        <button 
          onClick={handleLogout}
          className="flex items-center gap-3 px-3 py-2 w-full rounded-md text-sm font-medium text-muted-foreground hover:bg-destructive/10 hover:text-destructive transition-colors"
        >
          <LogOut className="w-4 h-4 shrink-0" />
          Logout
        </button>
      </div>
    </div>
  );
}
