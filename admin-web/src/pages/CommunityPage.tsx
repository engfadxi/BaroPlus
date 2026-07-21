import React, { useState } from 'react';
import {
  Users, MessageSquare, BrainCircuit, TrendingUp, ExternalLink,
  MoreVertical, ShieldAlert, Check, Medal, Plus
} from 'lucide-react';

const PRIMARY = '#1E3B8A';
const SURFACE = '#FFFFFF';
const BG = '#F8FAFC';
const BORDER = '#E2E8F0';
const TEXT_MUTED = '#64748B';
const TEXT_MAIN = '#0F172A';

const discussions = [
  { id: 1, title: 'Advanced Statistics Study Group 2024', tag: '#Academics', tagColor: '#3B82F6', replies: 124, lastActive: '2 mins ago' },
  { id: 2, title: 'How to apply for Commonwealth Scholarship?', tag: '#Scholarships', tagColor: '#F97316', replies: 56, lastActive: '14 mins ago' },
  { id: 3, title: 'Career Path: Product Management for Engineers', tag: '#Mentorship', tagColor: '#22C55E', replies: 89, lastActive: '1 hour ago' },
  { id: 4, title: 'Medical Internship Opportunities in the UK', tag: '#Career', tagColor: '#A855F7', replies: 42, lastActive: '3 hours ago' }
];

const mentors = [
  { id: 1, name: 'Dr. Sarah Miller', mentees: 42, active: true, badgeColor: PRIMARY, image: 'https://i.pravatar.cc/150?img=47' },
  { id: 2, name: 'Marcus Thorne', mentees: 38, active: true, badgeColor: `${PRIMARY}60`, image: 'https://i.pravatar.cc/150?img=11' },
  { id: 3, name: 'Elena Rodriguez', mentees: 31, active: false, badgeColor: `${PRIMARY}60`, image: 'https://i.pravatar.cc/150?img=5' }
];

const heatmapData = [
  0.2, 0.4, 0.6, 0.9, 0.7, 0.3, 0.1,
  0.1, 0.3, 0.8, 1.0, 0.6, 0.2, 0.05,
  0.2, 0.5, 0.4, 0.8, 0.9, 0.3, 0.1
];

