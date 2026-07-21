import React, { useState, useEffect } from 'react';
import {
  Plus, Send, Megaphone, CheckCircle2, AlertCircle, TrendingUp, ArrowDownRight,
  Calendar, ChevronDown, Filter, AlertTriangle, Info, BarChart2, RotateCcw,
  Edit, ChevronLeft, ChevronRight, ArrowRight, Clock
} from 'lucide-react';

import { getNotifications } from '../services/adminApi';

const PRIMARY = '#1E3B8A';
const SURFACE = '#FFFFFF';
const BG = '#F8FAFC';
const BORDER = '#E2E8F0';
const TEXT_MUTED = '#64748B';
const TEXT_MAIN = '#0F172A';

const metrics = [
  { id: 1, title: 'Total Sent (Month)', value: '124,592', subtext: '12% vs last month', subtextColor: '#16A34A', SubIcon: TrendingUp, icon: Send, iconBg: '#E0E7FF', iconColor: PRIMARY },
  { id: 2, title: 'Active Announcements', value: '8', subtext: '4 expiring within 48h', subtextColor: TEXT_MUTED, SubIcon: null, icon: Megaphone, iconBg: '#FFEDD5', iconColor: '#C2410C' },
  { id: 3, title: 'Delivery Rate', value: '99.8%', subtext: '0.2% bounce rate', subtextColor: '#16A34A', SubIcon: ArrowDownRight, icon: CheckCircle2, iconBg: '#DBEAFE', iconColor: PRIMARY },
  { id: 4, title: 'Unread Alerts', value: '14', subtext: 'Requires attention', subtextColor: '#DC2626', SubIcon: null, icon: AlertCircle, iconBg: '#FEE2E2', iconColor: '#DC2626' }
];

// Fallback mock data
const notificationsFallback = [
  { id: '#NTF-8921', title: 'Annual Maintenance Schedule', desc: 'System downtime expected on Sunday...', group: 'All Students', groupBg: '#DBEAFE', groupColor: PRIMARY, type: 'Announcement', TypeIcon: Megaphone, typeColor: PRIMARY, date: '24 Oct, 09:15 AM', status: 'Delivered', statusColor: '#16A34A' },
  { id: '#NTF-8920', title: 'Urgent: Portal Sync Error', desc: 'Data synchronization failure detected...', group: 'Tech Partners', groupBg: '#FFEDD5', groupColor: '#C2410C', type: 'Alert', TypeIcon: AlertTriangle, typeColor: '#DC2626', date: '23 Oct, 11:40 PM', status: 'Failed (3)', statusColor: '#DC2626' },
];

const chartHeights = [50, 40, 60, 40, 50, 100, 60, 30, 40, 80];

