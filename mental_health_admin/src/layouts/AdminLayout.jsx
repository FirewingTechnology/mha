import React from 'react';
import { Outlet } from 'react-router-dom';
import Sidebar from '../components/Sidebar';

export default function AdminLayout() {
  return (
    <div className="flex min-h-screen bg-background">
      <Sidebar />
      <div className="flex-1 flex flex-col min-w-0 ml-64">
        <header className="h-16 bg-background border-b flex items-center px-8 sticky top-0 z-10 shrink-0">
          <div className="flex-1">
            {/* Topbar search, breadcrumbs, or user profile could go here */}
          </div>
        </header>
        <main className="flex-1 p-8 overflow-y-auto">
          <div className="mx-auto max-w-7xl">
            <Outlet />
          </div>
        </main>
      </div>
    </div>
  );
}