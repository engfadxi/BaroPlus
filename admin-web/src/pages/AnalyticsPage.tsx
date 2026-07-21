import React, { useState } from 'react';
import {
  Calendar, ChevronDown, Download, Star, CheckSquare, Users, FileText,
  TrendingUp, MoreVertical, Building2
} from 'lucide-react';

// @ts-ignore
import html2pdf from 'html2pdf.js';

const PRIMARY = '#1E3B8A';
const SURFACE = '#FFFFFF';
const BG = '#F8FAFC';
const BORDER = '#E2E8F0';
const TEXT_MUTED = '#64748B';
const TEXT_MAIN = '#0F172A';

const metrics = [
  { id: 1, title: 'Avg. Exam Score', value: '76.4%', trend: '2.1%', icon: Star },
  { id: 2, title: 'Revision Completion', value: '84%', trend: '5%', icon: CheckSquare },
  { id: 3, title: 'Active Study Groups', value: '1,248', trend: null, icon: Users },
  { id: 4, title: 'Scholarship App. Success', value: '18%', trend: null, icon: FileText }
];

const subjects = [
  { id: 1, name: 'Mathematics', engagement: '92%', val: 92 },
  { id: 2, name: 'Physical Sciences', engagement: '78%', val: 78 },
  { id: 3, name: 'Biology & Life Sciences', engagement: '64%', val: 64 },
  { id: 4, name: 'English Literature', engagement: '45%', val: 45 }
];

const schools = [
  { id: 1, name: 'St. Jude Academy', students: '4,280', score: '88.4%', scoreVal: 88.4, grade: 'EXCELLENT', gradeBg: '#DCFCE7', gradeColor: '#166534' },
  { id: 2, name: 'Beacon Hills High', students: '3,150', score: '82.1%', scoreVal: 82.1, grade: 'EXCELLENT', gradeBg: '#DCFCE7', gradeColor: '#166534' },
  { id: 3, name: 'Nexus International', students: '1,890', score: '76.8%', scoreVal: 76.8, grade: 'ABOVE AVG', gradeBg: '#DBEAFE', gradeColor: '#1E3B8A' },
  { id: 4, name: 'Victoria Lakes Sec.', students: '5,520', score: '74.2%', scoreVal: 74.2, grade: 'ABOVE AVG', gradeBg: '#DBEAFE', gradeColor: '#1E3B8A' }
];

const chartHeights = [25, 40, 60, 50, 80, 100, 75, 80, 40, 60];

