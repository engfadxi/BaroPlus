import React from 'react';

const s: React.CSSProperties = {
  flex: 1, padding: 24, minHeight: '60vh',
  display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
};

const PlaceholderPage = ({ title }: { title: string }) => (
  <div style={s}>
    <div style={{ background: '#fff', borderRadius: 16, border: '1px solid #E5E7EB', padding: '48px', textAlign: 'center', maxWidth: 420, boxShadow: '0 2px 8px rgba(0,0,0,0.04)' }}>
      <div style={{ width: 64, height: 64, borderRadius: '50%', background: '#EFF6FF', display: 'flex', alignItems: 'center', justifyContent: 'center', margin: '0 auto 24px' }}>
        <span style={{ fontSize: 28 }}>🔧</span>
      </div>
      <h2 style={{ fontSize: 22, fontWeight: 700, color: '#0F172A', marginBottom: 10 }}>{title}</h2>
      <p style={{ fontSize: 14, color: '#64748B', lineHeight: 1.6 }}>This module is currently under development. Please check back later.</p>
    </div>
  </div>
);

export const AcademicsPage     = () => <PlaceholderPage title="Academics Module" />;
export const AccountsPage      = () => <PlaceholderPage title="Accounts Module" />;
export const MockExamsPage     = () => <PlaceholderPage title="Mock Exams Module" />;
export const UniversitiesPage  = () => <PlaceholderPage title="University Portal" />;
export const ScholarshipsPage  = () => <PlaceholderPage title="Scholarships" />;
export const CommunityPage     = () => <PlaceholderPage title="Community" />;
export const RankingPage       = () => <PlaceholderPage title="Ranking" />;
export const NotificationsPage = () => <PlaceholderPage title="Notifications" />;
export const AnalyticsPage     = () => <PlaceholderPage title="Reports & Analytics" />;
export const SettingsPage      = () => <PlaceholderPage title="Settings" />;
