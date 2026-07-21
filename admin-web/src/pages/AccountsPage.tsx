import React, { useState, useEffect, useCallback, useRef } from 'react';
import {
  ShieldCheck, UserPlus, Users, UserCheck, Clock, UserX,
  Search, Filter, Download, ChevronLeft, ChevronRight,
  MoreVertical, Terminal, Home
} from 'lucide-react';
import { useSearchParams } from 'react-router-dom';

import { getUsers, deleteUser } from '../services/adminApi';

const PRIMARY = '#1E3A8A';
const BORDER = '#E2E8F0';
const SURFACE = '#FFFFFF';
const BG = '#F8FAFC';
const TEXT_MUTED = '#64748B';
const TEXT_MAIN = '#0F172A';

// ── Data ─────────────────────────────────────────────────────────────────────

const ROLE_STYLE: Record<string, React.CSSProperties> = {
  'Super Admin': { background: '#EFF6FF', color: PRIMARY },
  'Student':     { background: '#F0FDF4', color: '#166534' },
  'Teacher':     { background: '#FFF7ED', color: '#C2410C' },
};

const STATUS_CONFIG: Record<string, { dot: string; color: string }> = {
  'Active':   { dot: PRIMARY,    color: PRIMARY },
  'Pending':  { dot: '#F59E0B',  color: '#92400E' },
  'Inactive': { dot: '#94A3B8',  color: '#64748B' },
};

