import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Filter, FileText, TrendingUp, CheckCircle, HelpCircle,
  Plus, Layout, BookOpen, BarChart2,
  Clock, List, Grid, Edit2, PlusSquare, File, Trash2
} from 'lucide-react';
import { getRevisionSubjects, getRevisionTopics, deleteRevisionTopic } from '../../services/adminApi';

const PRIMARY = '#1E3B8A';
const SECONDARY = '#505F76';
const SURFACE = '#FFFFFF';
const BG = '#F8FAFC';
const BORDER = '#E2E8F0';
const TEXT_MUTED = '#64748B';
const TEXT_MAIN = '#0F172A';

// ── Data ─────────────────────────────────────────────────────────────────────
// Dummy arrays removed. Replaced by state inside the component.

// ── Components ────────────────────────────────────────────────────────────────
const StatCard = ({ title, value, icon: Icon, iconColor, subtext, subIcon: SubIcon, subIconColor }: any) => (
  <div style={{ background: SURFACE, padding: 20, borderRadius: 12, border: `1px solid ${BORDER}`, boxShadow: '0 1px 3px rgba(0,0,0,0.05)', display: 'flex', flexDirection: 'column', minHeight: 130, justifyContent: 'space-between' }}>
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 8 }}>
        <p style={{ fontSize: 10, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em', margin: 0 }}>{title}</p>
        <Icon style={{ width: 20, height: 20, color: iconColor }} />
      </div>
      <p style={{ fontSize: 24, fontWeight: 800, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>{value}</p>
    </div>
    {typeof subtext === 'string' ? (
      <div style={{ display: 'flex', alignItems: 'center', gap: 6, marginTop: 12, color: subIconColor || TEXT_MUTED, fontSize: 11, fontWeight: 500 }}>
        {SubIcon && <SubIcon style={{ width: 14, height: 14 }} />}
        <span>{subtext}</span>
      </div>
    ) : (
      <div style={{ marginTop: 'auto' }}>{subtext}</div>
    )}
  </div>
);

// ── Page Component ────────────────────────────────────────────────────────────
export const RevisionPage = () => {
  const navigate = useNavigate();
  const [hoveredRow, setHoveredRow] = useState<string | null>(null);
  const [subjects, setSubjects] = useState<any[]>([]);
  const [topics, setTopics] = useState<any[]>([]);
  const [activeSubjectId, setActiveSubjectId] = useState<number | null>(null);

  useEffect(() => {
    getRevisionSubjects().then(res => {
      const data = res.data.results || [];
      setSubjects(data);
      if (data.length > 0 && !activeSubjectId) {
        setActiveSubjectId(data[0].subject_id);
      }
    }).catch(console.error);
  }, []);

  useEffect(() => {
    if (activeSubjectId) {
      fetchTopics();
    }
  }, [activeSubjectId]);

  const fetchTopics = () => {
    if (activeSubjectId) {
      getRevisionTopics({ subject_id: activeSubjectId }).then(res => {
        setTopics(res.data.results || []);
      }).catch(console.error);
    }
  };

  const handleDeleteTopic = async (topicId: number) => {
    if (window.confirm('Are you sure you want to delete this topic? This action cannot be undone.')) {
      try {
        await deleteRevisionTopic(topicId);
        fetchTopics();
      } catch (e) {
        console.error('Failed to delete topic', e);
        alert('Failed to delete topic');
      }
    }
  };

  const activeSubjectName = subjects.find(s => s.subject_id === activeSubjectId)?.subject_name || 'All Topics';

  return (
    <div style={{ maxWidth: 1440, margin: '0 auto', display: 'flex', flexDirection: 'column', minHeight: 'calc(100vh - 64px)' }}>
      <div style={{ flex: 1, padding: 32, paddingBottom: 60 }}>
        
        {/* ── Page Header ── */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 32 }}>
          <div>
            <h1 style={{ fontSize: 30, fontWeight: 800, color: PRIMARY, letterSpacing: '-0.02em', margin: 0, fontFamily: 'Lexend, sans-serif' }}>
              Revision Management
            </h1>
            <p style={{ fontSize: 14, color: TEXT_MUTED, marginTop: 6, margin: 0 }}>
              Curate and manage study materials and practice question banks.
            </p>
          </div>
          <div style={{ display: 'flex', gap: 12 }}>
            <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '8px 16px', borderRadius: 8, border: `1px solid ${BORDER}`, background: SURFACE, color: TEXT_MAIN, fontSize: 14, fontWeight: 600, cursor: 'pointer', transition: 'all 0.2s', boxShadow: '0 1px 2px rgba(0,0,0,0.05)' }}
              onMouseEnter={e => e.currentTarget.style.background = '#F8FAFC'} onMouseLeave={e => e.currentTarget.style.background = SURFACE}>
              <Filter style={{ width: 18, height: 18 }} /> Filter
            </button>
            <button
              onClick={() => navigate('/revision/questions')}
              style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '8px 16px', borderRadius: 8, border: 'none', background: '#7c3aed', color: '#fff', fontSize: 14, fontWeight: 600, cursor: 'pointer', transition: 'opacity 0.2s', boxShadow: '0 2px 4px rgba(124,58,237,0.2)' }}
              onMouseEnter={e => e.currentTarget.style.opacity = '0.9'} onMouseLeave={e => e.currentTarget.style.opacity = '1'}>
              <HelpCircle style={{ width: 18, height: 18 }} /> Manage MCQs
            </button>
            <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '8px 16px', borderRadius: 8, border: 'none', background: PRIMARY, color: '#fff', fontSize: 14, fontWeight: 600, cursor: 'pointer', transition: 'opacity 0.2s', boxShadow: '0 2px 4px rgba(30,58,138,0.2)' }}
              onMouseEnter={e => e.currentTarget.style.opacity = '0.9'} onMouseLeave={e => e.currentTarget.style.opacity = '1'}>
              <FileText style={{ width: 18, height: 18 }} /> Export Subject Report
            </button>
          </div>
        </div>

        {/* ── Horizontal Subject Tabs ── */}
        <div style={{ borderBottom: `1px solid ${BORDER}`, marginBottom: 32, overflowX: 'auto' }}>
          <nav style={{ display: 'flex', gap: 32, whiteSpace: 'nowrap' }}>
            {subjects.map(subject => {
              const isActive = subject.subject_id === activeSubjectId;
              return (
                <button key={subject.subject_id} onClick={() => setActiveSubjectId(subject.subject_id)} style={{
                  position: 'relative', background: 'none', border: 'none', padding: '12px 0',
                  fontSize: 14, fontWeight: isActive ? 700 : 500,
                  color: isActive ? PRIMARY : TEXT_MUTED, cursor: 'pointer',
                  display: 'flex', alignItems: 'center', gap: 8, transition: 'color 0.2s'
                }}
                onMouseEnter={e => { if (!isActive) e.currentTarget.style.color = PRIMARY }}
                onMouseLeave={e => { if (!isActive) e.currentTarget.style.color = TEXT_MUTED }}>
                  {subject.subject_name}
                  <span style={{ padding: '2px 8px', borderRadius: 100, fontSize: 11, background: isActive ? '#DBEAFE' : '#F1F5F9', color: isActive ? PRIMARY : TEXT_MUTED }}>
                    {subject.topic_count}
                  </span>
                  {isActive && (
                    <div style={{ position: 'absolute', bottom: -1, left: 0, right: 0, height: 2, background: PRIMARY }} />
                  )}
                </button>
              );
            })}
            <button style={{ display: 'flex', alignItems: 'center', gap: 4, background: 'none', border: 'none', padding: '12px 0', fontSize: 14, fontWeight: 600, color: 'rgba(30,59,138,0.7)', cursor: 'pointer', transition: 'color 0.2s' }}
              onClick={() => navigate('/revision/subjects/new')}
              onMouseEnter={e => e.currentTarget.style.color = PRIMARY} onMouseLeave={e => e.currentTarget.style.color = 'rgba(30,59,138,0.7)'}>
              <Plus style={{ width: 18, height: 18 }} /> Add Subject
            </button>
          </nav>
        </div>

        {/* ── Stats Row ── */}
        <div style={{ display: 'flex', overflowX: 'auto', gap: 24, marginBottom: 32, paddingBottom: 8 }}>
          <div style={{ flex: '1 1 240px', minWidth: 240 }}>
            <StatCard title="Total Topics" value={topics.length.toString()} icon={Layout} iconColor={PRIMARY} subIcon={TrendingUp} subIconColor="#16A34A" subtext="Current Subject" />
          </div>
          <div style={{ flex: '1 1 240px', minWidth: 240 }}>
            <StatCard title="Study Materials" value="148" icon={BookOpen} iconColor={PRIMARY} subIcon={CheckCircle} subIconColor={TEXT_MUTED} subtext="92% Verified" />
          </div>
          <div style={{ flex: '1 1 240px', minWidth: 240 }}>
            <StatCard title="Avg. Readiness" value="84.2%" icon={BarChart2} iconColor={PRIMARY}
              subtext={
                <div style={{ width: '100%', height: 6, background: '#F1F5F9', borderRadius: 3, marginTop: 12, overflow: 'hidden' }}>
                  <div style={{ width: '84%', height: '100%', background: PRIMARY, borderRadius: 3 }} />
                </div>
              }
            />
          </div>
          <div style={{ flex: '1 1 240px', minWidth: 240 }}>
            <StatCard title="Pending Questions" value="34" icon={HelpCircle} iconColor={PRIMARY} subIcon={Clock} subIconColor="#DC2626" subtext="Requires attention" />
          </div>
        </div>

        {/* ── Content Area - Data Grid ── */}
        <div style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, boxShadow: '0 1px 3px rgba(0,0,0,0.05)', overflow: 'hidden' }}>
          {/* Toolbar */}
          <div style={{ padding: '16px 24px', borderBottom: `1px solid ${BORDER}`, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <h3 style={{ fontSize: 14, fontWeight: 700, color: TEXT_MAIN, margin: 0, display: 'flex', alignItems: 'center', gap: 8 }}>
              Topics: {activeSubjectName}
            </h3>
            <div style={{ display: 'flex', gap: 8 }}>
              <button onClick={() => navigate('/revision/topics/new')} style={{ padding: '6px 12px', background: PRIMARY, border: 'none', color: '#fff', cursor: 'pointer', borderRadius: 6, fontSize: 13, fontWeight: 600, display: 'flex', alignItems: 'center', gap: 4 }}>
                <Plus style={{ width: 16, height: 16 }} /> Add Topic
              </button>
              <button style={{ padding: 6, background: 'none', border: 'none', color: TEXT_MUTED, cursor: 'pointer', borderRadius: 6 }} onMouseEnter={e => e.currentTarget.style.background = '#F1F5F9'} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                <List style={{ width: 18, height: 18 }} />
              </button>
              <button style={{ padding: 6, background: 'none', border: 'none', color: TEXT_MUTED, cursor: 'pointer', borderRadius: 6 }} onMouseEnter={e => e.currentTarget.style.background = '#F1F5F9'} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                <Grid style={{ width: 18, height: 18 }} />
              </button>
            </div>
          </div>

          {/* Table */}
          <div style={{ overflowX: 'auto' }}>
            <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left' }}>
              <thead>
                <tr style={{ background: 'rgba(244, 243, 250, 0.5)' }}>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Topic Title</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>ID</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Materials</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Questions</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Readiness</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Status</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em', textAlign: 'center' }}>Actions</th>
                </tr>
              </thead>
              <tbody style={{ borderTop: `1px solid rgba(226, 232, 240, 0.5)` }}>
                {topics.length === 0 ? (
                  <tr><td colSpan={7} style={{ padding: 40, textAlign: 'center', color: TEXT_MUTED }}>No topics found for this subject.</td></tr>
                ) : topics.map((topic, i) => {
                  const isMissing = topic.material_count === 0 && topic.question_count === 0;
                  const progress = topic.question_count > 0 ? 100 : (topic.material_count > 0 ? 50 : 5);
                  const progColor = progress === 100 ? '#22C55E' : (progress >= 50 ? '#F59E0B' : '#EF4444');
                  const status = progress === 100 ? 'Ready' : (progress >= 50 ? 'Reviewing' : 'Incomplete');
                  const statusBg = progress === 100 ? '#DCFCE7' : (progress >= 50 ? '#FEF3C7' : '#FEE2E2');
                  const statusColor = progress === 100 ? '#166534' : (progress >= 50 ? '#B45309' : '#B91C1C');

                  return (
                  <tr key={topic.topic_id}
                      onMouseEnter={() => setHoveredRow(topic.topic_id)}
                      onMouseLeave={() => setHoveredRow(null)}
                      style={{ borderBottom: i < topics.length - 1 ? `1px solid rgba(226, 232, 240, 0.5)` : 'none', background: hoveredRow === topic.topic_id ? '#F8FAFC' : 'transparent', transition: 'background 0.2s' }}>
                    
                    <td style={{ padding: '16px 24px' }}>
                      <div style={{ fontSize: 14, fontWeight: 600, color: PRIMARY, cursor: 'pointer' }}
                           onMouseEnter={e => e.currentTarget.style.textDecoration = 'underline'}
                           onMouseLeave={e => e.currentTarget.style.textDecoration = 'none'}>
                        {topic.topic_name}
                      </div>
                      <div style={{ fontSize: 11, color: TEXT_MUTED, marginTop: 4 }}>Added: {new Date(topic.created_at).toLocaleDateString()}</div>
                    </td>
                    
                    <td style={{ padding: '16px 24px', fontSize: 12, fontFamily: 'monospace', color: TEXT_MUTED }}>
                      TOPIC-{topic.topic_id}
                    </td>
                    
                    <td style={{ padding: '16px 24px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 14, fontWeight: 500, color: isMissing ? '#EF4444' : TEXT_MAIN }}>
                        <File style={{ width: 16, height: 16, color: isMissing ? '#EF4444' : TEXT_MUTED }} />
                        {topic.material_count > 0 ? `${topic.material_count} Items` : 'Missing'}
                      </div>
                    </td>
                    
                    <td style={{ padding: '16px 24px', fontSize: 14, fontWeight: 500, color: TEXT_MAIN }}>
                      {topic.question_count} Items
                    </td>
                    
                    <td style={{ padding: '16px 24px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                        <div style={{ flex: 1, minWidth: 64, height: 4, background: '#E2E8F0', borderRadius: 2, overflow: 'hidden' }}>
                          <div style={{ height: '100%', width: `${progress}%`, background: progColor, borderRadius: 2 }} />
                        </div>
                        <span style={{ fontSize: 12, fontWeight: 700, color: progColor }}>{progress}%</span>
                      </div>
                    </td>
                    
                    <td style={{ padding: '16px 24px' }}>
                      <span style={{ padding: '2px 8px', background: statusBg, color: statusColor, fontSize: 10, fontWeight: 700, textTransform: 'uppercase', borderRadius: 4 }}>
                        {status}
                      </span>
                    </td>
                    
                    <td style={{ padding: '16px 24px', textAlign: 'center' }}>
                      <div style={{ display: 'flex', justifyContent: 'center', gap: 4 }}>
                        {isMissing ? (
                          <button onClick={() => navigate('/revision/topics/new')} style={{ padding: 6, background: 'none', border: 'none', color: PRIMARY, cursor: 'pointer', borderRadius: 8 }} onMouseEnter={e => e.currentTarget.style.background = '#DBEAFE'} onMouseLeave={e => e.currentTarget.style.background = 'transparent'} title="Add Materials">
                            <PlusSquare style={{ width: 18, height: 18 }} />
                          </button>
                        ) : (
                          <button onClick={() => navigate('/revision/topics/new')} style={{ padding: 6, background: 'none', border: 'none', color: PRIMARY, cursor: 'pointer', borderRadius: 8 }} onMouseEnter={e => e.currentTarget.style.background = '#DBEAFE'} onMouseLeave={e => e.currentTarget.style.background = 'transparent'} title="Edit Topic">
                            <Edit2 style={{ width: 18, height: 18 }} />
                          </button>
                        )}
                        <button onClick={() => handleDeleteTopic(topic.topic_id)} style={{ padding: 6, background: 'none', border: 'none', color: '#EF4444', cursor: 'pointer', borderRadius: 8 }} onMouseEnter={e => e.currentTarget.style.background = '#FEE2E2'} onMouseLeave={e => e.currentTarget.style.background = 'transparent'} title="Delete Topic">
                          <Trash2 style={{ width: 18, height: 18 }} />
                        </button>
                      </div>
                    </td>
                  </tr>
                )})}
              </tbody>
            </table>
          </div>

          {/* Add New Topic Row */}
          <div style={{ padding: 24, background: SURFACE, display: 'flex', justifyContent: 'center', borderTop: `1px solid ${BORDER}` }}>
            <button onClick={() => navigate('/revision/topics/new')} style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '8px 24px', border: `2px dashed ${BORDER}`, borderRadius: 8, background: 'transparent', color: TEXT_MUTED, fontSize: 14, fontWeight: 600, cursor: 'pointer', transition: 'all 0.2s' }}
                    onMouseEnter={e => { e.currentTarget.style.borderColor = PRIMARY; e.currentTarget.style.color = PRIMARY; }}
                    onMouseLeave={e => { e.currentTarget.style.borderColor = BORDER; e.currentTarget.style.color = TEXT_MUTED; }}>
              <Plus style={{ width: 20, height: 20 }} /> Add New Topic
            </button>
          </div>
        </div>

      </div>

      {/* ── Footer ── */}
      <footer style={{ padding: '24px', borderTop: `1px solid ${BORDER}`, textAlign: 'center', background: SURFACE, marginTop: 'auto' }}>
        <p style={{ fontSize: 13, color: TEXT_MUTED, margin: 0 }}>
          © 2024 BaroPulse Admin Portal • Enterprise Edition v4.2.1 • All Rights Reserved
        </p>
      </footer>
      
      {/* Quick Action FAB (Optional/From Design) */}
      <div style={{ position: 'fixed', bottom: 32, right: 32, zIndex: 100 }}>
        <button style={{ width: 56, height: 56, borderRadius: '50%', background: PRIMARY, color: '#fff', border: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', cursor: 'pointer', boxShadow: '0 8px 32px rgba(30,58,138,0.3)', transition: 'transform 0.2s' }}
                onMouseEnter={e => e.currentTarget.style.transform = 'scale(1.1)'} onMouseLeave={e => e.currentTarget.style.transform = 'scale(1)'}>
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"></polygon></svg>
        </button>
      </div>

    </div>
  );
};

export default RevisionPage;
