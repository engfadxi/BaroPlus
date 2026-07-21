import React, { useState, useEffect, useRef } from 'react';
import {
  Download, Plus, Building, Terminal, AlertCircle, Globe,
  TrendingUp, MapPin, Edit, MoreVertical, RefreshCw, SlidersHorizontal,
  ChevronLeft, ChevronRight, AlertTriangle, FileText, Clock, Headset,
  ChevronRight as ChevronRightSm, School, Landmark, Search, Check,
  BarChart2, Zap, BookOpen, Award
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { getUniversities } from '../services/adminApi';

/* ─── BaroPlus Design Tokens (matching Flutter mobile app) ─── */
const PRIMARY         = '#00246f';
const PRIMARY_CONT    = '#1e3b8a';
const ON_PRIMARY_CONT = '#90a9ff';
const SECONDARY       = '#316b71';
const SEC_CONT        = '#b0eaf1';
const ON_SEC_CONT     = '#0c4e55';
const TERTIARY        = '#350083';
const TERT_CONT       = '#4f05b8';
const ERROR           = '#ba1a1a';
const ERR_CONT        = '#ffdad6';
const SURFACE         = '#faf8ff';
const SURF_CONT       = '#eeedf4';
const SURF_CONT_HIGH  = '#e9e7ef';
const SURF_CONT_LOW   = '#f4f3fa';
const ON_SURFACE      = '#1a1b21';
const ON_SURF_VAR     = '#444651';
const OUTLINE         = '#757682';
const OUT_VARIANT     = '#c5c6d3';

const AVATAR_PALETTES: [string, string][] = [
  ['#dbeafe', PRIMARY],
  ['#b0eaf1', SECONDARY],
  ['#e9d5ff', TERTIARY],
  ['#ffd6a5', '#c05621'],
  ['#dcfce7', '#166534'],
];

const glassCard: React.CSSProperties = {
  background: 'rgba(255,255,255,0.82)',
  backdropFilter: 'blur(8px)',
  border: `1px solid ${OUT_VARIANT}`,
  borderRadius: 16,
  boxShadow: '0 2px 12px rgba(0,36,111,0.06)',
};

export const UniversitiesPage = () => {
  const navigate = useNavigate();
  const [hoveredRow, setHoveredRow] = useState<string | null>(null);
  const [apiUniversities, setApiUniversities] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [debouncedSearch, setDebouncedSearch] = useState('');
  const searchTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);

  const handleSearchChange = (val: string) => {
    setSearchTerm(val);
    if (searchTimerRef.current) clearTimeout(searchTimerRef.current);
    searchTimerRef.current = setTimeout(() => setDebouncedSearch(val), 500);
  };

  useEffect(() => {
    const fetchData = async () => {
      setLoading(true);
      try {
        const res = await getUniversities(debouncedSearch ? { search: debouncedSearch } : undefined);
        setApiUniversities(res.data.results || []);
        setTotalCount(res.data.count || 0);
      } catch (e) {
        console.error(e);
      } finally {
        setLoading(false);
      }
    };
    fetchData();
  }, [debouncedSearch]);

  const buildInstitutions = () => {
    const source = apiUniversities.length > 0 ? apiUniversities : [];
    return source.map((u, i) => {
      const [avatarBg, avatarColor] = AVATAR_PALETTES[i % AVATAR_PALETTES.length];
      const initials = u.name.split(' ').map((w: string) => w[0]).slice(0, 2).join('').toUpperCase();
      const isVerified = u.is_verified;
      return {
        initials,
        name: u.name,
        shortName: u.short_name || initials,
        id: `UN-${u.id}`,
        programs: 'N/A',
        type: `${u.type?.charAt(0).toUpperCase()}${u.type?.slice(1) || 'Unknown'} University`,
        location: [u.city, u.country].filter(Boolean).join(', ') || '—',
        apps: u.acceptance_rate ? `${u.acceptance_rate}% Acceptance` : '—',
        status: isVerified ? 'Verified' : 'Pending',
        statusColor: isVerified ? '#166534' : '#92400e',
        statusBg: isVerified ? '#dcfce7' : '#fef3c7',
        borderColor: isVerified ? '#86efac' : '#fde68a',
        dotColor: isVerified ? '#22c55e' : '#f59e0b',
        avatarBg,
        avatarColor,
      };
    });
  };

  const institutions = buildInstitutions();
  const filtered = institutions; // filtering is now server-side

  return (
    <div style={{ maxWidth: 1440, margin: '0 auto', display: 'flex', flexDirection: 'column', minHeight: 'calc(100vh - 64px)', background: SURFACE }}>

      {/* ── Breadcrumb ── */}
      <div style={{ padding: '24px 32px 0', display: 'flex', alignItems: 'center', gap: 8, fontSize: 11, fontWeight: 700, color: ON_SURF_VAR, letterSpacing: '0.05em', textTransform: 'uppercase' }}>
        <Landmark style={{ width: 14, height: 14, color: OUTLINE }} />
        <span style={{ color: OUTLINE }}>Portal</span>
        <ChevronRightSm style={{ width: 14, height: 14, color: OUT_VARIANT }} />
        <span style={{ color: PRIMARY, fontFamily: 'Lexend, sans-serif' }}>University Management</span>
      </div>

      <div style={{ flex: 1, padding: '24px 32px 60px' }}>

        {/* ── Hero Header ── */}
        <div style={{ marginBottom: 32 }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: 16 }}>
            <div>
              <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 8 }}>
                <div style={{ width: 36, height: 36, borderRadius: 10, background: PRIMARY_CONT, display: 'flex', alignItems: 'center', justifyContent: 'center', boxShadow: `0 4px 12px rgba(0,36,111,0.25)` }}>
                  <School style={{ width: 18, height: 18, color: ON_PRIMARY_CONT }} />
                </div>
                <span style={{ fontSize: 10, fontWeight: 700, color: SECONDARY, textTransform: 'uppercase', letterSpacing: '0.12em', fontFamily: 'Lexend, sans-serif' }}>
                  University Portal
                </span>
              </div>
              <h1 style={{ fontSize: 32, fontWeight: 900, color: PRIMARY, letterSpacing: '-0.02em', margin: '0 0 8px', fontFamily: 'Lexend, sans-serif', lineHeight: 1.2 }}>
                University Management
              </h1>
              <p style={{ fontSize: 13, color: ON_SURF_VAR, maxWidth: 580, lineHeight: 1.6, margin: 0 }}>
                Oversee institutional profiles, verify academic programs, and streamline student admissions from a centralized hub.
              </p>
            </div>
            <div style={{ display: 'flex', gap: 10 }}>
              <button
                style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 16px', borderRadius: 10, border: `1px solid ${OUT_VARIANT}`, background: SURFACE, color: ON_SURFACE, fontSize: 13, fontWeight: 600, cursor: 'pointer', fontFamily: 'Lexend, sans-serif', transition: 'all 0.15s' }}
                onMouseEnter={e => { (e.currentTarget as HTMLElement).style.background = SURF_CONT; (e.currentTarget as HTMLElement).style.borderColor = PRIMARY; }}
                onMouseLeave={e => { (e.currentTarget as HTMLElement).style.background = SURFACE; (e.currentTarget as HTMLElement).style.borderColor = OUT_VARIANT; }}
              >
                <Download style={{ width: 16, height: 16 }} /> Export CSV
              </button>
              <button
                onClick={() => navigate('/add-institution')}
                style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 18px', borderRadius: 10, border: 'none', background: PRIMARY, color: '#fff', fontSize: 13, fontWeight: 700, cursor: 'pointer', fontFamily: 'Lexend, sans-serif', boxShadow: `0 4px 14px rgba(0,36,111,0.3)`, transition: 'all 0.15s' }}
                onMouseEnter={e => { (e.currentTarget as HTMLElement).style.opacity = '0.9'; (e.currentTarget as HTMLElement).style.transform = 'translateY(-1px)'; }}
                onMouseLeave={e => { (e.currentTarget as HTMLElement).style.opacity = '1'; (e.currentTarget as HTMLElement).style.transform = 'translateY(0)'; }}
              >
                <Plus style={{ width: 16, height: 16 }} /> Add Institution
              </button>
            </div>
          </div>
        </div>

        {/* ── Stats Bento Grid ── */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 20, marginBottom: 32 }}>

          <StatCard
            icon={<Building style={{ width: 20, height: 20, color: PRIMARY }} />}
            iconBg={SEC_CONT}
            label="Total Universities"
            value={loading ? '...' : String(totalCount || institutions.length)}
            badge="+4.2%"
            badgeUp
          />
          <StatCard
            icon={<BookOpen style={{ width: 20, height: 20, color: SECONDARY }} />}
            iconBg={SEC_CONT}
            label="Active Programs"
            value="18,502"
            badge="+12.8%"
            badgeUp
          />
          <StatCard
            icon={<AlertCircle style={{ width: 20, height: 20, color: ERROR }} />}
            iconBg={ERR_CONT}
            label="Pending Applications"
            value="3,219"
            badge="Urgent"
            badgeError
          />
          {/* Hero bento tile */}
          <div style={{ background: `linear-gradient(135deg, ${PRIMARY_CONT} 0%, ${PRIMARY} 100%)`, padding: 20, borderRadius: 16, position: 'relative', overflow: 'hidden', color: '#fff', display: 'flex', flexDirection: 'column', justifyContent: 'space-between', boxShadow: `0 8px 24px rgba(0,36,111,0.3)` }}>
            <div style={{ position: 'absolute', right: -24, bottom: -24, opacity: 0.12 }}>
              <Globe style={{ width: 120, height: 120 }} />
            </div>
            <div style={{ position: 'relative', zIndex: 1 }}>
              <span style={{ fontSize: 9, fontWeight: 800, textTransform: 'uppercase', letterSpacing: '0.18em', background: 'rgba(255,255,255,0.15)', padding: '3px 8px', borderRadius: 4, fontFamily: 'Lexend, sans-serif' }}>Global Impact</span>
            </div>
            <div style={{ position: 'relative', zIndex: 1, marginTop: 16 }}>
              <p style={{ fontSize: 28, fontWeight: 900, margin: '0 0 4px', lineHeight: 1, fontFamily: 'Lexend, sans-serif' }}>42 Countries</p>
              <p style={{ fontSize: 11, fontWeight: 500, margin: 0, opacity: 0.75 }}>International Partners Network</p>
            </div>
          </div>
        </div>

        {/* ── Search & Filter + Table Panel ── */}
        <div style={{ ...glassCard, marginBottom: 32, overflow: 'hidden' }}>

          {/* Search & Filters Row */}
          <div style={{ padding: '20px 24px', borderBottom: `1px solid ${OUT_VARIANT}`, display: 'flex', alignItems: 'center', gap: 16, flexWrap: 'wrap' }}>
            {/* Search */}
            <div style={{ position: 'relative', flex: 1, minWidth: 200 }}>
              <Search style={{ position: 'absolute', left: 12, top: '50%', transform: 'translateY(-50%)', width: 16, height: 16, color: OUTLINE }} />
              <input
                type="text"
                placeholder="Search university or city..."
                value={searchTerm}
                onChange={e => handleSearchChange(e.target.value)}
                style={{ width: '100%', padding: '9px 12px 9px 38px', background: SURF_CONT_LOW, border: `1px solid ${OUT_VARIANT}`, borderRadius: 10, fontSize: 13, color: ON_SURFACE, outline: 'none', fontFamily: 'Lexend, sans-serif', boxSizing: 'border-box', transition: 'border-color 0.15s' }}
                onFocus={e => (e.target as HTMLInputElement).style.borderColor = PRIMARY}
                onBlur={e => (e.target as HTMLInputElement).style.borderColor = OUT_VARIANT}
              />
            </div>
            <FilterSelect label="Type" options={['All Types', 'Public', 'Private']} />
            <FilterSelect label="Status" options={['All Status', 'Verified', 'Pending']} />
            <FilterSelect label="Region" options={['Global', 'Africa', 'Asia', 'Europe']} />
            <div style={{ display: 'flex', gap: 6 }}>
              <IconBtn icon={<RefreshCw style={{ width: 16, height: 16 }} />} onClick={() => {}} />
              <IconBtn icon={<SlidersHorizontal style={{ width: 16, height: 16 }} />} onClick={() => {}} />
            </div>
          </div>

          {/* Table */}
          <div style={{ overflowX: 'auto' }}>
            <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left' }}>
              <thead>
                <tr style={{ background: SURF_CONT_LOW, borderBottom: `1px solid ${OUT_VARIANT}` }}>
                  {['Institution', 'Programs', 'Type', 'Region', 'Apps / Rate', 'Status', 'Actions'].map((h, i) => (
                    <th key={h} style={{ padding: '14px 20px', fontSize: 10, fontWeight: 700, color: ON_SURF_VAR, textTransform: 'uppercase', letterSpacing: '0.08em', fontFamily: 'Lexend, sans-serif', textAlign: i === 6 ? 'right' : 'left' }}>{h}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {loading ? (
                  <tr><td colSpan={7} style={{ textAlign: 'center', padding: 48, color: ON_SURF_VAR }}>
                    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 10 }}>
                      <div style={{ width: 20, height: 20, border: `2px solid ${OUT_VARIANT}`, borderTopColor: PRIMARY, borderRadius: '50%', animation: 'spin 0.8s linear infinite' }} />
                      Loading universities...
                    </div>
                  </td></tr>
                ) : filtered.length === 0 ? (
                  <tr><td colSpan={7} style={{ textAlign: 'center', padding: 48, color: ON_SURF_VAR }}>
                    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
                      <Building style={{ width: 40, height: 40, color: OUT_VARIANT }} />
                      <span style={{ fontSize: 14, fontWeight: 600 }}>No universities found.</span>
                      <span style={{ fontSize: 12, color: OUTLINE }}>Try adjusting your search or filters.</span>
                    </div>
                  </td></tr>
                ) : filtered.map((inst, i) => (
                  <tr key={inst.id}
                    onMouseEnter={() => setHoveredRow(inst.id)}
                    onMouseLeave={() => setHoveredRow(null)}
                    style={{ borderBottom: i < filtered.length - 1 ? `1px solid ${SURF_CONT_HIGH}` : 'none', background: hoveredRow === inst.id ? `rgba(0,36,111,0.025)` : 'transparent', transition: 'background 0.15s', cursor: 'pointer' }}
                  >
                    {/* Institution */}
                    <td style={{ padding: '18px 20px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 14 }}>
                        <div style={{ width: 44, height: 44, borderRadius: 12, background: inst.avatarBg, color: inst.avatarColor, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 15, fontWeight: 900, fontFamily: 'Lexend, sans-serif', flexShrink: 0 }}>
                          {inst.initials}
                        </div>
                        <div>
                          <div style={{ fontSize: 14, fontWeight: 700, color: hoveredRow === inst.id ? PRIMARY : ON_SURFACE, fontFamily: 'Lexend, sans-serif', transition: 'color 0.15s' }}>{inst.name}</div>
                          <div style={{ fontSize: 11, color: OUTLINE, fontFamily: 'monospace', marginTop: 3 }}>ID: {inst.id}</div>
                        </div>
                      </div>
                    </td>
                    <td style={{ padding: '18px 20px' }}><span style={{ fontSize: 13, fontWeight: 700, color: PRIMARY, fontFamily: 'Lexend, sans-serif' }}>{inst.programs}</span></td>
                    <td style={{ padding: '18px 20px' }}>
                      <span style={{ fontSize: 11, fontWeight: 600, color: ON_SURF_VAR, background: SURF_CONT, padding: '4px 10px', borderRadius: 8, fontFamily: 'Lexend, sans-serif' }}>{inst.type}</span>
                    </td>
                    <td style={{ padding: '18px 20px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 13, fontWeight: 500, color: ON_SURFACE }}>
                        <MapPin style={{ width: 14, height: 14, color: OUTLINE, flexShrink: 0 }} /> {inst.location}
                      </div>
                    </td>
                    <td style={{ padding: '18px 20px', fontSize: 13, fontWeight: 700, color: ON_SURFACE }}>{inst.apps}</td>
                    <td style={{ padding: '18px 20px' }}>
                      <span style={{ padding: '4px 10px', background: inst.statusBg, color: inst.statusColor, fontSize: 11, fontWeight: 700, borderRadius: 99, display: 'inline-flex', alignItems: 'center', gap: 5, border: `1px solid ${inst.borderColor}`, fontFamily: 'Lexend, sans-serif' }}>
                        <span style={{ width: 6, height: 6, borderRadius: '50%', background: inst.dotColor, flexShrink: 0 }} />
                        {inst.status}
                      </span>
                    </td>
                    <td style={{ padding: '18px 20px', textAlign: 'right' }}>
                      <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 4, opacity: hoveredRow === inst.id ? 1 : 0, transition: 'opacity 0.2s' }}>
                        <IconBtn icon={<Edit style={{ width: 16, height: 16 }} />} onClick={() => {}} />
                        <IconBtn icon={<MoreVertical style={{ width: 16, height: 16 }} />} onClick={() => {}} />
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* Pagination */}
          <div style={{ padding: '16px 24px', borderTop: `1px solid ${OUT_VARIANT}`, display: 'flex', justifyContent: 'space-between', alignItems: 'center', background: SURFACE }}>
            <p style={{ fontSize: 13, color: ON_SURF_VAR, margin: 0, fontFamily: 'Lexend, sans-serif' }}>
              Showing <span style={{ fontWeight: 700, color: ON_SURFACE }}>{filtered.length}</span> of <span style={{ fontWeight: 700, color: ON_SURFACE }}>{loading ? '...' : totalCount || institutions.length}</span> institutions
            </p>
            <div style={{ display: 'flex', gap: 6, alignItems: 'center' }}>
              <PagBtn label={<ChevronLeft style={{ width: 16, height: 16 }} />} disabled />
              <PagBtn label="1" active />
              <PagBtn label="2" />
              <PagBtn label="3" />
              <span style={{ padding: '0 4px', color: OUTLINE, fontWeight: 700 }}>…</span>
              <PagBtn label={Math.max(1, Math.ceil((totalCount || institutions.length) / 10)).toString()} />
              <PagBtn label={<ChevronRight style={{ width: 16, height: 16 }} />} />
            </div>
          </div>
        </div>

        {/* ── Lower Action Area ── */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: 24, marginBottom: 40 }}>

          {/* Application Velocity Chart */}
          <div style={{ ...glassCard, padding: 24 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 28 }}>
              <div>
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 4 }}>
                  <BarChart2 style={{ width: 16, height: 16, color: PRIMARY }} />
                  <h3 style={{ fontSize: 16, fontWeight: 700, color: ON_SURFACE, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Application Velocity</h3>
                </div>
                <p style={{ fontSize: 11, color: ON_SURF_VAR, margin: 0 }}>Monitoring submission rates across the network</p>
              </div>
              <select style={{ fontSize: 12, background: SURF_CONT, border: `1px solid ${OUT_VARIANT}`, padding: '6px 12px', borderRadius: 8, color: PRIMARY, fontWeight: 700, outline: 'none', cursor: 'pointer', fontFamily: 'Lexend, sans-serif' }}>
                <option>Last 30 Days</option>
              </select>
            </div>
            {/* Bar Chart */}
            <div style={{ height: 160, display: 'flex', alignItems: 'flex-end', gap: 10 }}>
              {[40, 65, 55, 85, 70, 95, 100].map((h, i) => (
                <div key={i} style={{ flex: 1, borderRadius: '6px 6px 0 0', height: `${h}%`, background: i === 6 ? PRIMARY : i === 5 ? `rgba(0,36,111,0.55)` : SEC_CONT, transition: 'opacity 0.2s', cursor: 'pointer' }}
                  onMouseEnter={e => (e.currentTarget as HTMLElement).style.opacity = '0.75'}
                  onMouseLeave={e => (e.currentTarget as HTMLElement).style.opacity = '1'}
                />
              ))}
            </div>
            <div style={{ display: 'flex', justifyContent: 'space-between', marginTop: 12, fontSize: 10, fontWeight: 700, color: ON_SURF_VAR, textTransform: 'uppercase', letterSpacing: '0.08em', fontFamily: 'Lexend, sans-serif' }}>
              {['W1', 'W2', 'W3', 'W4', 'W5', 'W6', <span style={{ color: PRIMARY }}>Live</span>].map((l, i) => <span key={i}>{l}</span>)}
            </div>
          </div>

          {/* Compliance Queue */}
          <div style={{ ...glassCard, padding: 24 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 24 }}>
              <div>
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 4 }}>
                  <Zap style={{ width: 16, height: 16, color: SECONDARY }} />
                  <h3 style={{ fontSize: 16, fontWeight: 700, color: ON_SURFACE, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Compliance Queue</h3>
                </div>
                <p style={{ fontSize: 11, color: ON_SURF_VAR, margin: 0 }}>Critical administrative tasks requiring review</p>
              </div>
              <button style={{ background: 'none', border: 'none', color: PRIMARY, fontSize: 12, fontWeight: 700, cursor: 'pointer', padding: 0, fontFamily: 'Lexend, sans-serif' }}>View All</button>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
              <ComplianceItem icon={<AlertTriangle style={{ width: 18, height: 18 }} />} iconBg={ERR_CONT} iconColor={ERROR} title="License Expiration" sub="King's College London • Due in 2 days" action="Review" actionColor={ERROR} />
              <ComplianceItem icon={<FileText style={{ width: 18, height: 18 }} />} iconBg={`rgba(0,36,111,0.08)`} iconColor={PRIMARY} title="New Program Proposal" sub="ETH Zurich • Data Science MSc" action="Verify" actionColor={PRIMARY} />
              <ComplianceItem icon={<Clock style={{ width: 18, height: 18 }} />} iconBg={SURF_CONT_HIGH} iconColor={ON_SURF_VAR} title="Tuition Update" sub="Univ. of Toronto • International Fees" action="Approve" actionColor={SECONDARY} />
            </div>
          </div>
        </div>

      </div>

      {/* ── Footer ── */}
      <footer style={{ padding: '20px 32px', borderTop: `1px solid ${OUT_VARIANT}`, textAlign: 'center', background: SURFACE }}>
        <p style={{ fontSize: 12, color: OUTLINE, margin: 0, fontFamily: 'Lexend, sans-serif' }}>
          © 2024 BaroPlus Admin Portal • Enterprise Edition v4.2.1
        </p>
      </footer>

      {/* ── FAB Support ── */}
      <div style={{ position: 'fixed', bottom: 32, right: 32, zIndex: 100 }}>
        <button
          style={{ width: 56, height: 56, borderRadius: '50%', background: PRIMARY, color: '#fff', border: `3px solid ${SURFACE}`, display: 'flex', alignItems: 'center', justifyContent: 'center', cursor: 'pointer', boxShadow: `0 8px 32px rgba(0,36,111,0.35)`, transition: 'all 0.2s' }}
          onMouseEnter={e => { (e.currentTarget as HTMLElement).style.transform = 'scale(1.1)'; (e.currentTarget as HTMLElement).style.boxShadow = `0 0 0 6px rgba(0,36,111,0.15), 0 8px 32px rgba(0,36,111,0.35)`; }}
          onMouseLeave={e => { (e.currentTarget as HTMLElement).style.transform = 'scale(1)'; (e.currentTarget as HTMLElement).style.boxShadow = `0 8px 32px rgba(0,36,111,0.35)`; }}
        >
          <Headset style={{ width: 24, height: 24 }} />
        </button>
      </div>

    </div>
  );
};

/* ──────────────────── Sub-components ──────────────────── */

const StatCard = ({ icon, iconBg, label, value, badge, badgeUp, badgeError }: {
  icon: React.ReactNode; iconBg: string; label: string; value: string;
  badge: string; badgeUp?: boolean; badgeError?: boolean;
}) => (
  <div style={{ ...glassCard, padding: 20, borderRadius: 14 }}>
    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 16 }}>
      <div style={{ width: 40, height: 40, borderRadius: 10, background: iconBg, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>{icon}</div>
      {badgeError ? (
        <span style={{ fontSize: 10, fontWeight: 800, color: ERROR, background: ERR_CONT, padding: '3px 7px', borderRadius: 6, display: 'flex', alignItems: 'center', gap: 4, fontFamily: 'Lexend, sans-serif' }}>
          <AlertCircle style={{ width: 10, height: 10 }} fill="currentColor" /> {badge}
        </span>
      ) : (
        <span style={{ fontSize: 10, fontWeight: 800, color: '#166534', background: '#dcfce7', padding: '3px 7px', borderRadius: 6, display: 'flex', alignItems: 'center', gap: 3, fontFamily: 'Lexend, sans-serif' }}>
          <TrendingUp style={{ width: 10, height: 10 }} /> {badge}
        </span>
      )}
    </div>
    <p style={{ fontSize: 10, fontWeight: 700, color: ON_SURF_VAR, textTransform: 'uppercase', letterSpacing: '0.08em', margin: '0 0 4px', fontFamily: 'Lexend, sans-serif' }}>{label}</p>
    <p style={{ fontSize: 26, fontWeight: 900, color: ON_SURFACE, margin: 0, fontFamily: 'Lexend, sans-serif' }}>{value}</p>
  </div>
);

const FilterSelect = ({ label, options }: { label: string; options: string[] }) => (
  <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
    <label style={{ fontSize: 10, fontWeight: 700, color: ON_SURF_VAR, textTransform: 'uppercase', letterSpacing: '0.08em', fontFamily: 'Lexend, sans-serif' }}>{label}</label>
    <select style={{ padding: '8px 12px', background: SURF_CONT_LOW, border: `1px solid ${OUT_VARIANT}`, borderRadius: 8, fontSize: 13, outline: 'none', cursor: 'pointer', color: ON_SURFACE, fontFamily: 'Lexend, sans-serif' }}>
      {options.map(o => <option key={o}>{o}</option>)}
    </select>
  </div>
);

const IconBtn = ({ icon, onClick }: { icon: React.ReactNode; onClick: () => void }) => (
  <button
    onClick={onClick}
    style={{ padding: 8, borderRadius: 8, border: `1px solid ${OUT_VARIANT}`, background: SURFACE, color: ON_SURF_VAR, cursor: 'pointer', display: 'flex', alignItems: 'center', justifyContent: 'center', transition: 'all 0.15s' }}
    onMouseEnter={e => { (e.currentTarget as HTMLElement).style.background = SURF_CONT; (e.currentTarget as HTMLElement).style.borderColor = PRIMARY; (e.currentTarget as HTMLElement).style.color = PRIMARY; }}
    onMouseLeave={e => { (e.currentTarget as HTMLElement).style.background = SURFACE; (e.currentTarget as HTMLElement).style.borderColor = OUT_VARIANT; (e.currentTarget as HTMLElement).style.color = ON_SURF_VAR; }}
  >{icon}</button>
);

const PagBtn = ({ label, active, disabled }: { label: React.ReactNode; active?: boolean; disabled?: boolean }) => (
  <button
    style={{ width: 36, height: 36, borderRadius: 10, border: active ? 'none' : `1px solid ${OUT_VARIANT}`, background: active ? PRIMARY : SURFACE, color: active ? '#fff' : ON_SURFACE, fontSize: 13, fontWeight: active ? 700 : 500, cursor: disabled ? 'not-allowed' : 'pointer', display: 'flex', alignItems: 'center', justifyContent: 'center', opacity: disabled ? 0.4 : 1, fontFamily: 'Lexend, sans-serif', boxShadow: active ? `0 2px 8px rgba(0,36,111,0.25)` : 'none', transition: 'all 0.15s' }}
    onMouseEnter={e => { if (!active && !disabled) (e.currentTarget as HTMLElement).style.background = SURF_CONT; }}
    onMouseLeave={e => { if (!active && !disabled) (e.currentTarget as HTMLElement).style.background = SURFACE; }}
    disabled={disabled}
  >{label}</button>
);

const ComplianceItem = ({ icon, iconBg, iconColor, title, sub, action, actionColor }: {
  icon: React.ReactNode; iconBg: string; iconColor: string; title: string; sub: string; action: string; actionColor: string;
}) => (
  <div
    style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '14px 16px', border: `1px solid ${OUT_VARIANT}`, borderRadius: 12, cursor: 'pointer', transition: 'all 0.15s', background: SURFACE }}
    onMouseEnter={e => { (e.currentTarget as HTMLElement).style.background = SURF_CONT_LOW; (e.currentTarget as HTMLElement).style.borderColor = PRIMARY; }}
    onMouseLeave={e => { (e.currentTarget as HTMLElement).style.background = SURFACE; (e.currentTarget as HTMLElement).style.borderColor = OUT_VARIANT; }}
  >
    <div style={{ display: 'flex', alignItems: 'center', gap: 14 }}>
      <div style={{ width: 38, height: 38, borderRadius: 10, background: iconBg, color: iconColor, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>{icon}</div>
      <div>
        <p style={{ fontSize: 13, fontWeight: 700, color: ON_SURFACE, margin: 0, fontFamily: 'Lexend, sans-serif' }}>{title}</p>
        <p style={{ fontSize: 11, color: ON_SURF_VAR, margin: '2px 0 0' }}>{sub}</p>
      </div>
    </div>
    <button
      style={{ padding: '5px 14px', fontSize: 11, fontWeight: 700, color: actionColor, background: `${actionColor}15`, border: 'none', borderRadius: 8, cursor: 'pointer', fontFamily: 'Lexend, sans-serif', transition: 'all 0.15s' }}
      onMouseEnter={e => { (e.currentTarget as HTMLElement).style.background = `${actionColor}25`; }}
      onMouseLeave={e => { (e.currentTarget as HTMLElement).style.background = `${actionColor}15`; }}
    >{action}</button>
  </div>
);

export default UniversitiesPage;
