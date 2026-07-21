import React from 'react';
import { NavLink, useLocation, useNavigate } from 'react-router-dom';
import {
  LayoutDashboard, GraduationCap, Wallet, BookOpen, FileQuestion,
  Landmark, Award, Users, BarChart2, Bell, LineChart, Settings, LogOut,
  ChevronLeft, ChevronRight, School
} from 'lucide-react';

const SIDEBAR_WIDTH = 256;

/* BaroPlus design tokens */
const PRIMARY      = '#00246f';
const PRIMARY_CONT = '#1e3b8a';
const SECONDARY    = '#316b71';
const SEC_CONT     = '#b0eaf1';
const SURFACE      = '#faf8ff';
const SURF_CONT    = '#eeedf4';
const ON_SURF_VAR  = '#444651';
const OUT_VARIANT  = '#c5c6d3';
const OUTLINE      = '#757682';

const navItems = [
  { label: 'Dashboard',         icon: LayoutDashboard, path: '/' },
  { label: 'Academics',         icon: GraduationCap,   path: '/academics' },
  { label: 'Accounts',          icon: Wallet,          path: '/accounts' },
  { label: 'Revision',          icon: BookOpen,        path: '/revision' },
  { label: 'Mock Exams',        icon: FileQuestion,    path: '/mock-exams' },
  { label: 'University Portal', icon: Landmark,        path: '/universities' },
  { label: 'Scholarships',      icon: Award,           path: '/scholarships' },
];

const managementItems = [
  { label: 'Community',           icon: Users,     path: '/community' },
  { label: 'Ranking',             icon: BarChart2, path: '/ranking' },
  { label: 'Notifications',       icon: Bell,      path: '/notifications' },
  { label: 'Reports & Analytics', icon: LineChart, path: '/analytics' },
  { label: 'Settings',            icon: Settings,  path: '/settings' },
];

const NavItem = ({ item, isCollapsed }: { item: (typeof navItems)[0]; isCollapsed: boolean }) => {
  const location = useLocation();
  const isActive = location.pathname === item.path ||
    (item.path !== '/' && location.pathname.startsWith(item.path));

  return (
    <li style={{ marginBottom: 2, padding: '0 10px' }}>
      <NavLink
        to={item.path}
        title={isCollapsed ? item.label : undefined}
        style={{
          position: 'relative',
          display: 'flex',
          alignItems: 'center',
          justifyContent: isCollapsed ? 'center' : 'flex-start',
          padding: isCollapsed ? '11px 0' : '10px 14px',
          borderRadius: 12,
          textDecoration: 'none',
          fontWeight: isActive ? 700 : 500,
          fontSize: '13px',
          color: isActive ? PRIMARY : ON_SURF_VAR,
          background: isActive
            ? `rgba(0,36,111,0.07)`
            : 'transparent',
          transition: 'all 0.15s ease',
          fontFamily: 'Lexend, sans-serif',
        }}
        onMouseEnter={e => {
          if (!isActive) (e.currentTarget as HTMLElement).style.background = SURF_CONT;
        }}
        onMouseLeave={e => {
          if (!isActive) (e.currentTarget as HTMLElement).style.background = 'transparent';
        }}
      >
        {/* Active indicator bar */}
        {isActive && (
          <div style={{
            position: 'absolute', left: 0, top: '25%', bottom: '25%',
            width: 3, background: PRIMARY, borderRadius: '0 3px 3px 0',
          }} />
        )}
        <item.icon style={{
          width: 17, height: 17,
          marginRight: isCollapsed ? 0 : 11,
          color: isActive ? PRIMARY : OUTLINE,
          flexShrink: 0,
          transition: 'color 0.15s',
        }} />
        {!isCollapsed && (
          <span style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
            {item.label}
          </span>
        )}
      </NavLink>
    </li>
  );
};

