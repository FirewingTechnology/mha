import React, { useState } from 'react';
import ProfessionalList from './ProfessionalList';

export default function ProfessionalsManagement() {
  const [activeTab, setActiveTab] = useState('psychiatrist');

  const tabs = [
    { id: 'psychiatrist', label: 'Psychiatrists', title: 'Psychiatrists', color: 'primary' },
    { id: 'counselor', label: 'Counselors', title: 'Counselors', color: 'accent' },
    { id: 'mentor', label: 'Mentors', title: 'Mentors', color: 'secondary' },
    { id: 'business_coach', label: 'Business Coaches', title: 'Business Coaches', color: 'status-break' },
    { id: 'buddy', label: 'Buddies', title: 'Buddies', color: 'status-in-session' },
  ];

  const activeTabConfig = tabs.find(t => t.id === activeTab);

  return (
    <div className="space-y-6">
      <h1 className="text-3xl font-bold text-white mb-2">Approvals & Management</h1>
      <div className="flex flex-wrap gap-2 border-b border-white/10 pb-4 mb-6">
        {tabs.map(tab => (
          <button
            key={tab.id}
            onClick={() => setActiveTab(tab.id)}
            className={`px-4 py-2 rounded-lg font-semibold transition-colors ${
              activeTab === tab.id 
                ? 'bg-indigo-500/20 text-indigo-400 border border-indigo-500/30' 
                : 'text-slate-400 hover:text-white hover:bg-white/5 border border-transparent'
            }`}
          >
            {tab.label}
          </button>
        ))}
      </div>
      
      <div className="bg-[#0f172a]/60 rounded-[2rem] border border-white/5 p-6 backdrop-blur-xl">
        <ProfessionalList 
          key={activeTabConfig.id} 
          role={activeTabConfig.id} 
          title={activeTabConfig.title} 
          color={activeTabConfig.color} 
        />
      </div>
    </div>
  );
}
