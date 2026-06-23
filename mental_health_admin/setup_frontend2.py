import os

base_dir = r"c:\Users\Lenovo\Downloads\mha\mha\mental_health_admin\src"

# 5. Sidebar.jsx
with open(os.path.join(base_dir, "components", "Sidebar.jsx"), "w") as f:
    f.write("""import React from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import { 
  HomeIcon, 
  UserGroupIcon, 
  ArrowRightOnRectangleIcon, 
  BriefcaseIcon,
  HeartIcon,
  LightBulbIcon,
  SparklesIcon
} from '@heroicons/react/24/outline';

export default function Sidebar() {
  const navigate = useNavigate();
  const handleLogout = () => {
    localStorage.removeItem('adminToken');
    localStorage.removeItem('adminUser');
    navigate('/login');
  };

  const navItems = [
    { name: 'Dashboard', path: '/dashboard', icon: HomeIcon, color: 'text-primary' },
    { name: 'Psychiatrists', path: '/psychiatrists', icon: HeartIcon, color: 'text-primary' },
    { name: 'Counselors', path: '/counselors', icon: UserGroupIcon, color: 'text-accent' },
    { name: 'Mentors', path: '/mentors', icon: LightBulbIcon, color: 'text-secondary' },
    { name: 'Business Coaches', path: '/business-coaches', icon: BriefcaseIcon, color: 'text-status-break' },
    { name: 'Buddies', path: '/buddies', icon: SparklesIcon, color: 'text-status-in-session' },
  ];

  return (
    <div className="w-64 bg-white border-r border-gray-100 min-h-screen flex flex-col shadow-[2px_0_10px_rgba(0,0,0,0.02)]">
      <div className="h-20 flex items-center px-8 border-b border-gray-50">
        <h1 className="text-xl font-bold text-text-main flex items-center gap-2">
          <span className="w-8 h-8 rounded-lg bg-primary/10 text-primary flex items-center justify-center">
            <SparklesIcon className="w-5 h-5" />
          </span>
          Admin Portal
        </h1>
      </div>
      <div className="flex-1 py-6 px-4 space-y-2">
        {navItems.map((item) => (
          <NavLink
            key={item.name}
            to={item.path}
            className={({ isActive }) =>
              `flex items-center gap-3 px-4 py-3 rounded-xl transition-all duration-300 font-medium ${
                isActive 
                  ? 'bg-primary/10 text-primary shadow-[0_4px_10px_rgba(255,107,53,0.1)]' 
                  : 'text-text-muted hover:bg-gray-50 hover:text-text-main'
              }`
            }
          >
            <item.icon className={`w-5 h-5 ${item.color}`} />
            {item.name}
          </NavLink>
        ))}
      </div>
      <div className="p-4 border-t border-gray-50">
        <button 
          onClick={handleLogout}
          className="flex items-center gap-3 px-4 py-3 w-full rounded-xl text-status-break hover:bg-status-break/10 transition-all font-medium"
        >
          <ArrowRightOnRectangleIcon className="w-5 h-5" />
          Logout
        </button>
      </div>
    </div>
  );
}
""")

# 6. AdminLayout.jsx
with open(os.path.join(base_dir, "layouts", "AdminLayout.jsx"), "w") as f:
    f.write("""import React from 'react';
import { Outlet } from 'react-router-dom';
import Sidebar from '../components/Sidebar';

export default function AdminLayout() {
  return (
    <div className="flex min-h-screen bg-bg-light">
      <Sidebar />
      <div className="flex-1 flex flex-col">
        <header className="h-20 bg-white border-b border-gray-100 flex items-center px-8 shadow-[0_2px_10px_rgba(0,0,0,0.02)] sticky top-0 z-10">
          <h2 className="text-xl font-semibold text-text-main">Management Dashboard</h2>
        </header>
        <main className="flex-1 p-8 overflow-y-auto">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
""")

# 7. Dashboard.jsx
with open(os.path.join(base_dir, "pages", "Dashboard.jsx"), "w") as f:
    f.write("""import React, { useEffect, useState } from 'react';
import API from '../api/axios';
import { UsersIcon, HeartIcon, BriefcaseIcon, SparklesIcon, LightBulbIcon } from '@heroicons/react/24/outline';

export default function Dashboard() {
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchStats = async () => {
      try {
        const res = await API.get('/api/professionals/stats/summary');
        if (res.data.success) {
          setStats(res.data.stats);
        }
      } catch (err) {
        console.error("Error fetching stats", err);
      } finally {
        setLoading(false);
      }
    };
    fetchStats();
  }, []);

  const cards = [
    { key: 'psychiatrist', label: 'Psychiatrists', icon: HeartIcon, bg: 'bg-primary/10', color: 'text-primary' },
    { key: 'counselor', label: 'Counselors', icon: UsersIcon, bg: 'bg-accent/10', color: 'text-accent' },
    { key: 'mentor', label: 'Mentors', icon: LightBulbIcon, bg: 'bg-secondary/10', color: 'text-secondary' },
    { key: 'business_coach', label: 'Business Coaches', icon: BriefcaseIcon, bg: 'bg-status-break/10', color: 'text-status-break' },
    { key: 'buddy', label: 'Buddies', icon: SparklesIcon, bg: 'bg-status-in-session/10', color: 'text-status-in-session' },
  ];

  if (loading) return <div className="text-center py-20 text-text-muted">Loading metrics...</div>;

  return (
    <div className="space-y-8">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-text-main">Overview</h1>
          <p className="text-text-muted mt-1">Platform professional statistics</p>
        </div>
      </div>
      
      <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-6">
        {cards.map(card => {
          const data = stats?.[card.key] || { total: 0, online: 0 };
          return (
            <div key={card.key} className="card p-6 flex items-center gap-6 hover:shadow-[0_8px_25px_rgba(0,0,0,0.06)] transition-all">
              <div className={`w-16 h-16 rounded-2xl ${card.bg} ${card.color} flex items-center justify-center flex-shrink-0`}>
                <card.icon className="w-8 h-8" />
              </div>
              <div>
                <p className="text-text-muted font-medium mb-1">{card.label}</p>
                <div className="flex items-end gap-3">
                  <h3 className="text-4xl font-bold text-text-main">{data.total}</h3>
                  <span className="text-sm font-medium text-status-online bg-status-online/10 px-2 py-1 rounded-lg mb-1">
                    {data.online} online
                  </span>
                </div>
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
}
""")

