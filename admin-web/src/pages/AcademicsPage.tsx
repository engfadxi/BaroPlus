import React, { useState, useEffect } from 'react';
import {
  Upload, Download, Plus, Edit2, Trash2,
  ChevronLeft, ChevronRight, TrendingUp, Building2,
  Wrench, BookOpen, Home
} from 'lucide-react';

import { getSubjects } from '../services/adminApi';

const PRIMARY = '#1E3A8A';
const PRIMARY_BG = '#EFF6FF';
const BORDER = '#E2E8F0';
const BG = '#F8FAFC';
const SURFACE = '#FFFFFF';
const TEXT_MUTED = '#64748B';
const TEXT_MAIN = '#0F172A';

const schools = [
  {
    id: 'SCH-2024-001', name: 'Northside International Academy',
    type: 'K-12 Foundation', enrolled: 1482, maxEnrolled: 2000,
    icon: Building2, iconBg: '#EFF6FF', iconColor: PRIMARY,
    grades: ['G1-G6', 'G7-G12'], status: 'Active',
  },
];

const TABS = ['Subjects', 'Academic Years', 'Grades', 'Class Sections'];

// ── Status Badge ──────────────────────────────────────────────────────────────
const StatusBadge = ({ status }: { status: string }) => {
  const styles: Record<string, React.CSSProperties> = {
    'Active': { background: '#DCFCE7', color: '#166534', dotColor: '#16A34A' } as any,
    'Draft':  { background: '#EFF6FF', color: '#1D4ED8', dotColor: '#3B82F6' } as any,
  };
  const s = styles[status] || styles['Draft'];
  return (
    <span style={{
      display: 'inline-flex', alignItems: 'center', gap: 6,
      padding: '3px 10px', borderRadius: 100, fontSize: 11, fontWeight: 700,
      letterSpacing: '0.05em', textTransform: 'uppercase',
      background: s.background, color: s.color,
    }}>
      <span style={{ width: 6, height: 6, borderRadius: '50%', background: (s as any).dotColor, flexShrink: 0 }} />
      {status}
    </span>
  );
};

// ── Progress Bar ──────────────────────────────────────────────────────────────
const ProgressBar = ({ value, max, color }: { value: number; max: number; color: string }) => (
  <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
    <span style={{ fontSize: 13, fontWeight: 700, color: TEXT_MAIN, minWidth: 36 }}>{value.toLocaleString()}</span>
    <div style={{ width: 88, height: 6, background: '#E2E8F0', borderRadius: 3, overflow: 'hidden', flexShrink: 0 }}>
      <div style={{ width: `${Math.min(100, (value / max) * 100)}%`, height: '100%', background: color, borderRadius: 3 }} />
    </div>
  </div>
);

