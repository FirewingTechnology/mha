'use client';

import { useState } from 'react';
import { motion } from 'framer-motion';
import { Briefcase, GraduationCap, Heart, Building2, User } from 'lucide-react';

const ROLES = [
  { id: 'student', label: 'Student', icon: GraduationCap },
  { id: 'professional', label: 'Working Professional', icon: Briefcase },
  { id: 'parent', label: 'Parent', icon: Heart },
  { id: 'corporate', label: 'Corporate HR', icon: Building2 },
  { id: 'expert', label: 'Healthcare Provider', icon: User },
];

export function RoleSelector({ onRoleSelect }: { onRoleSelect: (role: string) => void }) {
  const [selectedRole, setSelectedRole] = useState<string | null>(null);

  const handleSelect = (roleId: string) => {
    setSelectedRole(roleId);
    onRoleSelect(roleId);
  };

  return (
    <div className="w-full max-w-4xl mx-auto py-8 px-4">
      <div className="text-center mb-6">
        <h3 className="text-sm font-semibold text-brand-accent uppercase tracking-widest mb-2">Personalize Your Experience</h3>
        <p className="text-muted-foreground text-sm">Select your profile to see how NIVARA can help you specifically.</p>
      </div>

      <div className="flex flex-wrap justify-center gap-3">
        {ROLES.map((role) => {
          const isSelected = selectedRole === role.id;
          return (
            <motion.button
              key={role.id}
              whileHover={{ scale: 1.05 }}
              whileTap={{ scale: 0.95 }}
              onClick={() => handleSelect(role.id)}
              className={`flex items-center gap-2 px-5 py-3 rounded-full border transition-all ${
                isSelected
                  ? 'bg-brand-primary border-brand-accent text-foreground shadow-[0_0_20px_rgba(45,212,191,0.3)]'
                  : 'bg-foreground/5 border-foreground/10 text-secondary-foreground hover:bg-foreground/10 hover:border-foreground/20'
              }`}
            >
              <role.icon className={`w-4 h-4 ${isSelected ? 'text-brand-accent' : 'opacity-70'}`} />
              <span className="text-sm font-medium">{role.label}</span>
            </motion.button>
          );
        })}
      </div>
    </div>
  );
}