export const CommunityPage = () => {
  return (
    <div style={{ maxWidth: 1440, margin: '0 auto', display: 'flex', flexDirection: 'column', minHeight: 'calc(100vh - 64px)' }}>
      <div style={{ flex: 1, padding: '32px 32px 60px' }}>
        
        {/* ── Page Header ── */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-end', marginBottom: 32, flexWrap: 'wrap', gap: 16 }}>
          <div>
            <h1 style={{ fontSize: 32, fontWeight: 800, color: PRIMARY, letterSpacing: '-0.02em', margin: 0, fontFamily: 'Lexend, sans-serif' }}>
              Community Hub
            </h1>
            <p style={{ fontSize: 14, color: TEXT_MUTED, marginTop: 8, margin: '8px 0 0' }}>
              Manage inter-student collaboration and expert mentorship networks.
            </p>
          </div>
          <div style={{ display: 'flex', background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 8, padding: 4 }}>
            <button style={{ padding: '6px 16px', background: BG, border: `1px solid ${BORDER}`, borderRadius: 6, fontSize: 13, fontWeight: 600, color: PRIMARY, cursor: 'pointer', boxShadow: '0 1px 2px rgba(0,0,0,0.05)' }}>Overview</button>
            <button style={{ padding: '6px 16px', background: 'transparent', border: 'none', borderRadius: 6, fontSize: 13, fontWeight: 500, color: TEXT_MUTED, cursor: 'pointer' }}>Mentors</button>
            <button style={{ padding: '6px 16px', background: 'transparent', border: 'none', borderRadius: 6, fontSize: 13, fontWeight: 500, color: TEXT_MUTED, cursor: 'pointer' }}>Groups</button>
          </div>
        </div>

        {/* ── Bento Grid Metrics ── */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 24, marginBottom: 32 }}>
          
          {/* Main Stat: DAU */}
          <div style={{ gridColumn: 'span 2', background: PRIMARY, padding: 24, borderRadius: 12, position: 'relative', overflow: 'hidden', color: '#fff' }}>
            <div style={{ position: 'absolute', right: -20, top: -20, opacity: 0.1 }}>
              <Users style={{ width: 160, height: 160 }} />
            </div>
            <div style={{ position: 'relative', zIndex: 1 }}>
              <p style={{ fontSize: 11, fontWeight: 700, opacity: 0.8, textTransform: 'uppercase', letterSpacing: '0.1em', margin: '0 0 12px' }}>Daily Active Users</p>
              <h3 style={{ fontSize: 48, fontWeight: 800, margin: '0 0 16px', lineHeight: 1, fontFamily: 'Lexend, sans-serif' }}>12,482</h3>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, opacity: 0.9 }}>
                <TrendingUp style={{ width: 16, height: 16, color: '#4ADE80' }} />
                <span style={{ fontSize: 13, fontWeight: 700, color: '#4ADE80' }}>+14%</span>
                <span style={{ fontSize: 12 }}>since last week</span>
              </div>
            </div>
          </div>

          {/* Secondary Stat: Messages */}
          <div style={{ background: SURFACE, padding: 24, borderRadius: 12, border: `1px solid ${BORDER}`, display: 'flex', flexDirection: 'column', justifyContent: 'space-between' }}>
            <div>
              <div style={{ width: 40, height: 40, borderRadius: 8, background: '#EFF6FF', color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center', marginBottom: 16 }}>
                <MessageSquare style={{ width: 20, height: 20 }} />
              </div>
              <p style={{ fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.1em', margin: '0 0 4px' }}>Messages Sent</p>
              <h3 style={{ fontSize: 24, fontWeight: 800, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>84.2k</h3>
            </div>
            <div style={{ marginTop: 16, height: 48, display: 'flex', alignItems: 'flex-end', gap: 4 }}>
              <div style={{ flex: 1, background: `${PRIMARY}33`, borderRadius: '2px 2px 0 0', height: '50%' }}></div>
              <div style={{ flex: 1, background: `${PRIMARY}33`, borderRadius: '2px 2px 0 0', height: '75%' }}></div>
              <div style={{ flex: 1, background: `${PRIMARY}33`, borderRadius: '2px 2px 0 0', height: '66%' }}></div>
              <div style={{ flex: 1, background: `${PRIMARY}33`, borderRadius: '2px 2px 0 0', height: '100%' }}></div>
              <div style={{ flex: 1, background: `${PRIMARY}33`, borderRadius: '2px 2px 0 0', height: '80%' }}></div>
            </div>
          </div>

          {/* Secondary Stat: Active Mentors */}
          <div style={{ background: SURFACE, padding: 24, borderRadius: 12, border: `1px solid ${BORDER}`, display: 'flex', flexDirection: 'column', justifyContent: 'space-between' }}>
            <div>
              <div style={{ width: 40, height: 40, borderRadius: 8, background: '#FFEDD5', color: '#C2410C', display: 'flex', alignItems: 'center', justifyContent: 'center', marginBottom: 16 }}>
                <BrainCircuit style={{ width: 20, height: 20 }} />
              </div>
              <p style={{ fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.1em', margin: '0 0 4px' }}>Active Mentors</p>
              <h3 style={{ fontSize: 24, fontWeight: 800, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>342</h3>
            </div>
            <div style={{ marginTop: 16, display: 'flex', alignItems: 'center' }}>
              <img src="https://i.pravatar.cc/150?img=47" alt="Mentor" style={{ width: 32, height: 32, borderRadius: '50%', border: `2px solid ${SURFACE}`, marginLeft: 0 }} />
              <img src="https://i.pravatar.cc/150?img=11" alt="Mentor" style={{ width: 32, height: 32, borderRadius: '50%', border: `2px solid ${SURFACE}`, marginLeft: -8 }} />
              <img src="https://i.pravatar.cc/150?img=5" alt="Mentor" style={{ width: 32, height: 32, borderRadius: '50%', border: `2px solid ${SURFACE}`, marginLeft: -8 }} />
              <div style={{ width: 32, height: 32, borderRadius: '50%', border: `2px solid ${SURFACE}`, marginLeft: -8, background: BG, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 10, fontWeight: 700, color: TEXT_MAIN }}>+28</div>
            </div>
          </div>

        </div>

        {/* ── Content Grid: Discussions & Moderation ── */}
        <div style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: 24 }}>
          
          {/* Left Column */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            
            {/* Recent Discussions Table */}
            <div style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, overflow: 'hidden' }}>
              <div style={{ padding: '20px 24px', borderBottom: `1px solid ${BORDER}`, display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                <h4 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Recent Discussions</h4>
                <button style={{ display: 'flex', alignItems: 'center', gap: 4, background: 'none', border: 'none', color: PRIMARY, fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>
                  View Forum <ExternalLink style={{ width: 16, height: 16 }} />
                </button>
              </div>
              <div style={{ overflowX: 'auto' }}>
                <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left' }}>
                  <thead style={{ background: BG }}>
                    <tr style={{ borderBottom: `1px solid ${BORDER}` }}>
                      <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Topic & Tag</th>
                      <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Replies</th>
                      <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Last Active</th>
                      <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em', textAlign: 'right' }}>Action</th>
                    </tr>
                  </thead>
                  <tbody>
                    {discussions.map((disc, i) => (
                      <tr key={disc.id} style={{ borderBottom: i < discussions.length - 1 ? `1px solid ${BORDER}` : 'none' }}>
                        <td style={{ padding: '16px 24px' }}>
                          <div style={{ fontSize: 13, fontWeight: 600, color: TEXT_MAIN, marginBottom: 4, cursor: 'pointer' }} onMouseEnter={e => e.currentTarget.style.color = PRIMARY} onMouseLeave={e => e.currentTarget.style.color = TEXT_MAIN}>
                            {disc.title}
                          </div>
                          <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 12, color: TEXT_MUTED }}>
                            <span style={{ width: 8, height: 8, borderRadius: '50%', background: disc.tagColor }} />
                            {disc.tag}
                          </div>
                        </td>
                        <td style={{ padding: '16px 24px', fontSize: 13, fontFamily: 'monospace', color: TEXT_MAIN }}>
                          {disc.replies}
                        </td>
                        <td style={{ padding: '16px 24px', fontSize: 12, color: TEXT_MUTED }}>
                          {disc.lastActive}
                        </td>
                        <td style={{ padding: '16px 24px', textAlign: 'right' }}>
                          <button style={{ padding: 8, background: 'none', border: 'none', color: TEXT_MUTED, cursor: 'pointer', borderRadius: 8 }} onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                            <MoreVertical style={{ width: 18, height: 18 }} />
                          </button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>

            {/* Engagement Heatmap */}
            <div style={{ background: SURFACE, padding: 24, borderRadius: 12, border: `1px solid ${BORDER}` }}>
              <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 24 }}>
                <h4 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Engagement Heatmap</h4>
                <div style={{ display: 'flex', gap: 12 }}>
                  <span style={{ display: 'flex', alignItems: 'center', gap: 4, fontSize: 12, color: TEXT_MUTED }}><span style={{ width: 12, height: 12, borderRadius: '50%', background: `${PRIMARY}4D` }} /> Low</span>
                  <span style={{ display: 'flex', alignItems: 'center', gap: 4, fontSize: 12, color: TEXT_MUTED }}><span style={{ width: 12, height: 12, borderRadius: '50%', background: PRIMARY }} /> High</span>
                </div>
              </div>
              
              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(7, 1fr)', gap: 8 }}>
                {['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].map(day => (
                  <div key={day} style={{ fontSize: 10, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', textAlign: 'center', marginBottom: 4 }}>{day}</div>
                ))}
                {heatmapData.map((val, i) => (
                  <div key={i} style={{ aspectRatio: '1 / 1', background: PRIMARY, opacity: val, borderRadius: 4 }}></div>
                ))}
              </div>
            </div>
            
          </div>

          {/* Right Column */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            
            {/* Moderation Queue */}
            <div style={{ background: SURFACE, padding: 24, borderRadius: 12, border: `1px solid ${BORDER}` }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 24 }}>
                <ShieldAlert style={{ width: 24, height: 24, color: '#DC2626' }} />
                <h4 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Moderation Queue</h4>
              </div>
              
              <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
                <div style={{ padding: 16, background: '#FEF2F2', borderRadius: 8, border: '1px solid #FECACA' }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 8 }}>
                    <span style={{ fontSize: 13, fontWeight: 600, color: TEXT_MAIN }}>Reported Post</span>
                    <span style={{ fontSize: 10, fontWeight: 700, background: '#DC2626', color: '#fff', padding: '2px 8px', borderRadius: 100, textTransform: 'uppercase' }}>Spam</span>
                  </div>
                  <p style={{ fontSize: 12, color: TEXT_MUTED, fontStyle: 'italic', margin: '0 0 12px' }}>"Check out this amazing investment opportunity that will make you..."</p>
                  <div style={{ display: 'flex', gap: 8 }}>
                    <button style={{ flex: 1, padding: '6px 0', background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 6, fontSize: 12, fontWeight: 600, color: TEXT_MAIN, cursor: 'pointer' }}>Dismiss</button>
                    <button style={{ flex: 1, padding: '6px 0', background: '#DC2626', border: 'none', borderRadius: 6, fontSize: 12, fontWeight: 600, color: '#fff', cursor: 'pointer' }}>Remove</button>
                  </div>
                </div>

                <div style={{ padding: 16, background: BG, borderRadius: 8, border: `1px solid ${BORDER}` }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 8 }}>
                    <span style={{ fontSize: 13, fontWeight: 600, color: TEXT_MAIN }}>Pending Mentor</span>
                    <span style={{ fontSize: 10, fontWeight: 700, background: TEXT_MUTED, color: '#fff', padding: '2px 8px', borderRadius: 100, textTransform: 'uppercase' }}>Review</span>
                  </div>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 12 }}>
                    <img src="https://i.pravatar.cc/150?img=12" alt="David" style={{ width: 32, height: 32, borderRadius: '50%' }} />
                    <div>
                      <div style={{ fontSize: 12, fontWeight: 600, color: TEXT_MAIN }}>David Chen</div>
                      <div style={{ fontSize: 10, color: TEXT_MUTED }}>CS Graduate @ Stanford</div>
                    </div>
                  </div>
                  <button style={{ width: '100%', padding: '6px 0', background: PRIMARY, border: 'none', borderRadius: 6, fontSize: 12, fontWeight: 600, color: '#fff', cursor: 'pointer' }}>Approve</button>
                </div>
              </div>

              <button style={{ width: '100%', padding: '10px 0', marginTop: 24, background: 'transparent', border: `1px solid ${PRIMARY}`, borderRadius: 8, fontSize: 13, fontWeight: 600, color: PRIMARY, cursor: 'pointer', transition: 'background 0.2s' }}
                      onMouseEnter={e => e.currentTarget.style.background = `${PRIMARY}0D`}
                      onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                View All Alerts (12)
              </button>
            </div>

            {/* Top Mentors */}
            <div style={{ background: SURFACE, padding: 24, borderRadius: 12, border: `1px solid ${BORDER}` }}>
              <h4 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: '0 0 24px', fontFamily: 'Lexend, sans-serif' }}>Top Mentors</h4>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 20 }}>
                {mentors.map(mentor => (
                  <div key={mentor.id} style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                      <div style={{ position: 'relative' }}>
                        <img src={mentor.image} alt={mentor.name} style={{ width: 40, height: 40, borderRadius: '50%', objectFit: 'cover' }} />
                        <div style={{ position: 'absolute', bottom: -2, right: -2, width: 14, height: 14, background: mentor.active ? '#22C55E' : TEXT_MUTED, border: `2px solid ${SURFACE}`, borderRadius: '50%' }}></div>
                      </div>
                      <div>
                        <div style={{ fontSize: 13, fontWeight: 600, color: TEXT_MAIN, lineHeight: 1.2, marginBottom: 2 }}>{mentor.name}</div>
                        <div style={{ fontSize: 10, color: TEXT_MUTED }}>{mentor.mentees} Active Mentees</div>
                      </div>
                    </div>
                    <Medal style={{ width: 20, height: 20, color: mentor.badgeColor }} />
                  </div>
                ))}
              </div>
            </div>

          </div>
        </div>

      </div>

      {/* ── Floating Action Button (FAB) ── */}
      <div style={{ position: 'fixed', bottom: 32, right: 32, zIndex: 50 }} className="group">
        <button style={{ width: 56, height: 56, background: PRIMARY, color: '#fff', borderRadius: '50%', border: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', cursor: 'pointer', boxShadow: '0 4px 12px rgba(0,0,0,0.15)', transition: 'transform 0.2s' }}
                onMouseEnter={e => e.currentTarget.style.transform = 'scale(1.1)'}
                onMouseLeave={e => e.currentTarget.style.transform = 'scale(1)'}>
          <Plus style={{ width: 28, height: 28 }} />
        </button>
      </div>

    </div>
  );
};

export default CommunityPage;