# 8. ProfessionalList.jsx
with open(os.path.join(base_dir, "pages", "professionals", "ProfessionalList.jsx"), "w") as f:
    f.write("""import React, { useState, useEffect } from 'react';
import API from '../../api/axios';
import { toast } from 'react-toastify';
import { CheckCircleIcon, XCircleIcon, TrashIcon } from '@heroicons/react/24/outline';

export default function ProfessionalList({ role, title, color }) {
  const [data, setData] = useState([]);
  const [loading, setLoading] = useState(true);

  const fetchData = async () => {
    setLoading(true);
    try {
      const res = await API.get(`/api/professionals/all?role=${role}&limit=100`);
      if (res.data.success) {
        setData(res.data.data);
      }
    } catch (err) {
      toast.error('Failed to load ' + title);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchData();
  }, [role]);

  const handleApprove = async (id, action) => {
    try {
      const res = await API.put('/api/admin/approve-professional', {
        professionalId: id,
        role: role,
        action: action
      });
      if (res.data.success) {
        toast.success(`Successfully ${action}d!`);
        fetchData();
      }
    } catch (err) {
      toast.error(err.response?.data?.message || 'Error processing request');
    }
  };

  const handleDelete = async (id) => {
    if(!window.confirm('Are you sure you want to delete this profile?')) return;
    try {
      // using the generic delete route if it exists, otherwise role specific
      let route = '';
      if(role === 'psychiatrist') route = `/api/doctor/${id}`;
      else route = `/api/counselors/${id}`; // fallback, you may need specific routes

      await API.delete(route);
      toast.success('Deleted successfully');
      fetchData();
    } catch (err) {
      toast.error('Failed to delete');
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <h1 className="text-3xl font-bold text-text-main">{title}</h1>
      </div>

      <div className="card overflow-hidden">
        {loading ? (
          <div className="p-8 text-center text-text-muted">Loading...</div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-bg-light border-b border-gray-100">
                  <th className="p-4 font-semibold text-text-muted text-sm uppercase tracking-wider">Name</th>
                  <th className="p-4 font-semibold text-text-muted text-sm uppercase tracking-wider">Contact</th>
                  <th className="p-4 font-semibold text-text-muted text-sm uppercase tracking-wider">Experience</th>
                  <th className="p-4 font-semibold text-text-muted text-sm uppercase tracking-wider">Status</th>
                  <th className="p-4 font-semibold text-text-muted text-sm uppercase tracking-wider">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-100">
                {data.map((item) => {
                  const id = item.doctorId || item.counselorId || item.mentorId || item.businessCoachId || item.buddyId;
                  const isApproved = item.isApproved;
                  return (
                    <tr key={id} className="hover:bg-gray-50 transition-colors">
                      <td className="p-4">
                        <div className="flex items-center gap-3">
                          <div className={`w-10 h-10 rounded-full bg-${color}/10 text-${color} flex items-center justify-center font-bold`}>
                            {item.firstName?.[0]}{item.lastName?.[0]}
                          </div>
                          <div>
                            <p className="font-semibold text-text-main">{item.firstName} {item.lastName}</p>
                            <p className="text-xs text-text-muted">{item.designation || item.department || 'Professional'}</p>
                          </div>
                        </div>
                      </td>
                      <td className="p-4 text-sm text-text-muted">
                        <p>{item.email}</p>
                        <p>{item.phoneNumber}</p>
                      </td>
                      <td className="p-4 text-sm font-medium text-text-main">
                        {item.experienceYears} Years
                      </td>
                      <td className="p-4">
                        {isApproved ? (
                          <span className="bg-status-online/10 text-status-online px-3 py-1 rounded-full text-xs font-semibold border border-status-online/20">
                            Approved
                          </span>
                        ) : (
                          <span className="bg-status-break/10 text-status-break px-3 py-1 rounded-full text-xs font-semibold border border-status-break/20">
                            Pending
                          </span>
                        )}
                      </td>
                      <td className="p-4">
                        <div className="flex items-center gap-2">
                          {!isApproved ? (
                            <button onClick={() => handleApprove(id, 'approve')} className="p-2 text-secondary hover:bg-secondary/10 rounded-lg transition-colors" title="Approve">
                              <CheckCircleIcon className="w-5 h-5" />
                            </button>
                          ) : (
                            <button onClick={() => handleApprove(id, 'reject')} className="p-2 text-status-break hover:bg-status-break/10 rounded-lg transition-colors" title="Revoke Approval">
                              <XCircleIcon className="w-5 h-5" />
                            </button>
                          )}
                          <button onClick={() => handleDelete(id)} className="p-2 text-text-muted hover:bg-status-break/10 hover:text-status-break rounded-lg transition-colors" title="Delete">
                            <TrashIcon className="w-5 h-5" />
                          </button>
                        </div>
                      </td>
                    </tr>
                  )
                })}
                {data.length === 0 && (
                  <tr>
                    <td colSpan="5" className="p-8 text-center text-text-muted">No records found.</td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}
""")

print("React frontend UI components written successfully.")
