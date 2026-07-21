import React, { useState } from 'react';
import {
  Download, PlusCircle, GraduationCap, Award, History, CheckCircle,
  TrendingUp, TrendingDown, Minus, Medal, MoreVertical, Settings2,
  Zap, Star, MessageSquare, RefreshCw, Users
} from 'lucide-react';

const PRIMARY = '#1E3B8A';
const SURFACE = '#FFFFFF';
const BG = '#F8FAFC';
const BORDER = '#E2E8F0';
const TEXT_MUTED = '#64748B';
const TEXT_MAIN = '#0F172A';

const students = [
  { id: 1, rank: '#01', initials: 'AD', name: 'Alex Durand', dept: 'Engineering Dept.', score: '14,290 pts', badges: [<GraduationCap size={12} />, <Award size={12} />], extra: '+3', trend: '12%', trendDir: 'up' },
  { id: 2, rank: '#02', initials: 'SM', name: 'Sarah Mitchell', dept: 'Computer Science', score: '13,850 pts', badges: [<History size={12} />, <CheckCircle size={12} />], extra: '', trend: '4%', trendDir: 'up' },
  { id: 3, rank: '#03', initials: 'JW', name: 'James Wu', dept: 'Business Admin', score: '12,100 pts', badges: [<Users size={12} />], extra: '', trend: '2%', trendDir: 'down' },
  { id: 4, rank: '#04', initials: 'LH', name: 'Lucia Hernandez', dept: 'Medical Sciences', score: '11,940 pts', badges: [<GraduationCap size={12} />], extra: '', trend: '0%', trendDir: 'flat' }
];

const rules = [
  { id: 1, title: 'Streak Master', type: 'Active Issuance', desc: 'Awarded when a student logs in for 7 consecutive days and completes at least one revision set.', reward: '500 XP Reward', icon: Zap, color: '#2563EB', bg: '#EFF6FF' },
  { id: 2, title: 'Quiz Titan', type: 'Exam Based', desc: 'Earned by scoring 95% or higher on 3 consecutive Mock Exams without any manual resets.', reward: '1500 XP Reward', icon: Star, color: '#D97706', bg: '#FFFBEB' },
  { id: 3, title: 'Community Hub', type: 'Social Engagement', desc: 'Requires student to post 5 verified high-quality answers in the scholarship community forum.', reward: '300 XP Reward', icon: MessageSquare, color: '#059669', bg: '#ECFDF5' }
];