export const AnalyticsPage = () => {
  const [isExporting, setIsExporting] = useState(false);

  const handleDownloadPDF = () => {
    setIsExporting(true);
    const element = document.getElementById('report-content');
    
    // We add a class or modify style temporarily if needed, but html2pdf handles it well.
    const opt = {
      margin:       0.5,
      filename:     'Eduportal_Analytics_Report.pdf',
      image:        { type: 'jpeg', quality: 0.98 },
      html2canvas:  { scale: 2, useCORS: true },
      jsPDF:        { unit: 'in', format: 'a4', orientation: 'landscape' }
    };

    html2pdf().set(opt).from(element).save().then(() => {
      setIsExporting(false);
    });
  };

  return (
    <div id="report-content" style={{ maxWidth: 1440, margin: '0 auto', display: 'flex', flexDirection: 'column', minHeight: 'calc(100vh - 64px)', background: BG }}>
      <div style={{ flex: 1, padding: '32px 32px 60px', display: 'flex', flexDirection: 'column', gap: 24 }}>
        
        {/* ── Page Header ── */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: 16, marginBottom: 8 }}>
          <div>
            <h1 style={{ fontSize: 32, fontWeight: 800, color: PRIMARY, letterSpacing: '-0.02em', margin: 0, fontFamily: 'Lexend, sans-serif' }}>
              Reports & Analytics
            </h1>
            <p style={{ fontSize: 14, color: TEXT_MUTED, marginTop: 8, margin: '8px 0 0' }}>
              Institutional performance tracking and engagement metrics.
            </p>
          </div>
          <div style={{ display: 'flex', gap: 12 }}>
            <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 16px', borderRadius: 8, border: `1px solid ${BORDER}`, background: SURFACE, color: TEXT_MAIN, fontSize: 13, fontWeight: 600, cursor: 'pointer', transition: 'background 0.2s' }}
                    onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = SURFACE}>
              <Calendar style={{ width: 18, height: 18, color: TEXT_MUTED }} /> Last 30 Days <ChevronDown style={{ width: 16, height: 16, color: TEXT_MUTED }} />
            </button>
            <button 
                    onClick={handleDownloadPDF}
                    disabled={isExporting}
                    style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 24px', borderRadius: 8, border: 'none', background: isExporting ? '#64748b' : PRIMARY, color: '#fff', fontSize: 13, fontWeight: 600, cursor: isExporting ? 'wait' : 'pointer', transition: 'opacity 0.2s', boxShadow: '0 2px 8px rgba(30,58,138,0.2)' }}
                    onMouseEnter={e => { if(!isExporting) e.currentTarget.style.opacity = '0.9'; }} 
                    onMouseLeave={e => { if(!isExporting) e.currentTarget.style.opacity = '1'; }}>
              <Download style={{ width: 18, height: 18 }} /> {isExporting ? 'Generating PDF...' : 'Export Report'}
            </button>
          </div>
        </div>

        {/* ── Row 1: Key Metric Cards ── */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 24 }}>
          {metrics.map(metric => (
            <div key={metric.id} style={{ background: SURFACE, padding: 24, borderRadius: 12, border: `1px solid ${BORDER}` }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 16 }}>
                <div style={{ width: 40, height: 40, borderRadius: 8, background: '#EFF6FF', color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <metric.icon style={{ width: 20, height: 20 }} />
                </div>
                {metric.trend && (
                  <span style={{ display: 'flex', alignItems: 'center', gap: 4, fontSize: 13, fontWeight: 700, color: '#16A34A' }}>
                    <TrendingUp style={{ width: 16, height: 16 }} /> {metric.trend}
                  </span>
                )}
              </div>
              <p style={{ fontSize: 13, fontWeight: 600, color: TEXT_MUTED, margin: '0 0 4px' }}>{metric.title}</p>
              <h3 style={{ fontSize: 24, fontWeight: 800, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>{metric.value}</h3>
            </div>
          ))}
        </div>

        {/* ── Row 2: Large Chart Area ── */}
        <div style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, padding: 32, overflow: 'hidden' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 32, flexWrap: 'wrap', gap: 16 }}>
            <div>
              <h2 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: '0 0 4px', fontFamily: 'Lexend, sans-serif' }}>Student Performance Trends</h2>
              <p style={{ fontSize: 13, color: TEXT_MUTED, margin: 0 }}>Historical exam score distribution over the last 30 days</p>
            </div>
            <div style={{ display: 'flex', gap: 16 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 12, height: 12, borderRadius: '50%', background: PRIMARY }}></div>
                <span style={{ fontSize: 13, fontWeight: 600, color: TEXT_MAIN }}>Mock Exams</span>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 12, height: 12, borderRadius: '50%', background: '#93C5FD' }}></div>
                <span style={{ fontSize: 13, fontWeight: 600, color: TEXT_MAIN }}>Smart Exams</span>
              </div>
            </div>
          </div>
          
          <div style={{ height: 320, position: 'relative' }}>
            <div style={{ position: 'absolute', inset: '0 0 32px 0', display: 'flex', alignItems: 'flex-end', justifyContent: 'space-around', padding: '0 32px', borderBottom: `1px solid ${BORDER}`, borderLeft: `1px solid ${BORDER}` }}>
              {chartHeights.map((h, i) => (
                <div key={i} style={{ width: 16, height: `${h}%`, background: i % 2 === 0 ? '#93C5FD' : PRIMARY, borderRadius: '4px 4px 0 0', opacity: i % 2 === 0 ? 0.8 : 1 }}></div>
              ))}
            </div>
            <div style={{ position: 'absolute', bottom: 0, left: 0, right: 0, height: 32, display: 'flex', justifyContent: 'space-around', alignItems: 'center', padding: '0 32px', paddingLeft: 64 }}>
              <span style={{ fontSize: 12, fontWeight: 600, color: TEXT_MUTED, fontFamily: 'monospace' }}>W1</span>
              <span style={{ fontSize: 12, fontWeight: 600, color: TEXT_MUTED, fontFamily: 'monospace' }}>W2</span>
              <span style={{ fontSize: 12, fontWeight: 600, color: TEXT_MUTED, fontFamily: 'monospace' }}>W3</span>
              <span style={{ fontSize: 12, fontWeight: 600, color: TEXT_MUTED, fontFamily: 'monospace' }}>W4</span>
              <span style={{ fontSize: 12, fontWeight: 600, color: TEXT_MUTED, fontFamily: 'monospace' }}>W5</span>
            </div>
          </div>
        </div>

        {/* ── Row 3: Grid (2/3 and 1/3) ── */}
        <div style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: 24 }}>
          
          {/* Subject Popularity */}
          <div style={{ background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 12, padding: 24, display: 'flex', flexDirection: 'column' }}>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 24 }}>
              <h2 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Subject Popularity & Performance</h2>
              <button style={{ padding: 4, background: 'none', border: 'none', color: TEXT_MUTED, cursor: 'pointer', borderRadius: 6 }} onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                <MoreVertical style={{ width: 20, height: 20 }} />
              </button>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 24, flex: 1, justifyContent: 'center' }}>
              {subjects.map(subj => (
                <div key={subj.id}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 8 }}>
                    <span style={{ fontSize: 13, fontWeight: 600, color: TEXT_MAIN }}>{subj.name}</span>
                    <span style={{ fontSize: 13, fontWeight: 600, color: PRIMARY }}>{subj.engagement}</span>
                  </div>
                  <div style={{ width: '100%', height: 8, background: BG, borderRadius: 4, overflow: 'hidden' }}>
                    <div style={{ width: `${subj.val}%`, height: '100%', background: PRIMARY, borderRadius: 4 }}></div>
                  </div>
                </div>
              ))}
            </div>
          </div>

          {/* Regional Growth Map */}
          <div style={{ background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 12, padding: 24, display: 'flex', flexDirection: 'column' }}>
            <h2 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: '0 0 24px', fontFamily: 'Lexend, sans-serif' }}>Regional Growth Map</h2>
            <div style={{ flex: 1, position: 'relative', minHeight: 250, borderRadius: 8, overflow: 'hidden', background: BG }}>
              <img src="https://images.unsplash.com/photo-1524661135-423995f22d0b?q=80&w=600&auto=format&fit=crop" alt="Map" style={{ width: '100%', height: '100%', objectFit: 'cover', opacity: 0.5, filter: 'grayscale(100%)' }} />
              
              <div style={{ position: 'absolute', top: '25%', left: '33%', width: 12, height: 12, background: PRIMARY, borderRadius: '50%' }}>
                <div style={{ width: '100%', height: '100%', background: PRIMARY, borderRadius: '50%', animation: 'ping 1.5s cubic-bezier(0, 0, 0.2, 1) infinite' }}></div>
              </div>
              <div style={{ position: 'absolute', bottom: '33%', right: '25%', width: 12, height: 12, background: PRIMARY, borderRadius: '50%' }}>
                <div style={{ width: '100%', height: '100%', background: PRIMARY, borderRadius: '50%', animation: 'ping 1.5s cubic-bezier(0, 0, 0.2, 1) infinite', animationDelay: '0.5s' }}></div>
              </div>
            </div>
            <div style={{ marginTop: 24 }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <span style={{ fontSize: 13, fontWeight: 600, color: TEXT_MUTED }}>Top Region</span>
                <span style={{ fontSize: 13, fontWeight: 600, color: PRIMARY }}>Nairobi Metro (+12%)</span>
              </div>
            </div>
          </div>

        </div>

        {/* ── Bottom Section: Top Performing Schools ── */}
        <div style={{ background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 12, overflow: 'hidden' }}>
          <div style={{ padding: '20px 24px', borderBottom: `1px solid ${BORDER}`, display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
            <h2 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Top Performing Schools</h2>
            <button style={{ background: 'none', border: 'none', color: PRIMARY, fontSize: 13, fontWeight: 600, cursor: 'pointer' }} onMouseEnter={e => e.currentTarget.style.textDecoration = 'underline'} onMouseLeave={e => e.currentTarget.style.textDecoration = 'none'}>
              View All Institutions
            </button>
          </div>
          <div style={{ overflowX: 'auto' }}>
            <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left' }}>
              <thead style={{ background: BG }}>
                <tr style={{ borderBottom: `1px solid ${BORDER}` }}>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Institution Name</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Total Students</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Avg. Score</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em', textAlign: 'right' }}>Performance Grade</th>
                </tr>
              </thead>
              <tbody>
                {schools.map((school, i) => (
                  <tr key={school.id} style={{ borderTop: i === 0 ? 'none' : `1px solid ${BORDER}`, transition: 'background 0.2s', cursor: 'pointer' }}
                      onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                    <td style={{ padding: '16px 24px', display: 'flex', alignItems: 'center', gap: 12 }}>
                      <div style={{ width: 32, height: 32, borderRadius: 8, background: '#DBEAFE', color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                        <Building2 style={{ width: 16, height: 16 }} />
                      </div>
                      <span style={{ fontSize: 13, fontWeight: 600, color: TEXT_MAIN }}>{school.name}</span>
                    </td>
                    <td style={{ padding: '16px 24px', fontSize: 13, color: TEXT_MUTED }}>
                      {school.students}
                    </td>
                    <td style={{ padding: '16px 24px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                        <span style={{ fontSize: 13, fontWeight: 600, fontFamily: 'monospace', color: TEXT_MAIN }}>{school.score}</span>
                        <div style={{ width: 64, height: 6, background: BG, borderRadius: 3 }}>
                          <div style={{ width: `${school.scoreVal}%`, height: '100%', background: PRIMARY, borderRadius: 3 }}></div>
                        </div>
                      </div>
                    </td>
                    <td style={{ padding: '16px 24px', textAlign: 'right' }}>
                      <span style={{ padding: '4px 8px', background: school.gradeBg, color: school.gradeColor, fontSize: 10, fontWeight: 700, borderRadius: 4 }}>
                        {school.grade}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

      </div>
      
      {/* Required style block for the ping animation if it's not present natively */}
      <style>{`
        @keyframes ping {
          75%, 100% {
            transform: scale(2);
            opacity: 0;
          }
        }
      `}</style>
    </div>
  );
};

export default AnalyticsPage;
