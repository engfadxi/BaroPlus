import React, { useState, useEffect } from 'react';
import { BarChart2, Plus, FileText, Sparkles, Sigma, Globe,
  FlaskConical, Edit2, Eye, Trash2, ChevronDown,
  ChevronLeft, ChevronRight, Info, AlertTriangle, AlertCircle
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { getExams, deleteExam } from '../services/adminApi';

const PRIMARY = '#1E3A8A';
const SECONDARY = '#505F76';
const SURFACE = '#FFFFFF';
const BG = '#F8FAFC';
const BORDER = '#E2E8F0';
const TEXT_MUTED = '#64748B';
const TEXT_MAIN = '#0F172A';

// ── Fallback Mock Data ──────────────────────────────────────────────────────
const exams = [
  {
    id: 'EXAM-4029-A', title: 'Advanced Mathematics 2023',
    icon: Sigma, iconColor: PRIMARY, iconBg: '#EFF6FF',
    category: 'STEM', categoryColor: '#1E3A8A', categoryBg: '#DBEAFE',
    attempts: '14,202', avgScore: '78.4%',
    difficulty: 'Hard', diffColor: '#DC2626'
  },
  {
    id: 'EXAM-9921-H', title: 'World History & Geopolitics',
    icon: Globe, iconColor: '#C2410C', iconBg: '#FFF7ED',
    category: 'HUMANITIES', categoryColor: '#9A3412', categoryBg: '#FFEDD5',
    attempts: '8,450', avgScore: '65.2%',
    difficulty: 'Medium', diffColor: '#D97706'
  },
  {
    id: 'EXAM-1120-P', title: 'Physics Fundamentals',
    icon: FlaskConical, iconColor: '#0369A1', iconBg: '#F0F9FF',
    category: 'STEM', categoryColor: '#1E3A8A', categoryBg: '#DBEAFE',
    attempts: '22,109', avgScore: '71.0%',
    difficulty: 'Medium', diffColor: '#D97706'
  },
  {
    id: 'EXAM-SA-003', title: 'Smart Assessment: Biology',
    icon: Sparkles, iconColor: PRIMARY, iconBg: '#EFF6FF',
    category: 'AI GENERATED', categoryColor: PRIMARY, categoryBg: '#DBEAFE',
    attempts: '5,128', avgScore: '82.1%',
    difficulty: 'Easy', diffColor: '#16A34A'
  },
];

// ── Components ────────────────────────────────────────────────────────────────
const GlassCard = ({ children, style }: { children: React.ReactNode, style?: React.CSSProperties }) => (
  <div style={{
    background: 'rgba(255, 255, 255, 0.9)',
    backdropFilter: 'blur(8px)',
    border: `1px solid ${BORDER}`,
    borderRadius: 14,
    ...style
  }}>
    {children}
  </div>
);

// ── Page Component ────────────────────────────────────────────────────────────
export const MockExamsPage = () => {
  const navigate = useNavigate();
  const [hoveredRow, setHoveredRow] = useState<string | null>(null);
  const [apiExams, setApiExams] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [loading, setLoading] = useState(true);

  const fetchExams = async () => {
    setLoading(true);
    try {
      const res = await getExams();
      setApiExams(res.data.results || []);
      setTotalCount(res.data.count || 0);
    } catch (e) {
      console.error(e);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchExams();
  }, []);

  const handleDelete = async (id: number) => {
    if (window.confirm('Are you sure you want to delete this exam?')) {
      try {
        await deleteExam(id);
        fetchExams();
      } catch (e) {
        alert('Failed to delete exam');
      }
    }
  };

  const DIFF_CONFIG: Record<string, { color: string }> = {
    easy: { color: '#16A34A' },
    medium: { color: '#D97706' },
    hard: { color: '#DC2626' },
  };
  const TYPE_CONFIG: Record<string, { bg: string; color: string }> = {
    mock: { bg: '#DBEAFE', color: '#1E3A8A' },
    practice: { bg: '#DCFCE7', color: '#166534' },
    past_exam: { bg: '#FEE2E2', color: '#B91C1C' },
    smart_exam: { bg: '#EDE9FE', color: '#7C3AED' },
    quiz: { bg: '#FFEDD5', color: '#C2410C' },
  };

  const displayExams = apiExams.length > 0
    ? apiExams.map(e => {
        const tc = TYPE_CONFIG[e.exam_type] || { bg: '#F1F5F9', color: '#475569' };
        const dc = DIFF_CONFIG['medium'];
        return {
          rawId: e.id,
          id: `EXAM-${e.id}`,
          title: e.title,
          icon: FileText, iconColor: PRIMARY, iconBg: '#EFF6FF',
          category: (e.exam_type || 'unknown').toUpperCase().replace('_', ' '),
          categoryColor: tc.color, categoryBg: tc.bg,
          attempts: e.total_attempts?.toLocaleString() ?? '0',
          avgScore: e.average_score ? `${e.average_score}%` : 'N/A',
          difficulty: 'Medium', diffColor: dc.color,
        };
      })
    : exams.map(e => ({...e, rawId: 0}));

  return (
    <div style={{ maxWidth: 1400, margin: '0 auto', display: 'flex', flexDirection: 'column', minHeight: 'calc(100vh - 64px)' }}>
      <div style={{ flex: 1, paddingBottom: 40 }}>
        
        {/* ── Page Header ── */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-end', flexWrap: 'wrap', gap: 16, marginBottom: 28 }}>
          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8, fontSize: 12, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em', marginBottom: 8 }}>
              <span>Management</span>
              <span style={{ color: '#CBD5E1' }}>/</span>
              <span style={{ color: PRIMARY }}>Mock Exams</span>
            </div>
            <h1 style={{ fontSize: 34, fontWeight: 800, color: TEXT_MAIN, letterSpacing: '-0.02em', margin: 0, lineHeight: 1.15 }}>
              Mock Exams
            </h1>
          </div>
          <div style={{ display: 'flex', gap: 12, flexWrap: 'wrap' }}>
            <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 20px', borderRadius: 10, border: 'none', background: SECONDARY, color: '#fff', fontSize: 14, fontWeight: 600, cursor: 'pointer', fontFamily: 'Inter, sans-serif', transition: 'opacity 0.2s' }}
              onMouseEnter={e => e.currentTarget.style.opacity = '0.9'} onMouseLeave={e => e.currentTarget.style.opacity = '1'}
            >
              <BarChart2 style={{ width: 18, height: 18 }} /> View Performance Analytics
            </button>
            <button onClick={() => navigate('/create-mock-exam')} style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 20px', borderRadius: 10, border: 'none', background: PRIMARY, color: '#fff', fontSize: 14, fontWeight: 600, cursor: 'pointer', fontFamily: 'Inter, sans-serif', boxShadow: '0 2px 8px rgba(30,58,138,0.25)' }}
              onMouseEnter={e => e.currentTarget.style.opacity = '0.9'} onMouseLeave={e => e.currentTarget.style.opacity = '1'}
            >
              <Plus style={{ width: 18, height: 18 }} /> Create Past Exam
            </button>
          </div>
        </div>

        {/* ── Top Stats Grid ── */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 20, marginBottom: 28 }}>
          {/* Stat 1 */}
          <GlassCard style={{ padding: 24, display: 'flex', flexDirection: 'column', justifyContent: 'space-between' }}>
            <div>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
                <div style={{ width: 36, height: 36, borderRadius: 8, background: '#EFF6FF', color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <FileText style={{ width: 18, height: 18 }} />
                </div>
                <span style={{ fontSize: 12, fontWeight: 700, color: TEXT_MUTED }}>+12% vs last month</span>
              </div>
              <p style={{ fontSize: 14, fontWeight: 500, color: TEXT_MUTED, margin: '0 0 4px' }}>Active Past Exams</p>
              <h3 style={{ fontSize: 32, fontWeight: 800, color: TEXT_MAIN, margin: 0, letterSpacing: '-0.02em' }}>1,284</h3>
            </div>
          </GlassCard>

          {/* Stat 2 */}
          <GlassCard style={{ padding: 24, display: 'flex', flexDirection: 'column', justifyContent: 'space-between' }}>
            <div>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
                <div style={{ width: 36, height: 36, borderRadius: 8, background: '#FFF7ED', color: '#C2410C', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <Sparkles style={{ width: 18, height: 18 }} />
                </div>
                <span style={{ fontSize: 12, fontWeight: 700, color: TEXT_MUTED }}>+5.2% accuracy</span>
              </div>
              <p style={{ fontSize: 14, fontWeight: 500, color: TEXT_MUTED, margin: '0 0 4px' }}>Smart Exams Generated</p>
              <h3 style={{ fontSize: 32, fontWeight: 800, color: TEXT_MAIN, margin: 0, letterSpacing: '-0.02em' }}>452</h3>
            </div>
          </GlassCard>

          {/* Visual Stat */}
          <GlassCard style={{ gridColumn: 'span 2', padding: 24, position: 'relative', overflow: 'hidden', display: 'flex', flexDirection: 'column', justifyContent: 'center', minHeight: 160 }}>
            <div style={{ position: 'relative', zIndex: 1 }}>
              <h4 style={{ fontSize: 20, fontWeight: 700, color: PRIMARY, margin: '0 0 8px' }}>Exam Integrity Score</h4>
              <p style={{ fontSize: 14, color: TEXT_MUTED, maxWidth: 320, margin: '0 0 16px', lineHeight: 1.5 }}>
                System-wide monitoring shows 99.8% stability across concurrent sessions.
              </p>
              <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                <div style={{ height: 8, width: 140, background: BORDER, borderRadius: 4, overflow: 'hidden' }}>
                  <div style={{ height: '100%', width: '99.8%', background: PRIMARY, borderRadius: 4 }} />
                </div>
                <span style={{ fontSize: 12, fontWeight: 700, color: PRIMARY }}>Live Monitor</span>
              </div>
            </div>
          </GlassCard>
        </div>

        {/* ── Main Table Card ── */}
        <GlassCard style={{ overflow: 'hidden' }}>
          {/* Toolbar */}
          <div style={{ padding: '16px 24px', borderBottom: `1px solid ${BORDER}`, display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: 16 }}>
            <div style={{ display: 'flex', gap: 16 }}>
              {/* Selects */}
              <div style={{ position: 'relative' }}>
                <select style={{ appearance: 'none', background: '#F8FAFC', border: `1px solid ${BORDER}`, borderRadius: 8, padding: '8px 36px 8px 16px', fontSize: 14, fontWeight: 500, color: TEXT_MAIN, outline: 'none', cursor: 'pointer', fontFamily: 'Inter' }}>
                  <option>All Difficulties</option>
                  <option>Beginner</option>
                  <option>Intermediate</option>
                  <option>Advanced</option>
                </select>
                <ChevronDown style={{ position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)', width: 16, height: 16, color: TEXT_MUTED, pointerEvents: 'none' }} />
              </div>
              <div style={{ position: 'relative' }}>
                <select style={{ appearance: 'none', background: '#F8FAFC', border: `1px solid ${BORDER}`, borderRadius: 8, padding: '8px 36px 8px 16px', fontSize: 14, fontWeight: 500, color: TEXT_MAIN, outline: 'none', cursor: 'pointer', fontFamily: 'Inter' }}>
                  <option>All Grades</option>
                  <option>Grade 9</option>
                  <option>Grade 10</option>
                  <option>Grade 11</option>
                  <option>Grade 12</option>
                </select>
                <ChevronDown style={{ position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)', width: 16, height: 16, color: TEXT_MUTED, pointerEvents: 'none' }} />
              </div>
            </div>
            <span style={{ fontSize: 14, fontWeight: 500, color: TEXT_MUTED }}>Showing {displayExams.length} of {loading ? '...' : totalCount} exams</span>
          </div>

          {/* Table */}
          <div style={{ overflowX: 'auto' }}>
            <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left' }}>
              <thead>
                <tr style={{ background: '#F8FAFC', borderBottom: `1px solid ${BORDER}` }}>
                  <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em', whiteSpace: 'nowrap' }}>
                    Exam Title <ChevronDown style={{ width: 14, height: 14, display: 'inline', verticalAlign: 'middle', marginLeft: 4 }} />
                  </th>
                  <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Category</th>
                  <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em', textAlign: 'center' }}>Attempts</th>
                  <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em', textAlign: 'center' }}>Avg. Score</th>
                  <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Difficulty</th>
                  <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em', textAlign: 'right' }}>Actions</th>
                </tr>
              </thead>
              <tbody>
                {loading ? (
                  <tr><td colSpan={6} style={{ textAlign: 'center', padding: 40, color: TEXT_MUTED }}>Loading exams...</td></tr>
                ) : displayExams.map((exam, i) => (
                  <tr
                    key={exam.id}
                    onMouseEnter={() => setHoveredRow(exam.id)}
                    onMouseLeave={() => setHoveredRow(null)}
                    style={{ borderBottom: i < exams.length - 1 ? `1px solid ${BORDER}` : 'none', background: hoveredRow === exam.id ? '#F8FAFC' : 'transparent', transition: 'background 0.2s' }}
                  >
                    <td style={{ padding: '16px 24px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                        <div style={{ width: 36, height: 36, borderRadius: 8, background: exam.iconBg, color: exam.iconColor, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
                          <exam.icon style={{ width: 18, height: 18 }} />
                        </div>
                        <div>
                          <p style={{ fontSize: 14, fontWeight: 700, color: PRIMARY, margin: 0 }}>{exam.title}</p>
                          <p style={{ fontSize: 13, color: TEXT_MUTED, margin: '2px 0 0', fontFamily: 'monospace' }}>ID: {exam.id}</p>
                        </div>
                      </div>
                    </td>
                    <td style={{ padding: '16px 24px' }}>
                      <span style={{ padding: '4px 10px', background: exam.categoryBg, color: exam.categoryColor, borderRadius: 100, fontSize: 11, fontWeight: 700, textTransform: 'uppercase', whiteSpace: 'nowrap' }}>
                        {exam.category}
                      </span>
                    </td>
                    <td style={{ padding: '16px 24px', textAlign: 'center', fontSize: 13, fontFamily: 'monospace', color: TEXT_MAIN }}>
                      {exam.attempts}
                    </td>
                    <td style={{ padding: '16px 24px', textAlign: 'center', fontSize: 14, fontWeight: 600, color: TEXT_MAIN }}>
                      {exam.avgScore}
                    </td>
                    <td style={{ padding: '16px 24px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                        <span style={{ width: 8, height: 8, borderRadius: '50%', background: exam.diffColor }} />
                        <span style={{ fontSize: 14, fontWeight: 500, color: TEXT_MAIN }}>{exam.difficulty}</span>
                      </div>
                    </td>
                    <td style={{ padding: '16px 24px', textAlign: 'right' }}>
                      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: 6, opacity: hoveredRow === exam.id ? 1 : 0, transition: 'opacity 0.2s' }}>
                        <button onClick={() => exam.rawId && navigate(`/edit-past-exam/${exam.rawId}`)} style={{ padding: 6, background: 'none', border: 'none', color: PRIMARY, cursor: 'pointer', borderRadius: 6 }} onMouseEnter={e => e.currentTarget.style.background = '#EFF6FF'} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                          <Edit2 style={{ width: 18, height: 18 }} />
                        </button>
                        <button style={{ padding: 6, background: 'none', border: 'none', color: TEXT_MUTED, cursor: 'pointer', borderRadius: 6 }} onMouseEnter={e => e.currentTarget.style.background = '#F1F5F9'} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                          <Eye style={{ width: 18, height: 18 }} />
                        </button>
                        <button onClick={() => exam.rawId && handleDelete(exam.rawId)} style={{ padding: 6, background: 'none', border: 'none', color: '#DC2626', cursor: 'pointer', borderRadius: 6 }} onMouseEnter={e => e.currentTarget.style.background = '#FEE2E2'} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                          <Trash2 style={{ width: 18, height: 18 }} />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* Pagination */}
          <div style={{ padding: '16px 24px', borderTop: `1px solid ${BORDER}`, display: 'flex', justifyContent: 'space-between', alignItems: 'center', background: '#FFFFFF' }}>
            <button style={{ display: 'flex', alignItems: 'center', gap: 4, background: 'none', border: 'none', color: TEXT_MUTED, fontSize: 14, fontWeight: 500, cursor: 'not-allowed', opacity: 0.5 }}>
              <ChevronLeft style={{ width: 18, height: 18 }} /> Previous
            </button>
            <div style={{ display: 'flex', gap: 4 }}>
              <button style={{ width: 32, height: 32, borderRadius: 6, border: 'none', background: PRIMARY, color: '#fff', fontSize: 14, fontWeight: 600, cursor: 'pointer' }}>1</button>
              <button style={{ width: 32, height: 32, borderRadius: 6, border: 'none', background: 'transparent', color: TEXT_MAIN, fontSize: 14, fontWeight: 500, cursor: 'pointer' }} onMouseEnter={e => e.currentTarget.style.background = '#F8FAFC'} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>2</button>
              <button style={{ width: 32, height: 32, borderRadius: 6, border: 'none', background: 'transparent', color: TEXT_MAIN, fontSize: 14, fontWeight: 500, cursor: 'pointer' }} onMouseEnter={e => e.currentTarget.style.background = '#F8FAFC'} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>3</button>
              <span style={{ padding: '4px 8px', color: TEXT_MUTED }}>...</span>
              <button style={{ width: 32, height: 32, borderRadius: 6, border: 'none', background: 'transparent', color: TEXT_MAIN, fontSize: 14, fontWeight: 500, cursor: 'pointer' }} onMouseEnter={e => e.currentTarget.style.background = '#F8FAFC'} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>26</button>
            </div>
            <button style={{ display: 'flex', alignItems: 'center', gap: 4, background: 'none', border: 'none', color: TEXT_MUTED, fontSize: 14, fontWeight: 500, cursor: 'pointer' }}>
              Next <ChevronRight style={{ width: 18, height: 18 }} />
            </button>
          </div>
        </GlassCard>

        {/* ── Recent Alerts ── */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 20, marginTop: 28 }}>
          
          <GlassCard style={{ padding: 20, borderLeft: `4px solid ${PRIMARY}` }}>
            <div style={{ display: 'flex', gap: 12, alignItems: 'flex-start' }}>
              <Info style={{ width: 22, height: 22, color: PRIMARY, flexShrink: 0, marginTop: 2 }} />
              <div>
                <p style={{ fontSize: 14, fontWeight: 700, color: TEXT_MAIN, margin: '0 0 4px' }}>New Smart Exam Template</p>
                <p style={{ fontSize: 13, color: TEXT_MUTED, margin: '0 0 10px', lineHeight: 1.5 }}>A new AI-driven template for Chemistry is ready for deployment.</p>
                <button style={{ background: 'none', border: 'none', color: PRIMARY, fontSize: 12, fontWeight: 700, padding: 0, cursor: 'pointer' }} onMouseEnter={e => e.currentTarget.style.textDecoration = 'underline'} onMouseLeave={e => e.currentTarget.style.textDecoration = 'none'}>
                  Review Template
                </button>
              </div>
            </div>
          </GlassCard>

          <GlassCard style={{ padding: 20, borderLeft: '4px solid #D97706' }}>
            <div style={{ display: 'flex', gap: 12, alignItems: 'flex-start' }}>
              <AlertTriangle style={{ width: 22, height: 22, color: '#D97706', flexShrink: 0, marginTop: 2 }} />
              <div>
                <p style={{ fontSize: 14, fontWeight: 700, color: TEXT_MAIN, margin: '0 0 4px' }}>Performance Drop Detected</p>
                <p style={{ fontSize: 13, color: TEXT_MUTED, margin: '0 0 10px', lineHeight: 1.5 }}>Average scores in 'Advanced Calculus' have dropped by 14%.</p>
                <button style={{ background: 'none', border: 'none', color: '#D97706', fontSize: 12, fontWeight: 700, padding: 0, cursor: 'pointer' }} onMouseEnter={e => e.currentTarget.style.textDecoration = 'underline'} onMouseLeave={e => e.currentTarget.style.textDecoration = 'none'}>
                  Investigate Analytics
                </button>
              </div>
            </div>
          </GlassCard>

          <GlassCard style={{ padding: 20, borderLeft: '4px solid #DC2626' }}>
            <div style={{ display: 'flex', gap: 12, alignItems: 'flex-start' }}>
              <AlertCircle style={{ width: 22, height: 22, color: '#DC2626', flexShrink: 0, marginTop: 2 }} />
              <div>
                <p style={{ fontSize: 14, fontWeight: 700, color: TEXT_MAIN, margin: '0 0 4px' }}>System Maintenance</p>
                <p style={{ fontSize: 13, color: TEXT_MUTED, margin: '0 0 10px', lineHeight: 1.5 }}>Scheduled database optimization tonight at 02:00 AM UTC.</p>
                <button style={{ background: 'none', border: 'none', color: '#DC2626', fontSize: 12, fontWeight: 700, padding: 0, cursor: 'pointer' }} onMouseEnter={e => e.currentTarget.style.textDecoration = 'underline'} onMouseLeave={e => e.currentTarget.style.textDecoration = 'none'}>
                  View Schedule
                </button>
              </div>
            </div>
          </GlassCard>

        </div>

      </div>

      {/* ── Footer ── */}
      <footer style={{ padding: '24px', borderTop: `1px solid ${BORDER}`, textAlign: 'center', background: SURFACE, margin: '0 -32px' }}>
        <p style={{ fontSize: 13, color: TEXT_MUTED, margin: 0 }}>
          © 2024 BaroPulse Admin Portal • Enterprise Edition v4.2.1 • All Rights Reserved
        </p>
      </footer>
    </div>
  );
};

export default MockExamsPage;