// ── Stat Card ─────────────────────────────────────────────────────────────────
const StatCard = ({ icon: Icon, iconBg, iconColor, label, value }:
  { icon: React.ElementType; iconBg: string; iconColor: string; label: string; value: string }) => (
  <div style={{ background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 12, padding: '16px 20px', display: 'flex', alignItems: 'center', gap: 14 }}>
    <div style={{ width: 48, height: 48, borderRadius: 10, background: iconBg, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
      <Icon style={{ width: 22, height: 22, color: iconColor }} />
    </div>
    <div>
      <p style={{ fontSize: 12, color: TEXT_MUTED, marginBottom: 3 }}>{label}</p>
      <p style={{ fontSize: 22, fontWeight: 800, color: TEXT_MAIN, margin: 0, letterSpacing: '-0.01em' }}>{value}</p>
    </div>
  </div>
);

// ── Pagination Btn ────────────────────────────────────────────────────────────
const PgBtn = ({ label, icon, active, disabled, onClick }: {
  label?: string; icon?: React.ReactNode; active?: boolean; disabled?: boolean; onClick: () => void;
}) => (
  <button onClick={onClick} disabled={disabled} style={{
    width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center',
    borderRadius: 6, border: active ? 'none' : `1px solid ${BORDER}`,
    background: active ? PRIMARY : SURFACE, color: active ? '#fff' : TEXT_MUTED,
    fontSize: 12, fontWeight: 700, cursor: disabled ? 'not-allowed' : 'pointer', opacity: disabled ? 0.4 : 1,
  }}>
    {icon ?? label}
  </button>
);

// ── Accounts Page ─────────────────────────────────────────────────────────────
export const AccountsPage = () => {
  const [searchParams] = useSearchParams();
  const [search, setSearch] = useState(searchParams.get('search') || '');
  const [debouncedSearch, setDebouncedSearch] = useState(searchParams.get('search') || '');
  const searchTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const [page, setPage] = useState(1);
  useEffect(() => { setPage(1); }, [debouncedSearch]);

  const handleSearchChange = (val: string) => {
    setSearch(val);
    if (searchTimerRef.current) clearTimeout(searchTimerRef.current);
    searchTimerRef.current = setTimeout(() => setDebouncedSearch(val), 500);
  };
  const [openMenu, setOpenMenu] = useState<number | null>(null);
  const [users, setUsers] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [stats, setStats] = useState({ total: 0, active: 0, pending: 0, inactive: 0 });
  const [loading, setLoading] = useState(true);

  const [error, setError] = useState<string | null>(null);

  const fetchUsers = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const res = await getUsers({ search: debouncedSearch, page });
      setUsers(res.data.results || []);
      setTotalCount(res.data.count || 0);
      
      // Compute stats sequentially to prevent SQLite concurrent connection issues
      const aRes = await getUsers({ is_active: 'true' });
      const iRes = await getUsers({ is_active: 'false' });
      const pRes = await getUsers({ role: 'student' });
      
      setStats({
        total: res.data.count || 0,
        active: aRes.data.count || 0,
        pending: 0, // could map to unverified
        inactive: iRes.data.count || 0,
      });
    } catch (e: any) {
      console.error(e);
      setError(e.response?.data?.detail || e.message || String(e));
    } finally {
      setLoading(false);
    }
  }, [debouncedSearch, page]);

  useEffect(() => { fetchUsers(); }, [fetchUsers]);

  // Map API user to display format
  const AVATAR_COLORS: [string, string][] = [
    ['#EFF6FF', PRIMARY], ['#F0FDF4', '#166534'], ['#FFF7ED', '#C2410C'],
    ['#F5F3FF', '#6D28D9'], ['#FEF2F2', '#B91C1C'],
  ];
  const displayUsers = users.map((u, i) => {
    const [avatarBg, avatarColor] = AVATAR_COLORS[i % AVATAR_COLORS.length];
    const nameParts = u.full_name ? u.full_name.split(' ') : [];
    const initials = nameParts.map((p: string) => p[0]).slice(0, 2).join('').toUpperCase() || (u.email ? u.email[0].toUpperCase() : '?');
    const roleLabel = u.role === 'super_admin' ? 'Super Admin'
      : u.role === 'admin' ? 'Admin'
      : u.role === 'teacher' ? 'Teacher' : 'Student';
    const statusLabel = !u.is_active ? 'Inactive' : u.is_verified ? 'Active' : 'Pending';
    return { ...u, initials, name: u.full_name || u.email, roleLabel, statusLabel, avatarBg, avatarColor };
  });

  const filtered = displayUsers;

  return (
    <div style={{ maxWidth: 1400, margin: '0 auto' }}>

      {/* ── Page Header ── */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: 16, marginBottom: 28 }}>
        <div>
          {/* Breadcrumb */}
          <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 12, color: TEXT_MUTED, marginBottom: 8 }}>
            <Home style={{ width: 13, height: 13 }} />
            <span>Portal</span>
            <span style={{ color: '#CBD5E1' }}>/</span>
            <span style={{ color: PRIMARY, fontWeight: 600 }}>Accounts</span>
          </div>
          <h1 style={{ fontSize: 34, fontWeight: 800, color: PRIMARY, letterSpacing: '-0.02em', margin: 0, lineHeight: 1.15 }}>
            Accounts Management
          </h1>
          <p style={{ fontSize: 14, color: TEXT_MUTED, marginTop: 6 }}>
            Control institutional access and monitor user activity across the portal.
          </p>
        </div>
        <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap' }}>
          <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '9px 18px', borderRadius: 10, border: `1px solid ${BORDER}`, background: SURFACE, color: PRIMARY, fontSize: 13, fontWeight: 600, cursor: 'pointer', fontFamily: 'Inter, sans-serif' }}>
            <ShieldCheck style={{ width: 16, height: 16 }} /> Manage Permissions
          </button>
          <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '9px 18px', borderRadius: 10, border: 'none', background: PRIMARY, color: '#fff', fontSize: 13, fontWeight: 700, cursor: 'pointer', fontFamily: 'Inter, sans-serif', boxShadow: '0 2px 8px rgba(30,58,138,0.25)' }}>
            <UserPlus style={{ width: 16, height: 16 }} /> Invite User
          </button>
        </div>
      </div>

      {/* ── Stats Row ── */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 16, marginBottom: 24 }}>
        <StatCard icon={Users}     iconBg="#EFF6FF" iconColor={PRIMARY}   label="Total Users" value={loading ? '...' : stats.total.toLocaleString()} />
        <StatCard icon={UserCheck} iconBg="#FFF7ED" iconColor="#C2410C"   label="Active"     value={loading ? '...' : stats.active.toLocaleString()} />
        <StatCard icon={Clock}     iconBg="#F0F9FF" iconColor="#0369A1"   label="Pending"     value={loading ? '...' : stats.pending.toLocaleString()} />
        <StatCard icon={UserX}     iconBg="#FEF2F2" iconColor="#B91C1C"   label="Inactive"    value={loading ? '...' : stats.inactive.toLocaleString()} />
      </div>

      {error && (
        <div style={{ padding: 16, background: '#FEE2E2', color: '#B91C1C', borderRadius: 12, marginBottom: 24, fontSize: 14, fontWeight: 600 }}>
          Error fetching users: {error}
        </div>
      )}

      {/* ── Main Table Card ── */}
      <div style={{ background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 14, overflow: 'hidden', marginBottom: 24 }}>

        {/* Toolbar */}
        <div style={{ padding: '18px 22px', borderBottom: `1px solid ${BORDER}`, display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 16, background: '#FAFAFA', flexWrap: 'wrap' }}>
          <div style={{ position: 'relative', maxWidth: 340, flex: 1 }}>
            <Search style={{ position: 'absolute', left: 12, top: '50%', transform: 'translateY(-50%)', width: 16, height: 16, color: TEXT_MUTED }} />
            <input
              value={search} onChange={e => handleSearchChange(e.target.value)}
              placeholder="Filter by name or email..."
              style={{ width: '100%', paddingLeft: 40, paddingRight: 16, paddingTop: 9, paddingBottom: 9, background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 10, fontSize: 13, outline: 'none', fontFamily: 'Inter, sans-serif', color: TEXT_MAIN }}
            />
          </div>
          <div style={{ display: 'flex', gap: 8 }}>
            {[Filter, Download].map((Icon, i) => (
              <button key={i} style={{ padding: 9, border: `1px solid ${BORDER}`, borderRadius: 10, background: SURFACE, cursor: 'pointer', display: 'flex', alignItems: 'center', justifyContent: 'center', color: TEXT_MUTED }}>
                <Icon style={{ width: 17, height: 17 }} />
              </button>
            ))}
          </div>
        </div>

        {/* Table */}
        <div style={{ overflowX: 'auto' }}>
          <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left' }}>
            <thead>
              <tr style={{ background: '#F8FAFC', borderBottom: `1px solid ${BORDER}` }}>
                {['NAME', 'EMAIL', 'ROLE', 'STATUS', 'LAST LOGIN', 'ACTIONS'].map((h, i) => (
                  <th key={h} style={{ padding: '12px 20px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, letterSpacing: '0.06em', whiteSpace: 'nowrap', textAlign: i === 5 ? 'right' : 'left' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: 4 }}>{h}</div>
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {(() => {
                if (loading) {
                  return (
                    <tr><td colSpan={6} style={{ textAlign: 'center', padding: 40, color: TEXT_MUTED }}>Loading users...</td></tr>
                  );
                }
                if (filtered.length === 0) {
                  return (
                    <tr><td colSpan={6} style={{ textAlign: 'center', padding: 40, color: TEXT_MUTED }}>No users found.</td></tr>
                  );
                }
                return filtered.map((user, i) => {
                  const st = STATUS_CONFIG[user.statusLabel] || STATUS_CONFIG['Inactive'];
                  const roleStyle = ROLE_STYLE[user.roleLabel] || ROLE_STYLE['Student'];
                  return (
                    <tr
                      key={user.id}
                      style={{ borderBottom: i < filtered.length - 1 ? `1px solid ${BORDER}` : 'none', transition: 'background 0.1s', cursor: 'pointer' }}
                      onMouseEnter={e => (e.currentTarget.style.background = BG)}
                      onMouseLeave={e => (e.currentTarget.style.background = 'transparent')}
                    >
                      {/* Name */}
                      <td style={{ padding: '14px 20px', whiteSpace: 'nowrap' }}>
                        <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                          <div style={{ width: 34, height: 34, borderRadius: '50%', background: user.avatarBg, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 11, fontWeight: 800, color: user.avatarColor, flexShrink: 0 }}>
                            {user.initials}
                          </div>
                          <span style={{ fontSize: 14, fontWeight: 600, color: user.roleLabel === 'Super Admin' || user.roleLabel === 'Admin' ? PRIMARY : TEXT_MAIN }}>{user.name}</span>
                        </div>
                      </td>
                      <td style={{ padding: '14px 20px', fontSize: 13, color: TEXT_MUTED, whiteSpace: 'nowrap', fontFamily: 'monospace' }}>{user.email}</td>
                      <td style={{ padding: '14px 20px', whiteSpace: 'nowrap' }}>
                        <span style={{ ...roleStyle, padding: '3px 10px', borderRadius: 6, fontSize: 11, fontWeight: 700, letterSpacing: '0.05em', textTransform: 'uppercase' }}>{user.roleLabel}</span>
                      </td>
                      <td style={{ padding: '14px 20px', whiteSpace: 'nowrap' }}>
                        <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
                          <span style={{ width: 8, height: 8, borderRadius: '50%', background: st.dot, flexShrink: 0 }} />
                          <span style={{ fontSize: 12, fontWeight: 600, color: st.color }}>{user.statusLabel}</span>
                        </div>
                      </td>
                      <td style={{ padding: '14px 20px', fontSize: 13, color: TEXT_MUTED, whiteSpace: 'nowrap' }}>
                        {user.date_joined ? new Date(user.date_joined).toLocaleDateString() : '—'}
                      </td>
                      <td style={{ padding: '14px 20px', textAlign: 'right', position: 'relative' }}>
                        <button onClick={e => { e.stopPropagation(); setOpenMenu(openMenu === user.id ? null : user.id); }}
                          style={{ background: 'none', border: 'none', cursor: 'pointer', color: TEXT_MUTED, padding: 6, borderRadius: 6, display: 'inline-flex', alignItems: 'center' }}>
                          <MoreVertical style={{ width: 16, height: 16 }} />
                        </button>
                        {openMenu === user.id && (
                          <div style={{ position: 'absolute', right: 20, top: '100%', zIndex: 50, background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 10, boxShadow: '0 8px 24px rgba(0,0,0,0.08)', padding: 4, minWidth: 160 }}>
                            {['View Profile', 'Edit Role', 'Suspend User'].map((action) => (
                              <button key={action} onClick={() => setOpenMenu(null)} style={{ display: 'block', width: '100%', textAlign: 'left', padding: '8px 12px', background: 'none', border: 'none', borderRadius: 6, fontSize: 13, color: TEXT_MAIN, cursor: 'pointer', fontFamily: 'Inter, sans-serif' }}>{action}</button>
                            ))}
                            <button onClick={async () => { await deleteUser(user.id); setOpenMenu(null); fetchUsers(); }} style={{ display: 'block', width: '100%', textAlign: 'left', padding: '8px 12px', background: 'none', border: 'none', borderRadius: 6, fontSize: 13, color: '#EF4444', fontWeight: 600, cursor: 'pointer', fontFamily: 'Inter, sans-serif' }}>Delete</button>
                          </div>
                        )}
                      </td>
                    </tr>
                  );
                });
              })()}
            </tbody>
      </table>
    </div>

        {/* Pagination */}
        <div style={{ padding: '13px 20px', borderTop: `1px solid ${BORDER}`, background: BG, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <p style={{ fontSize: 13, color: TEXT_MUTED }}>
            Showing <strong style={{ color: TEXT_MAIN }}>page {page}</strong> of <strong style={{ color: TEXT_MAIN }}>{totalCount.toLocaleString()}</strong> results
          </p>
          <div style={{ display: 'flex', gap: 6 }}>
            <PgBtn icon={<ChevronLeft style={{ width: 14, height: 14 }} />} disabled={page === 1} onClick={() => setPage(p => Math.max(1, p - 1))} />
            {(() => {
              const totalPages = Math.max(1, Math.ceil(totalCount / 20));
              const start = Math.max(1, Math.min(page - 2, totalPages - 4));
              const end = Math.min(totalPages, start + 4);
              const pages = [];
              for (let i = start; i <= end; i++) pages.push(i);
              return pages.map(n => <PgBtn key={n} label={String(n)} active={n === page} onClick={() => setPage(n)} />);
            })()}
            <PgBtn icon={<ChevronRight style={{ width: 14, height: 14 }} />} disabled={page >= Math.ceil(totalCount / 20)} onClick={() => setPage(p => Math.min(Math.ceil(totalCount / 20), p + 1))} />
          </div>
        </div>
      </div>

      {/* ── Help Banner ── */}
      <div style={{ background: PRIMARY, borderRadius: 16, padding: '36px 40px', position: 'relative', overflow: 'hidden' }}>
        {/* Background decoration */}
        <div style={{ position: 'absolute', right: 0, top: 0, bottom: 0, width: '35%', background: 'rgba(255,255,255,0.05)', transform: 'skewX(-12deg) translateX(40px)' }} />
        <div style={{ position: 'absolute', right: -30, bottom: -30, fontSize: 160, opacity: 0.06, color: '#fff', userSelect: 'none', lineHeight: 1, fontWeight: 900 }}>⚙</div>

        <div style={{ position: 'relative', zIndex: 1, maxWidth: 560 }}>
          <h3 style={{ fontSize: 20, fontWeight: 700, color: '#fff', margin: '0 0 10px', lineHeight: 1.3 }}>
            Need help managing bulk accounts?
          </h3>
          <p style={{ fontSize: 14, color: 'rgba(255,255,255,0.75)', lineHeight: 1.7, marginBottom: 24 }}>
            Our enterprise migration tools allow you to import entire CSV files of students and faculty in seconds. Automate roles and initial passwords with ease.
          </p>
          <button style={{ display: 'inline-flex', alignItems: 'center', gap: 8, padding: '10px 22px', borderRadius: 100, background: 'rgba(255,255,255,0.15)', border: '1px solid rgba(255,255,255,0.25)', color: '#fff', fontSize: 13, fontWeight: 700, cursor: 'pointer', fontFamily: 'Inter, sans-serif', backdropFilter: 'blur(4px)' }}>
            <Terminal style={{ width: 16, height: 16 }} /> Explore Developer API
          </button>
        </div>
      </div>

    </div>
  );
};

export default AccountsPage;