// ── Academics Page ────────────────────────────────────────────────────────────
export const AcademicsPage = () => {
  const [activeTab, setActiveTab] = useState('Subjects');
  const [currentPage, setCurrentPage] = useState(1);
  const [apiSubjects, setApiSubjects] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetch = async () => {
      try {
        const res = await getSubjects();
        setApiSubjects(res.data.results || []);
        setTotalCount(res.data.count || 0);
      } catch (e) {
        console.error(e);
      } finally {
        setLoading(false);
      }
    };
    if (activeTab === 'Subjects') fetch();
  }, [activeTab]);

  const displaySubjects = apiSubjects.length > 0 ? apiSubjects.map((s, i) => ({
    id: `SUBJ-${s.id}`,
    name: s.name,
    type: 'Academic Subject',
    enrolled: s.enrolled_students || 0,
    maxEnrolled: 5000,
    icon: BookOpen, iconBg: '#F0F9FF', iconColor: '#0369A1',
    grades: s.grades ? s.grades.split(',') : [],
    status: s.is_active ? 'Active' : 'Draft',
  })) : schools;

  const totalPages = 4;

  return (
    <div style={{ maxWidth: 1400, margin: '0 auto' }}>

      {/* ── Page Header ── */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, marginBottom: 28 }}>
        {/* Breadcrumb */}
        <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 12, fontWeight: 500, color: TEXT_MUTED }}>
          <Home style={{ width: 13, height: 13 }} />
          <span>Portal</span>
          <span style={{ color: '#CBD5E1' }}>/</span>
          <span style={{ color: PRIMARY, fontWeight: 600 }}>Academics</span>
        </div>

        {/* Title row */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-end', gap: 16, flexWrap: 'wrap', marginTop: 8 }}>
          <div>
            <h1 style={{ fontSize: 34, fontWeight: 800, color: TEXT_MAIN, letterSpacing: '-0.02em', lineHeight: 1.15, margin: 0 }}>
              Institutional Directory
            </h1>
            <p style={{ fontSize: 14, color: TEXT_MUTED, marginTop: 6 }}>
              Manage global education infrastructure and grade structures.
            </p>
          </div>
          {/* Action Buttons */}
          <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap', alignItems: 'center' }}>
            <button style={outlineBtn}>
              <Upload style={{ width: 16, height: 16 }} /> Bulk Import
            </button>
            <button style={outlineBtn}>
              <Download style={{ width: 16, height: 16 }} /> Export CSV
            </button>
            <button style={primaryBtn}>
              <Plus style={{ width: 16, height: 16 }} /> Add New Subject
            </button>
          </div>
        </div>
      </div>

      {/* ── Main Card ── */}
      <div style={{ background: SURFACE, borderRadius: 14, border: `1px solid ${BORDER}`, overflow: 'hidden', marginBottom: 24 }}>

        {/* Tabs + Filters */}
        <div style={{ display: 'flex', justifyContent: 'space-between', borderBottom: `1px solid ${BORDER}`, flexWrap: 'wrap' }}>
          {/* Tabs */}
          <div style={{ display: 'flex' }}>
            {TABS.map(tab => (
              <button
                key={tab}
                onClick={() => setActiveTab(tab)}
                style={{
                  padding: '14px 22px', fontSize: 14, fontWeight: activeTab === tab ? 700 : 500,
                  color: activeTab === tab ? PRIMARY : TEXT_MUTED,
                  borderBottom: activeTab === tab ? `2px solid ${PRIMARY}` : '2px solid transparent',
                  background: 'none', border: 'none',
                  borderBottomWidth: 2,
                  borderBottomStyle: 'solid',
                  borderBottomColor: activeTab === tab ? PRIMARY : 'transparent',
                  cursor: 'pointer', whiteSpace: 'nowrap',
                  transition: 'all 0.15s',
                }}
              >
                {tab}
              </button>
            ))}
          </div>

          {/* Filters */}
          <div style={{ display: 'flex', alignItems: 'center', gap: 16, padding: '10px 20px', borderLeft: `1px solid ${BORDER}`, background: '#FAFAFA' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
              <span style={{ fontSize: 10, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.1em' }}>YEAR</span>
              <select style={{ border: 'none', background: 'transparent', fontSize: 13, fontWeight: 700, color: TEXT_MAIN, cursor: 'pointer', outline: 'none' }}>
                <option>2023–2024</option>
                <option>2024–2025</option>
              </select>
            </div>
            <div style={{ width: 1, height: 20, background: BORDER }} />
            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
              <span style={{ fontSize: 10, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.1em' }}>TYPE</span>
              <select style={{ border: 'none', background: 'transparent', fontSize: 13, fontWeight: 700, color: TEXT_MAIN, cursor: 'pointer', outline: 'none' }}>
                <option>All Types</option>
                <option>K-12</option>
                <option>Higher Ed</option>
                <option>Vocational</option>
              </select>
            </div>
          </div>
        </div>

        {/* Table */}
        <div style={{ overflowX: 'auto' }}>
          <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left' }}>
            <thead>
              <tr style={{ background: '#F8FAFC', borderBottom: `1px solid ${BORDER}` }}>
                {['SUBJECT NAME & ID', 'TYPE', 'ENROLLED STUDENTS', 'ACTIVE GRADES', 'STATUS', 'ACTIONS'].map(h => (
                  <th key={h} style={{ padding: '12px 20px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, letterSpacing: '0.06em', whiteSpace: 'nowrap' }}>{h}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {loading && activeTab === 'Subjects' ? (
                <tr><td colSpan={6} style={{ textAlign: 'center', padding: 40, color: TEXT_MUTED }}>Loading subjects...</td></tr>
              ) : displaySubjects.length === 0 ? (
                <tr><td colSpan={6} style={{ textAlign: 'center', padding: 40, color: TEXT_MUTED }}>No subjects found.</td></tr>
              ) : displaySubjects.map((school, i) => (
                <tr
                  key={school.id}
                  style={{ borderBottom: i < displaySubjects.length - 1 ? `1px solid ${BORDER}` : 'none', cursor: 'pointer', transition: 'background 0.1s' }}
                  onMouseEnter={e => (e.currentTarget.style.background = '#F8FAFC')}
                  onMouseLeave={e => (e.currentTarget.style.background = 'transparent')}
                >
                  {/* Subject Name & ID */}
                  <td style={{ padding: '16px 20px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                      <div style={{ width: 40, height: 40, borderRadius: 8, background: school.iconBg, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
                        <school.icon style={{ width: 18, height: 18, color: school.iconColor }} />
                      </div>
                      <div>
                        <p style={{ fontSize: 14, fontWeight: 700, color: PRIMARY, margin: 0, lineHeight: 1.4, cursor: 'pointer' }}
                          onMouseEnter={e => (e.currentTarget.style.textDecoration = 'underline')}
                          onMouseLeave={e => (e.currentTarget.style.textDecoration = 'none')}>
                          {school.name}
                        </p>
                        <p style={{ fontSize: 12, color: TEXT_MUTED, margin: '2px 0 0', fontFamily: 'monospace' }}>ID: {school.id}</p>
                      </div>
                    </div>
                  </td>

                  {/* Type */}
                  <td style={{ padding: '16px 20px', fontSize: 14, color: TEXT_MUTED, fontWeight: 500, whiteSpace: 'nowrap' }}>{school.type}</td>

                  {/* Enrolled */}
                  <td style={{ padding: '16px 20px' }}>
                    <ProgressBar value={school.enrolled} max={school.maxEnrolled} color={school.iconColor} />
                  </td>

                  {/* Grades */}
                  <td style={{ padding: '16px 20px' }}>
                    {school.grades.length > 0 ? (
                      <div style={{ display: 'flex', gap: 4, flexWrap: 'wrap' }}>
                        {school.grades.map((g: string) => (
                          <span key={g} style={{ padding: '2px 8px', background: '#F1F5F9', color: TEXT_MUTED, borderRadius: 4, fontSize: 11, fontWeight: 700 }}>{g}</span>
                        ))}
                      </div>
                    ) : (
                      <span style={{ fontSize: 12, color: '#94A3B8', fontStyle: 'italic' }}>Pending Setup</span>
                    )}
                  </td>

                  {/* Status */}
                  <td style={{ padding: '16px 20px' }}><StatusBadge status={school.status} /></td>

                  {/* Actions */}
                  <td style={{ padding: '16px 20px' }}>
                    <div style={{ display: 'flex', gap: 4 }}>
                      <button
                        onClick={e => e.stopPropagation()}
                        style={{ padding: 8, borderRadius: 8, border: 'none', background: 'none', cursor: 'pointer', color: TEXT_MUTED, display: 'flex', transition: 'all 0.15s' }}
                        onMouseEnter={e => { e.currentTarget.style.background = PRIMARY_BG; e.currentTarget.style.color = PRIMARY; }}
                        onMouseLeave={e => { e.currentTarget.style.background = 'transparent'; e.currentTarget.style.color = TEXT_MUTED; }}
                      >
                        <Edit2 style={{ width: 16, height: 16 }} />
                      </button>
                      <button
                        onClick={e => e.stopPropagation()}
                        style={{ padding: 8, borderRadius: 8, border: 'none', background: 'none', cursor: 'pointer', color: TEXT_MUTED, display: 'flex', transition: 'all 0.15s' }}
                        onMouseEnter={e => { e.currentTarget.style.background = '#FEF2F2'; e.currentTarget.style.color = '#EF4444'; }}
                        onMouseLeave={e => { e.currentTarget.style.background = 'transparent'; e.currentTarget.style.color = TEXT_MUTED; }}
                      >
                        <Trash2 style={{ width: 16, height: 16 }} />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Pagination */}
        <div style={{ padding: '14px 20px', display: 'flex', justifyContent: 'space-between', alignItems: 'center', borderTop: `1px solid ${BORDER}`, background: SURFACE }}>
          <span style={{ fontSize: 13, color: TEXT_MUTED }}>Showing {displaySubjects.length} of {loading ? '...' : totalCount} items</span>
          <div style={{ display: 'flex', gap: 6 }}>
            <PaginationBtn icon={<ChevronLeft style={{ width: 14, height: 14 }} />} disabled onClick={() => {}} />
            {[1, 2, 3, 4].map(n => (
              <PaginationBtn
                key={n} label={String(n)}
                active={n === currentPage}
                onClick={() => setCurrentPage(n)}
              />
            ))}
            <PaginationBtn icon={<ChevronRight style={{ width: 14, height: 14 }} />} onClick={() => setCurrentPage(p => Math.min(totalPages, p + 1))} />
          </div>
        </div>
      </div>

      {/* ── Bento Grid ── */}
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 2fr', gap: 20 }}>

        {/* Global Enrollment Card */}
        <div style={{ background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 14, padding: 24, display: 'flex', flexDirection: 'column', justifyContent: 'space-between', minHeight: 180 }}>
          <div>
            <p style={{ fontSize: 10, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.15em', marginBottom: 10 }}>Global Enrollment</p>
            <h3 style={{ fontSize: 36, fontWeight: 800, color: TEXT_MAIN, letterSpacing: '-0.02em', margin: 0 }}>24,902</h3>
          </div>
          <div style={{ display: 'flex', alignItems: 'center', gap: 6, color: '#16A34A', marginTop: 20 }}>
            <TrendingUp style={{ width: 18, height: 18 }} />
            <span style={{ fontSize: 13, fontWeight: 700 }}>+12% vs last year</span>
          </div>
        </div>

        {/* Regional Growth Map Card */}
        <div style={{ background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 14, padding: 24, position: 'relative', overflow: 'hidden' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 14 }}>
            <div>
              <p style={{ fontSize: 10, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.15em', marginBottom: 6 }}>Institutional Distribution</p>
              <h3 style={{ fontSize: 22, fontWeight: 800, color: TEXT_MAIN, margin: 0, letterSpacing: '-0.01em' }}>Regional Growth Map</h3>
            </div>
            <span style={{ padding: '4px 12px', background: PRIMARY, color: '#fff', borderRadius: 100, fontSize: 11, fontWeight: 700, whiteSpace: 'nowrap' }}>Q4 Report</span>
          </div>

          {/* Map placeholder with dots */}
          <div style={{ height: 130, borderRadius: 10, background: '#EEF2FF', position: 'relative', overflow: 'hidden' }}>
            {/* Grid lines */}
            <svg style={{ position: 'absolute', inset: 0, width: '100%', height: '100%', opacity: 0.2 }}>
              {[0.2, 0.4, 0.6, 0.8].map(y => <line key={y} x1="0%" y1={`${y * 100}%`} x2="100%" y2={`${y * 100}%`} stroke={PRIMARY} strokeWidth="1" />)}
              {[0.15, 0.35, 0.55, 0.75, 0.9].map(x => <line key={x} x1={`${x * 100}%`} y1="0" x2={`${x * 100}%`} y2="100%" stroke={PRIMARY} strokeWidth="1" />)}
            </svg>
            {/* Pulsing dots */}
            {[
              { top: '45%', left: '33%' },
              { top: '22%', left: '68%' },
              { top: '65%', left: '75%' },
            ].map((pos, i) => (
              <div key={i} style={{
                position: 'absolute', top: pos.top, left: pos.left,
                transform: 'translate(-50%, -50%)',
              }}>
                <div style={{ width: 12, height: 12, borderRadius: '50%', background: PRIMARY, boxShadow: `0 0 0 6px ${PRIMARY}30` }} />
              </div>
            ))}
          </div>
        </div>

      </div>
    </div>
  );
};

// ── Shared Button Styles ──────────────────────────────────────────────────────
const outlineBtn: React.CSSProperties = {
  display: 'flex', alignItems: 'center', gap: 7,
  padding: '9px 16px', borderRadius: 10, fontSize: 13, fontWeight: 600,
  color: PRIMARY, background: SURFACE, border: `1px solid ${BORDER}`,
  cursor: 'pointer', fontFamily: 'Inter, sans-serif', transition: 'all 0.15s',
};

const primaryBtn: React.CSSProperties = {
  display: 'flex', alignItems: 'center', gap: 7,
  padding: '9px 20px', borderRadius: 10, fontSize: 13, fontWeight: 700,
  color: '#fff', background: PRIMARY, border: 'none',
  cursor: 'pointer', fontFamily: 'Inter, sans-serif',
  boxShadow: '0 2px 8px rgba(30,58,138,0.25)', transition: 'all 0.15s',
};

// ── Pagination Button ─────────────────────────────────────────────────────────
const PaginationBtn = ({ label, icon, active, disabled, onClick }: {
  label?: string; icon?: React.ReactNode;
  active?: boolean; disabled?: boolean; onClick: () => void;
}) => (
  <button
    onClick={onClick}
    disabled={disabled}
    style={{
      width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center',
      borderRadius: 6, fontSize: 12, fontWeight: 700, cursor: disabled ? 'not-allowed' : 'pointer',
      border: active ? 'none' : `1px solid ${BORDER}`,
      background: active ? PRIMARY : '#fff',
      color: active ? '#fff' : TEXT_MUTED,
      opacity: disabled ? 0.35 : 1,
      transition: 'all 0.15s',
    }}
  >
    {icon ?? label}
  </button>
);

export default AcademicsPage;
