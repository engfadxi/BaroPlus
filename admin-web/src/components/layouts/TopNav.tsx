import React, { useState } from 'react';
import { Search, Bell, Moon, Sun, User, Settings, LogOut } from 'lucide-react';
import { useAuth } from '../../contexts/AuthContext';
import { useNavigate } from 'react-router-dom';

/* BaroPlus design tokens */
const PRIMARY      = '#00246f';
const SECONDARY    = '#316b71';
const SURFACE      = '#faf8ff';
const SURF_CONT    = '#eeedf4';
const ON_SURFACE   = '#1a1b21';
const ON_SURF_VAR  = '#444651';
const OUT_VARIANT  = '#c5c6d3';
const OUTLINE      = '#757682';

export const TopNav = ({ darkMode, onToggleDark }: { darkMode: boolean; onToggleDark: () => void }) => {
  const { logout } = useAuth();
  const navigate = useNavigate();
  const [menuOpen, setMenuOpen] = useState(false);
  const [globalSearch, setGlobalSearch] = useState('');

  const handleGlobalSearch = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Enter' && globalSearch.trim()) {
      // Navigate to accounts page with search pre-populated via URL param
      navigate(`/accounts?search=${encodeURIComponent(globalSearch.trim())}`);
      setGlobalSearch('');
    }
  };

  return (
    <header style={{
      position: 'sticky', top: 0, zIndex: 30,
      background: SURFACE, borderBottom: `1px solid ${OUT_VARIANT}`,
      height: 72, padding: '0 32px',
      display: 'flex', alignItems: 'center', justifyContent: 'space-between',
      boxShadow: '0 1px 3px rgba(0,0,0,0.02)',
    }}>
      {/* Search */}
      <div style={{ display: 'flex', alignItems: 'center', gap: 10, background: SURF_CONT, border: `1px solid ${OUT_VARIANT}`, borderRadius: 10, padding: '8px 14px', maxWidth: 420, flex: 1 }}>
        <Search style={{ width: 16, height: 16, color: OUTLINE, flexShrink: 0 }} />
        <input
          type="text"
          value={globalSearch}
          onChange={e => setGlobalSearch(e.target.value)}
          onKeyDown={handleGlobalSearch}
          placeholder="Search students, universities, or reports..."
          style={{ border: 'none', outline: 'none', background: 'transparent', fontSize: 13, color: ON_SURFACE, width: '100%', fontFamily: 'Lexend, sans-serif', fontWeight: 500 }}
        />
      </div>

      {/* Right side */}
      <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginLeft: 16 }}>
        {/* Notifications */}
        <button
          style={{ position: 'relative', background: 'none', border: 'none', cursor: 'pointer', padding: 8, borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', color: ON_SURF_VAR, transition: 'all 0.15s' }}
          onMouseEnter={e => { (e.currentTarget as HTMLElement).style.background = SURF_CONT; (e.currentTarget as HTMLElement).style.color = PRIMARY; }}
          onMouseLeave={e => { (e.currentTarget as HTMLElement).style.background = 'transparent'; (e.currentTarget as HTMLElement).style.color = ON_SURF_VAR; }}
        >
          <div style={{ position: 'absolute', top: 8, right: 8, width: 8, height: 8, background: '#ba1a1a', borderRadius: '50%', border: `2px solid ${SURFACE}` }} />
          <Bell style={{ width: 20, height: 20 }} strokeWidth={1.5} />
        </button>

        {/* Dark Mode */}
        <button
          onClick={onToggleDark}
          style={{ background: 'none', border: 'none', cursor: 'pointer', padding: 8, borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', color: ON_SURF_VAR, transition: 'all 0.15s' }}
          onMouseEnter={e => { (e.currentTarget as HTMLElement).style.background = SURF_CONT; (e.currentTarget as HTMLElement).style.color = PRIMARY; }}
          onMouseLeave={e => { (e.currentTarget as HTMLElement).style.background = 'transparent'; (e.currentTarget as HTMLElement).style.color = ON_SURF_VAR; }}
        >
          {darkMode ? <Sun style={{ width: 20, height: 20 }} strokeWidth={1.5} /> : <Moon style={{ width: 20, height: 20 }} strokeWidth={1.5} />}
        </button>

        <div style={{ width: 1, height: 24, background: OUT_VARIANT, margin: '0 8px' }} />

        {/* Profile */}
        <div style={{ position: 'relative' }}>
          <button
            onClick={() => setMenuOpen(!menuOpen)}
            style={{ display: 'flex', alignItems: 'center', gap: 10, background: 'none', border: 'none', cursor: 'pointer' }}
          >
            <div style={{ textAlign: 'right' }}>
              <div style={{ fontSize: 13, fontWeight: 700, color: ON_SURFACE, lineHeight: 1.2, fontFamily: 'Lexend, sans-serif' }}>Admin Portal</div>
              <div style={{ fontSize: 11, color: OUTLINE, marginTop: 2 }}>Platform Superuser</div>
            </div>
          </button>

          {menuOpen && (
            <div style={{
              position: 'absolute', right: 0, top: '100%', marginTop: 12,
              background: SURFACE, border: `1px solid ${OUT_VARIANT}`, borderRadius: 12,
              boxShadow: '0 8px 24px rgba(0,36,111,0.1)', padding: '6px', width: 180, zIndex: 50,
            }}>
              {[
                { icon: User,     label: 'Profile',  onClick: () => {} },
                { icon: Settings, label: 'Settings', onClick: () => {} },
              ].map(item => (
                <button key={item.label} onClick={item.onClick} style={{ display: 'flex', alignItems: 'center', gap: 10, width: '100%', padding: '9px 12px', background: 'none', border: 'none', borderRadius: 8, cursor: 'pointer', fontSize: 13, color: ON_SURFACE, textAlign: 'left', fontFamily: 'Lexend, sans-serif', transition: 'background 0.15s' }}
                  onMouseEnter={e => { (e.currentTarget as HTMLElement).style.background = SURF_CONT; (e.currentTarget as HTMLElement).style.color = PRIMARY; }}
                  onMouseLeave={e => { (e.currentTarget as HTMLElement).style.background = 'transparent'; (e.currentTarget as HTMLElement).style.color = ON_SURFACE; }}
                >
                  <item.icon style={{ width: 15, height: 15, color: OUTLINE }} />
                  {item.label}
                </button>
              ))}
              <div style={{ height: 1, background: OUT_VARIANT, margin: '4px 0', opacity: 0.5 }} />
              <button onClick={logout} style={{ display: 'flex', alignItems: 'center', gap: 10, width: '100%', padding: '9px 12px', background: 'none', border: 'none', borderRadius: 8, cursor: 'pointer', fontSize: 13, color: '#ba1a1a', fontWeight: 700, textAlign: 'left', fontFamily: 'Lexend, sans-serif', transition: 'background 0.15s' }}
                onMouseEnter={e => { (e.currentTarget as HTMLElement).style.background = '#ffdad6'; }}
                onMouseLeave={e => { (e.currentTarget as HTMLElement).style.background = 'transparent'; }}
              >
                <LogOut style={{ width: 15, height: 15 }} />
                Logout
              </button>
            </div>
          )}
        </div>
      </div>
    </header>
  );
};