export const RankingPage = () => {
  return (
    <div style={{ maxWidth: 1440, margin: '0 auto', display: 'flex', flexDirection: 'column', minHeight: 'calc(100vh - 64px)' }}>
      <div style={{ flex: 1, padding: '32px 32px 60px' }}>
        
        {/* ── Header Section ── */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 32, flexWrap: 'wrap', gap: 16 }}>
          <div>
            <h1 style={{ fontSize: 32, fontWeight: 800, color: TEXT_MAIN, letterSpacing: '-0.02em', margin: 0, fontFamily: 'Lexend, sans-serif' }}>
              Ranking & Achievements
            </h1>
            <p style={{ fontSize: 14, color: TEXT_MUTED, marginTop: 8, margin: '8px 0 0' }}>
              Monitor student progression, manage global leaderboards, and configure merit badges.
            </p>
          </div>
          <div style={{ display: 'flex', gap: 12 }}>
            <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 16px', borderRadius: 8, border: `1px solid ${BORDER}`, background: SURFACE, color: TEXT_MAIN, fontSize: 13, fontWeight: 600, cursor: 'pointer', transition: 'background 0.2s' }}
                    onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = SURFACE}>
              <Download style={{ width: 18, height: 18 }} /> Export Data
            </button>
            <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 16px', borderRadius: 8, border: 'none', background: 'transparent', color: TEXT_MUTED, fontSize: 13, fontWeight: 600, cursor: 'pointer', transition: 'background 0.2s' }}
                    onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
              <PlusCircle style={{ width: 18, height: 18 }} /> New Achievement
            </button>
          </div>
        </div>

        {/* ── Top Section Grid ── */}
        <div style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: 24, marginBottom: 24 }}>
          
          {/* Leaderboard Table */}
          <div style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, overflow: 'hidden', display: 'flex', flexDirection: 'column' }}>
            <div style={{ padding: '16px 24px', borderBottom: `1px solid ${BORDER}`, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <h3 style={{ fontSize: 14, fontWeight: 700, color: TEXT_MAIN, margin: 0 }}>Top Students Across Categories</h3>
              <select style={{ padding: '4px 8px', fontSize: 12, borderRadius: 6, border: 'none', background: BG, color: TEXT_MAIN, outline: 'none', cursor: 'pointer' }}>
                <option>Overall Monthly</option>
                <option>Mock Exams</option>
                <option>Community Contributions</option>
              </select>
            </div>
            
            <div style={{ overflowX: 'auto', flex: 1 }}>
              <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left' }}>
                <thead style={{ background: 'rgba(248, 250, 252, 0.5)' }}>
                  <tr>
                    <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Rank</th>
                    <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Student</th>
                    <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Score</th>
                    <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Achievements</th>
                    <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em', textAlign: 'right' }}>Trend</th>
                  </tr>
                </thead>
                <tbody>
                  {students.map((student, i) => (
                    <tr key={student.id} style={{ borderTop: i === 0 ? 'none' : `1px solid ${BORDER}`, transition: 'background 0.2s', cursor: 'pointer' }}
                        onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                      <td style={{ padding: '12px 24px', fontSize: 13, fontWeight: 700, fontFamily: 'monospace', color: TEXT_MAIN }}>
                        {student.rank}
                      </td>
                      <td style={{ padding: '12px 24px', display: 'flex', alignItems: 'center', gap: 12 }}>
                        <div style={{ width: 32, height: 32, borderRadius: '50%', background: `${PRIMARY}1A`, color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 10, fontWeight: 700 }}>
                          {student.initials}
                        </div>
                        <div>
                          <div style={{ fontSize: 13, fontWeight: 600, color: TEXT_MAIN }}>{student.name}</div>
                          <div style={{ fontSize: 11, color: TEXT_MUTED }}>{student.dept}</div>
                        </div>
                      </td>
                      <td style={{ padding: '12px 24px', fontSize: 13, fontFamily: 'monospace', color: TEXT_MAIN }}>
                        {student.score}
                      </td>
                      <td style={{ padding: '12px 24px' }}>
                        <div style={{ display: 'flex', alignItems: 'center' }}>
                          {student.badges.map((badge, idx) => (
                            <div key={idx} style={{ width: 24, height: 24, borderRadius: '50%', background: '#DBEAFE', color: PRIMARY, border: `1px solid ${SURFACE}`, display: 'flex', alignItems: 'center', justifyContent: 'center', marginLeft: idx > 0 ? -8 : 0, zIndex: 10 - idx }}>
                              {badge}
                            </div>
                          ))}
                          {student.extra && (
                            <div style={{ width: 24, height: 24, borderRadius: '50%', background: '#DCFCE7', color: '#16A34A', border: `1px solid ${SURFACE}`, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 10, fontWeight: 700, marginLeft: -8, zIndex: 0 }}>
                              {student.extra}
                            </div>
                          )}
                        </div>
                      </td>
                      <td style={{ padding: '12px 24px', textAlign: 'right' }}>
                        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: 4, fontSize: 12, fontFamily: 'monospace', color: student.trendDir === 'up' ? '#16A34A' : student.trendDir === 'down' ? '#DC2626' : TEXT_MUTED }}>
                          {student.trendDir === 'up' && <TrendingUp size={16} />}
                          {student.trendDir === 'down' && <TrendingDown size={16} />}
                          {student.trendDir === 'flat' && <Minus size={16} />}
                          {student.trend}
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            
            <div style={{ padding: '12px 24px', borderTop: `1px solid ${BORDER}`, background: 'rgba(248, 250, 252, 0.3)', textAlign: 'center' }}>
              <button style={{ background: 'none', border: 'none', color: TEXT_MAIN, fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>
                View Full Leaderboard
              </button>
            </div>
          </div>

          {/* Right Metrics Stack */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            
            {/* Area Chart Card */}
            <div style={{ background: SURFACE, padding: 24, borderRadius: 12, border: `1px solid ${BORDER}` }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 16 }}>
                <div>
                  <p style={{ fontSize: 13, fontWeight: 600, color: TEXT_MUTED, margin: '0 0 4px' }}>Total Achievement Badges</p>
                  <h4 style={{ fontSize: 32, fontWeight: 800, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>12,402</h4>
                </div>
                <div style={{ padding: 8, background: '#DBEAFE', borderRadius: 8, color: PRIMARY }}>
                  <Medal size={20} />
                </div>
              </div>
              <div style={{ height: 160, position: 'relative', marginTop: 16, background: `linear-gradient(180deg, rgba(30, 59, 138, 0.05) 0%, rgba(255, 255, 255, 0) 100%)`, borderRadius: 8, overflow: 'hidden' }}>
                <svg width="100%" height="100%" preserveAspectRatio="none" viewBox="0 0 100 40">
                  <path d="M0 40 Q 20 20 40 30 T 80 10 T 100 20 L 100 40 L 0 40" fill="rgba(30, 59, 138, 0.1)"></path>
                  <path d="M0 40 Q 20 20 40 30 T 80 10 T 100 20" fill="none" stroke={PRIMARY} strokeWidth="2"></path>
                </svg>
                <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <span style={{ fontSize: 10, color: TEXT_MUTED, background: 'rgba(255,255,255,0.8)', padding: '2px 6px', borderRadius: 4 }}>Monthly Issuance Trend</span>
                </div>
              </div>
            </div>

            {/* Quick Metrics */}
            <div style={{ background: SURFACE, padding: 24, borderRadius: 12, border: `1px solid ${BORDER}` }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 24 }}>
                <h3 style={{ fontSize: 14, fontWeight: 700, color: TEXT_MAIN, margin: 0 }}>Quick Metrics</h3>
                <MoreVertical size={18} color={TEXT_MUTED} />
              </div>
              
              <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
                <div>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 8 }}>
                    <span style={{ fontSize: 13, color: TEXT_MUTED }}>Avg. Points / Day</span>
                    <span style={{ fontSize: 13, fontWeight: 700, fontFamily: 'monospace', color: TEXT_MAIN }}>428 pts</span>
                  </div>
                  <div style={{ width: '100%', height: 6, background: BG, borderRadius: 3 }}>
                    <div style={{ width: '75%', height: '100%', background: TEXT_MUTED, borderRadius: 3 }}></div>
                  </div>
                </div>
                
                <div>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 8 }}>
                    <span style={{ fontSize: 13, color: TEXT_MUTED }}>User Engagement</span>
                    <span style={{ fontSize: 13, fontWeight: 700, fontFamily: 'monospace', color: TEXT_MAIN }}>88.2%</span>
                  </div>
                  <div style={{ width: '100%', height: 6, background: BG, borderRadius: 3 }}>
                    <div style={{ width: '88%', height: '100%', background: TEXT_MUTED, borderRadius: 3 }}></div>
                  </div>
                </div>
              </div>
            </div>
            
          </div>
        </div>

        {/* ── Achievement Rule Logic ── */}
        <div style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, marginBottom: 24 }}>
          <div style={{ padding: '20px 24px', borderBottom: `1px solid ${BORDER}`, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div>
              <h3 style={{ fontSize: 14, fontWeight: 700, color: TEXT_MAIN, margin: '0 0 4px' }}>Achievement Rule Logic</h3>
              <p style={{ fontSize: 12, color: TEXT_MUTED, margin: 0 }}>Define how students earn badges and climb ranks automatically.</p>
            </div>
            <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '8px 16px', background: '#DBEAFE', color: PRIMARY, border: 'none', borderRadius: 8, fontSize: 13, fontWeight: 600, cursor: 'pointer', transition: 'background 0.2s' }}
                    onMouseEnter={e => e.currentTarget.style.background = '#BFDBFE'} onMouseLeave={e => e.currentTarget.style.background = '#DBEAFE'}>
              <Settings2 size={18} /> Advanced Rules
            </button>
          </div>
          
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)' }}>
            {rules.map((rule, i) => (
              <div key={rule.id} style={{ padding: 24, borderRight: i < rules.length - 1 ? `1px solid ${BORDER}` : 'none', cursor: 'pointer', transition: 'background 0.2s' }}
                   onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 16, marginBottom: 16 }}>
                  <div style={{ width: 48, height: 48, borderRadius: 8, background: rule.bg, color: rule.color, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <rule.icon size={24} />
                  </div>
                  <div>
                    <h4 style={{ fontSize: 14, fontWeight: 700, color: TEXT_MAIN, margin: '0 0 2px' }}>{rule.title}</h4>
                    <p style={{ fontSize: 11, color: TEXT_MUTED, margin: 0 }}>{rule.type}</p>
                  </div>
                </div>
                <p style={{ fontSize: 13, color: TEXT_MUTED, lineHeight: 1.5, margin: '0 0 16px' }}>{rule.desc}</p>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span style={{ fontSize: 10, fontWeight: 700, color: TEXT_MAIN, background: BG, padding: '4px 8px', borderRadius: 4 }}>{rule.reward}</span>
                  <button style={{ background: 'none', border: 'none', color: TEXT_MAIN, fontSize: 12, fontWeight: 700, cursor: 'pointer' }}>Edit Logic</button>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* ── Detailed Visuals ── */}
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 2fr', gap: 24 }}>
          
          {/* Hall of Fame Image Card */}
          <div style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, overflow: 'hidden', display: 'flex', flexDirection: 'column' }}>
            <div style={{ height: 160, position: 'relative', overflow: 'hidden' }}>
              <img src="https://images.unsplash.com/photo-1578269174936-2709b6aeb913?q=80&w=600&auto=format&fit=crop" alt="Trophies" style={{ width: '100%', height: '100%', objectFit: 'cover' }} />
              <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(to top, rgba(0,0,0,0.8), transparent)' }}></div>
              <div style={{ position: 'absolute', bottom: 16, left: 24 }}>
                <h4 style={{ fontSize: 18, fontWeight: 700, color: '#fff', margin: '0 0 4px', fontFamily: 'Lexend, sans-serif' }}>Hall of Fame</h4>
                <p style={{ fontSize: 12, color: 'rgba(255,255,255,0.8)', margin: 0 }}>Global Yearly Top 10</p>
              </div>
            </div>
            <div style={{ padding: 24, flex: 1, display: 'flex', flexDirection: 'column', justifyContent: 'space-between' }}>
              <p style={{ fontSize: 13, color: TEXT_MUTED, lineHeight: 1.5, margin: '0 0 16px' }}>
                The Hall of Fame recognizes students with multi-year consistency. This month, 2 new students qualified for induction.
              </p>
              <button style={{ width: '100%', padding: '10px 0', background: 'transparent', color: TEXT_MUTED, border: 'none', fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>
                Preview Inductees
              </button>
            </div>
          </div>

          {/* Historical Ranking Accuracy */}
          <div style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, padding: 24, display: 'flex', flexDirection: 'column' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 24 }}>
              <h3 style={{ fontSize: 14, fontWeight: 700, color: TEXT_MAIN, margin: 0 }}>Historical Ranking Accuracy</h3>
              <div style={{ display: 'flex', gap: 12 }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
                  <span style={{ width: 12, height: 12, borderRadius: '50%', background: TEXT_MUTED }} />
                  <span style={{ fontSize: 10, color: TEXT_MUTED }}>System Calculation</span>
                </div>
                <div style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
                  <span style={{ width: 12, height: 12, borderRadius: '50%', background: '#DBEAFE' }} />
                  <span style={{ fontSize: 10, color: TEXT_MUTED }}>Manual Adjustments</span>
                </div>
              </div>
            </div>
            
            <div style={{ flex: 1, minHeight: 180, display: 'flex', alignItems: 'flex-end', gap: 8 }}>
              {/* Mock Bar Chart */}
              {[40, 60, 50, 80, 95, 70, 85, 60, 75, 90, 80, 100].map((h, i) => (
                <div key={i} style={{ flex: 1, height: '100%', display: 'flex', alignItems: 'flex-end' }}>
                  <div style={{ width: '100%', height: `${h}%`, background: TEXT_MUTED, opacity: i % 3 === 0 ? 0.3 : i % 2 === 0 ? 0.6 : 1, borderRadius: '2px 2px 0 0' }}></div>
                </div>
              ))}
            </div>
            
            <div style={{ marginTop: 16, paddingTop: 16, borderTop: `1px solid ${BORDER}`, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <p style={{ fontSize: 13, color: TEXT_MUTED, margin: 0 }}>
                Algorithm version: <span style={{ fontFamily: 'monospace', fontWeight: 700 }}>v4.2.0 (Elite Edition)</span>
              </p>
              <button style={{ display: 'flex', alignItems: 'center', gap: 4, background: 'none', border: 'none', color: TEXT_MAIN, fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>
                <RefreshCw size={16} /> Recalculate
              </button>
            </div>
          </div>

        </div>

      </div>
    </div>
  );
};

export default RankingPage;