export const Sidebar = ({ isCollapsed, toggleCollapse }: { isCollapsed: boolean; toggleCollapse: () => void }) => {
  const navigate = useNavigate();

  return (
    <aside style={{
      position: 'fixed', inset: '0 auto 0 0', zIndex: 40,
      width: isCollapsed ? 72 : SIDEBAR_WIDTH,
      display: 'flex', flexDirection: 'column',
      background: SURFACE,
      borderRight: `1px solid ${OUT_VARIANT}`,
      transition: 'width 0.25s cubic-bezier(0.4,0,0.2,1)',
      boxShadow: '2px 0 16px rgba(0,36,111,0.04)',
    }}>

      {/* ── Logo ── */}
      <div style={{
        display: 'flex', alignItems: 'center',
        justifyContent: isCollapsed ? 'center' : 'space-between',
        padding: isCollapsed ? '0 12px' : '0 14px 0 20px',
        height: 72, flexShrink: 0,
        borderBottom: `1px solid ${OUT_VARIANT}`,
      }}>
        <div
          style={{ display: 'flex', alignItems: 'center', gap: 10, cursor: 'pointer' }}
          onClick={() => navigate('/')}
        >
          {/* BaroPlus icon matching mobile */}
          <div style={{
            width: 34, height: 34, borderRadius: 9, background: PRIMARY_CONT,
            display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0,
            boxShadow: '0 3px 10px rgba(0,36,111,0.3)',
          }}>
            <School style={{ width: 17, height: 17, color: '#90a9ff' }} />
          </div>
          {!isCollapsed && (
            <div>
              <div style={{ color: PRIMARY, fontWeight: 900, fontSize: 18, lineHeight: 1.1, letterSpacing: '-0.02em', fontFamily: 'Lexend, sans-serif' }}>
                BaroPlus
              </div>
              <div style={{ color: SECONDARY, fontSize: 9, fontWeight: 700, letterSpacing: '0.14em', textTransform: 'uppercase', marginTop: 2, fontFamily: 'Lexend, sans-serif' }}>
                Admin Portal
              </div>
            </div>
          )}
        </div>

        {/* Collapse button */}
        {!isCollapsed && (
          <button
            onClick={toggleCollapse}
            style={{ background: 'none', border: 'none', cursor: 'pointer', color: OUTLINE, display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 4, borderRadius: 8, transition: 'all 0.15s' }}
            onMouseEnter={e => { (e.currentTarget as HTMLElement).style.background = SURF_CONT; (e.currentTarget as HTMLElement).style.color = PRIMARY; }}
            onMouseLeave={e => { (e.currentTarget as HTMLElement).style.background = 'transparent'; (e.currentTarget as HTMLElement).style.color = OUTLINE; }}
          >
            <ChevronLeft style={{ width: 18, height: 18 }} />
          </button>
        )}
      </div>

      {/* Expand button when collapsed */}
      {isCollapsed && (
        <button
          onClick={toggleCollapse}
          style={{
            position: 'absolute', top: 72 + 16, right: -13, width: 26, height: 26,
            background: SURFACE, border: `1px solid ${OUT_VARIANT}`, borderRadius: '50%',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            cursor: 'pointer', color: PRIMARY, boxShadow: '0 2px 6px rgba(0,36,111,0.15)',
            transition: 'all 0.15s',
          }}
          onMouseEnter={e => { (e.currentTarget as HTMLElement).style.background = PRIMARY; (e.currentTarget as HTMLElement).style.color = '#fff'; }}
          onMouseLeave={e => { (e.currentTarget as HTMLElement).style.background = SURFACE; (e.currentTarget as HTMLElement).style.color = PRIMARY; }}
        >
          <ChevronRight style={{ width: 13, height: 13 }} />
        </button>
      )}

      {/* ── Navigation ── */}
      <nav style={{ flex: 1, overflowY: 'auto', overflowX: 'hidden', padding: '12px 0' }}>

        {/* Main nav */}
        {!isCollapsed && (
          <div style={{ padding: '0 20px 6px', fontSize: 9, fontWeight: 700, color: OUT_VARIANT, textTransform: 'uppercase', letterSpacing: '0.16em', fontFamily: 'Lexend, sans-serif' }}>
            Main
          </div>
        )}
        <ul style={{ listStyle: 'none', marginBottom: 8 }}>
          {navItems.map(item => <NavItem key={item.path} item={item} isCollapsed={isCollapsed} />)}
        </ul>

        <div style={{ height: 1, background: OUT_VARIANT, margin: '8px 16px', opacity: 0.5 }} />

        {/* Management nav */}
        {!isCollapsed && (
          <div style={{ padding: '8px 20px 6px', fontSize: 9, fontWeight: 700, color: OUT_VARIANT, textTransform: 'uppercase', letterSpacing: '0.16em', fontFamily: 'Lexend, sans-serif' }}>
            Management
          </div>
        )}
        <ul style={{ listStyle: 'none' }}>
          {managementItems.map(item => <NavItem key={item.path} item={item} isCollapsed={isCollapsed} />)}
        </ul>
      </nav>

      {/* ── User Profile Footer ── */}
      <div style={{ flexShrink: 0, borderTop: `1px solid ${OUT_VARIANT}`, padding: isCollapsed ? '12px 8px' : '12px 14px' }}>
        <div
          style={{ display: 'flex', alignItems: 'center', justifyContent: isCollapsed ? 'center' : 'flex-start', gap: 10, padding: '8px 10px', borderRadius: 12, cursor: 'pointer', transition: 'background 0.15s' }}
          onMouseEnter={e => (e.currentTarget as HTMLElement).style.background = SURF_CONT}
          onMouseLeave={e => (e.currentTarget as HTMLElement).style.background = 'transparent'}
        >
          {/* Avatar */}
          <div style={{
            width: 36, height: 36, borderRadius: '50%',
            background: `linear-gradient(135deg, ${PRIMARY_CONT}, ${PRIMARY})`,
            color: '#90a9ff',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            fontWeight: 900, fontSize: 14, flexShrink: 0, fontFamily: 'Lexend, sans-serif',
            boxShadow: '0 2px 8px rgba(0,36,111,0.25)',
          }}>A</div>
          {!isCollapsed && (
            <div style={{ minWidth: 0, flex: 1 }}>
              <div style={{ fontSize: 13, fontWeight: 700, color: '#1a1b21', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap', fontFamily: 'Lexend, sans-serif' }}>
                Admin User
              </div>
              <div style={{ fontSize: 11, color: OUTLINE, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                Principal Overseer
              </div>
            </div>
          )}
          {!isCollapsed && <LogOut style={{ width: 15, height: 15, color: OUTLINE, flexShrink: 0 }} />}
        </div>
      </div>
    </aside>
  );
};
