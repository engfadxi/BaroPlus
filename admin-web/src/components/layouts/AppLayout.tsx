import React, { useState } from 'react';
import { Sidebar } from './Sidebar';
import { TopNav } from './TopNav';
import { Outlet } from 'react-router-dom';

const SIDEBAR_WIDTH = 260;

export const AppLayout = () => {
  const [darkMode, setDarkMode] = useState(false);
  const [isCollapsed, setIsCollapsed] = useState(false);

  const currentSidebarWidth = isCollapsed ? 80 : SIDEBAR_WIDTH;

  return (
    <div style={{ display: 'flex', minHeight: '100vh', background: '#F8FAFC' }}>
      <Sidebar isCollapsed={isCollapsed} toggleCollapse={() => setIsCollapsed(!isCollapsed)} />
      <main style={{
        flex: 1,
        display: 'flex',
        flexDirection: 'column',
        minHeight: '100vh',
        marginLeft: `${currentSidebarWidth}px`,
        transition: 'margin-left 0.3s ease',
      }}>
        <TopNav darkMode={darkMode} onToggleDark={() => setDarkMode(!darkMode)} />
        <div style={{ flex: 1, padding: '32px' }}>
          <Outlet />
        </div>
        <footer style={{
          padding: '16px 32px',
          borderTop: '1px solid #E5E7EB',
          textAlign: 'center',
          fontSize: '12px',
          color: '#64748B',
        }}>
          © 2024 BaroPulse Educational Systems. All rights reserved.{' '}
          <strong style={{ fontWeight: 700, color: '#0F172A' }}>v4.8.2-enterprise</strong>
        </footer>
      </main>
    </div>
  );
};