export const NotificationsPage = () => {
  const [apiNotifications, setApiNotifications] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [totalCount, setTotalCount] = useState(0);

  useEffect(() => {
    const fetch = async () => {
      try {
        const res = await getNotifications();
        setApiNotifications(res.data.results || []);
        setTotalCount(res.data.count || 0);
      } catch (e) {
        console.error(e);
      } finally {
        setLoading(false);
      }
    };
    fetch();
  }, []);

  const TYPE_ICONS: Record<string, { icon: any; color: string }> = {
    exam: { icon: AlertCircle, color: '#DC2626' },
    scholarship: { icon: Info, color: PRIMARY },
    system: { icon: AlertTriangle, color: '#D97706' },
    community: { icon: Megaphone, color: '#C2410C' },
    ranking: { icon: TrendingUp, color: '#7C3AED' },
    reminder: { icon: Clock, color: '#0369A1' },
    achievement: { icon: CheckCircle2, color: '#16A34A' },
    university: { icon: Info, color: PRIMARY },
  };

  const displayNotifications = apiNotifications.length > 0
    ? apiNotifications.map((n, i) => {
        const tc = TYPE_ICONS[n.notification_type] || { icon: Info, color: PRIMARY };
        const dateStr = n.created_at ? new Date(n.created_at).toLocaleDateString('en-US', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' }) : 'N/A';
        const statusColor = n.sent_at ? '#16A34A' : n.scheduled_for ? TEXT_MUTED : '#D97706';
        const statusLabel = n.sent_at ? 'Delivered' : n.scheduled_for ? 'Scheduled' : 'Pending';
        return {
          id: `#NTF-${n.id}`,
          title: n.title,
          desc: n.message.slice(0, 60) + (n.message.length > 60 ? '...' : ''),
          group: 'All Users', groupBg: '#DBEAFE', groupColor: PRIMARY,
          type: n.notification_type.charAt(0).toUpperCase() + n.notification_type.slice(1),
          TypeIcon: tc.icon, typeColor: tc.color,
          date: dateStr,
          status: statusLabel, statusColor,
          priority: n.priority,
        };
      })
    : notificationsFallback;

  return (
    <div style={{ maxWidth: 1440, margin: '0 auto', display: 'flex', flexDirection: 'column', minHeight: 'calc(100vh - 64px)' }}>
      <div style={{ flex: 1, padding: '32px 32px 60px' }}>
        
        {/* ── Page Header ── */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 32, flexWrap: 'wrap', gap: 16 }}>
          <div>
            <h1 style={{ fontSize: 32, fontWeight: 800, color: PRIMARY, letterSpacing: '-0.02em', margin: 0, fontFamily: 'Lexend, sans-serif' }}>
              Notifications Management
            </h1>
            <p style={{ fontSize: 14, color: TEXT_MUTED, marginTop: 8, margin: '8px 0 0' }}>
              Monitor and dispatch communications across the BaroPulse network.
            </p>
          </div>
          <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 24px', borderRadius: 8, border: 'none', background: PRIMARY, color: '#fff', fontSize: 13, fontWeight: 600, cursor: 'pointer', transition: 'opacity 0.2s', boxShadow: '0 2px 8px rgba(30,58,138,0.2)' }}
                  onMouseEnter={e => e.currentTarget.style.opacity = '0.9'} onMouseLeave={e => e.currentTarget.style.opacity = '1'}>
            <Plus style={{ width: 18, height: 18 }} /> New Notification
          </button>
        </div>

        {/* ── Metrics Row ── */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 24, marginBottom: 32 }}>
          {metrics.map(metric => (
            <div key={metric.id} style={{ background: SURFACE, padding: 24, borderRadius: 12, border: `1px solid ${BORDER}`, display: 'flex', flexDirection: 'column', gap: 8 }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <span style={{ fontSize: 13, fontWeight: 600, color: TEXT_MAIN }}>{metric.title}</span>
                <div style={{ width: 32, height: 32, borderRadius: 8, background: metric.iconBg, color: metric.iconColor, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <metric.icon style={{ width: 16, height: 16 }} />
                </div>
              </div>
              <p style={{ fontSize: 32, fontWeight: 800, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>{metric.value}</p>
              <div style={{ display: 'flex', alignItems: 'center', gap: 4, fontSize: 12, color: metric.subtextColor, marginTop: 4 }}>
                {metric.SubIcon && <metric.SubIcon style={{ width: 14, height: 14 }} />}
                <span>{metric.subtext}</span>
              </div>
            </div>
          ))}
        </div>

        {/* ── Main Table Section ── */}
        <div style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, overflow: 'hidden', marginBottom: 32 }}>
          
          {/* Tabs and Filters */}
          <div style={{ padding: '0 24px', borderBottom: `1px solid ${BORDER}`, display: 'flex', justifyContent: 'space-between', alignItems: 'flex-end', flexWrap: 'wrap', gap: 16 }}>
            <div style={{ display: 'flex', gap: 32 }}>
              <button style={{ padding: '20px 0 16px', background: 'none', border: 'none', borderBottom: `2px solid ${PRIMARY}`, color: PRIMARY, fontSize: 13, fontWeight: 700, cursor: 'pointer' }}>All Broadcasts</button>
              <button style={{ padding: '20px 0 16px', background: 'none', border: 'none', borderBottom: '2px solid transparent', color: TEXT_MUTED, fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>System Alerts</button>
              <button style={{ padding: '20px 0 16px', background: 'none', border: 'none', borderBottom: '2px solid transparent', color: TEXT_MUTED, fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>Scheduled Messages</button>
              <button style={{ padding: '20px 0 16px', background: 'none', border: 'none', borderBottom: '2px solid transparent', color: TEXT_MUTED, fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>Archive</button>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: 12, paddingBottom: 12 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '8px 12px', border: `1px solid ${BORDER}`, borderRadius: 8, background: SURFACE }}>
                <Calendar style={{ width: 16, height: 16, color: TEXT_MUTED }} />
                <span style={{ fontSize: 13, fontWeight: 600, color: TEXT_MAIN }}>Oct 1 - Oct 31</span>
                <ChevronDown style={{ width: 16, height: 16, color: TEXT_MUTED }} />
              </div>
              <button style={{ padding: 8, background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 8, color: TEXT_MUTED, cursor: 'pointer' }}>
                <Filter style={{ width: 18, height: 18 }} />
              </button>
            </div>
          </div>

          {/* Table */}
          <div style={{ overflowX: 'auto' }}>
            <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left' }}>
              <thead style={{ background: BG }}>
                <tr style={{ borderBottom: `1px solid ${BORDER}` }}>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>ID</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Title/Subject</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Recipient Group</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Type</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Sent Date</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Status</th>
                  <th style={{ padding: '16px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Actions</th>
                </tr>
              </thead>
              <tbody>
                {loading ? (
                  <tr><td colSpan={7} style={{ textAlign: 'center', padding: 40, color: TEXT_MUTED }}>Loading notifications...</td></tr>
                ) : displayNotifications.length === 0 ? (
                  <tr><td colSpan={7} style={{ textAlign: 'center', padding: 40, color: TEXT_MUTED }}>No notifications found.</td></tr>
                ) : displayNotifications.map((notif, i) => (
                  <tr key={notif.id} style={{ borderTop: i === 0 ? 'none' : `1px solid ${BORDER}`, transition: 'background 0.2s', cursor: 'pointer' }}
                      onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}
                      className="group">
                    <td style={{ padding: '16px 24px', fontSize: 13, fontFamily: 'monospace', color: TEXT_MUTED }}>{notif.id}</td>
                    <td style={{ padding: '16px 24px' }}>
                      <div style={{ fontSize: 13, fontWeight: 600, color: TEXT_MAIN, marginBottom: 4 }}>{notif.title}</div>
                      <div style={{ fontSize: 12, color: TEXT_MUTED }}>{notif.desc}</div>
                    </td>
                    <td style={{ padding: '16px 24px' }}>
                      <span style={{ padding: '4px 10px', background: notif.groupBg, color: notif.groupColor, fontSize: 11, fontWeight: 600, borderRadius: 100 }}>
                        {notif.group}
                      </span>
                    </td>
                    <td style={{ padding: '16px 24px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 13, color: TEXT_MAIN }}>
                        <notif.TypeIcon style={{ width: 16, height: 16, color: notif.typeColor }} /> {notif.type}
                      </div>
                    </td>
                    <td style={{ padding: '16px 24px', fontSize: 12, color: TEXT_MUTED }}>
                      {notif.date}
                    </td>
                    <td style={{ padding: '16px 24px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 12, fontWeight: 600, color: notif.statusColor }}>
                        <div style={{ width: 6, height: 6, borderRadius: '50%', background: notif.statusColor }}></div>
                        {notif.status}
                      </div>
                    </td>
                    <td style={{ padding: '16px 24px' }}>
                      <div style={{ display: 'flex', gap: 8, opacity: 0 }} className="group-hover:opacity-100 transition-opacity">
                        <button style={{ padding: 4, background: 'none', border: 'none', color: TEXT_MUTED, cursor: 'pointer', borderRadius: 4 }} title="View Analytics"><BarChart2 style={{ width: 18, height: 18 }} /></button>
                        <button style={{ padding: 4, background: 'none', border: 'none', color: TEXT_MUTED, cursor: 'pointer', borderRadius: 4 }} title="Resend"><RotateCcw style={{ width: 18, height: 18 }} /></button>
                        <button style={{ padding: 4, background: 'none', border: 'none', color: TEXT_MUTED, cursor: 'pointer', borderRadius: 4 }} title="Edit"><Edit style={{ width: 18, height: 18 }} /></button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* Pagination */}
          <div style={{ padding: '16px 24px', borderTop: `1px solid ${BORDER}`, display: 'flex', justifyContent: 'space-between', alignItems: 'center', background: SURFACE }}>
            <span style={{ fontSize: 13, color: TEXT_MUTED }}>Showing {displayNotifications.length} of {loading ? '...' : totalCount} results</span>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
              <button style={{ padding: 8, background: 'none', border: 'none', color: TEXT_MUTED, cursor: 'not-allowed', opacity: 0.5 }}><ChevronLeft style={{ width: 16, height: 16 }} /></button>
              <button style={{ width: 32, height: 32, borderRadius: 8, background: PRIMARY, color: '#fff', border: 'none', fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>1</button>
              <button style={{ width: 32, height: 32, borderRadius: 8, background: 'transparent', color: TEXT_MUTED, border: 'none', fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>2</button>
              <button style={{ width: 32, height: 32, borderRadius: 8, background: 'transparent', color: TEXT_MUTED, border: 'none', fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>3</button>
              <span style={{ color: TEXT_MUTED }}>...</span>
              <button style={{ width: 32, height: 32, borderRadius: 8, background: 'transparent', color: TEXT_MUTED, border: 'none', fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>245</button>
              <button style={{ padding: 8, background: 'none', border: 'none', color: TEXT_MUTED, cursor: 'pointer' }}><ChevronRight style={{ width: 16, height: 16 }} /></button>
            </div>
          </div>
        </div>

        {/* ── Bottom Section: Insights ── */}
        <div style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: 24 }}>
          
          {/* Engagement Trends */}
          <div style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, padding: 24 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 24 }}>
              <h3 style={{ fontSize: 18, fontWeight: 700, color: PRIMARY, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Engagement Trends</h3>
              <button style={{ display: 'flex', alignItems: 'center', gap: 4, background: 'none', border: 'none', color: PRIMARY, fontSize: 13, fontWeight: 600, cursor: 'pointer' }} onMouseEnter={e => e.currentTarget.style.textDecoration = 'underline'} onMouseLeave={e => e.currentTarget.style.textDecoration = 'none'}>
                View Report <ArrowRight style={{ width: 16, height: 16 }} />
              </button>
            </div>
            <div style={{ height: 200, border: `1px dashed ${BORDER}`, borderRadius: 8, background: 'rgba(248,250,252,0.5)', position: 'relative', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <div style={{ position: 'absolute', inset: 'auto 16px 16px 16px', height: '80%', display: 'flex', alignItems: 'flex-end', gap: 8 }}>
                {chartHeights.map((h, i) => (
                  <div key={i} style={{ flex: 1, height: `${h}%`, background: PRIMARY, borderRadius: '2px 2px 0 0', opacity: 0.2 + (i / chartHeights.length) * 0.8 }}></div>
                ))}
              </div>
              <div style={{ position: 'relative', zIndex: 10, background: 'rgba(255,255,255,0.9)', padding: '6px 16px', borderRadius: 100, fontSize: 13, fontWeight: 600, color: TEXT_MUTED, boxShadow: '0 2px 8px rgba(0,0,0,0.05)' }}>
                Notification Open Rate (7-Day Rolling Average)
              </div>
            </div>
          </div>

          {/* Priority Alerts */}
          <div style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, padding: 24 }}>
            <h3 style={{ fontSize: 18, fontWeight: 700, color: PRIMARY, margin: '0 0 24px', fontFamily: 'Lexend, sans-serif' }}>Priority Alerts</h3>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
              <div style={{ display: 'flex', gap: 12, padding: 16, background: '#FEF2F2', border: '1px solid #FECACA', borderRadius: 8 }}>
                <AlertTriangle style={{ width: 20, height: 20, color: '#DC2626', flexShrink: 0 }} />
                <div>
                  <h4 style={{ fontSize: 13, fontWeight: 700, color: TEXT_MAIN, margin: '0 0 4px' }}>Critical Sync Fail</h4>
                  <p style={{ fontSize: 12, color: TEXT_MUTED, margin: 0 }}>Portal API responded with 503 for 14 minutes.</p>
                </div>
              </div>
              
              <div style={{ display: 'flex', gap: 12, padding: 16, background: '#F8FAFC', border: `1px solid ${BORDER}`, borderRadius: 8 }}>
                <Clock style={{ width: 20, height: 20, color: PRIMARY, flexShrink: 0 }} />
                <div>
                  <h4 style={{ fontSize: 13, fontWeight: 700, color: TEXT_MAIN, margin: '0 0 4px' }}>Queue Congestion</h4>
                  <p style={{ fontSize: 12, color: TEXT_MUTED, margin: 0 }}>Batch #902 is experiencing a 3m delay.</p>
                </div>
              </div>

              <button style={{ width: '100%', padding: '10px 0', background: BG, border: 'none', borderRadius: 8, fontSize: 13, fontWeight: 600, color: TEXT_MUTED, cursor: 'pointer', transition: 'background 0.2s' }}
                      onMouseEnter={e => e.currentTarget.style.background = '#E2E8F0'} onMouseLeave={e => e.currentTarget.style.background = BG}>
                Clear All Resolved
              </button>
            </div>
          </div>

        </div>

      </div>

      <style>{`
        .group:hover .group-hover\\:opacity-100 {
          opacity: 1 !important;
        }
      `}</style>
    </div>
  );
};

export default NotificationsPage;
