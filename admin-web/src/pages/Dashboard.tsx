import React, { useState, useEffect } from 'react';
import api from '../services/api';
import {
  TrendingUp, TrendingDown, User, Users, FileText, Activity,
  UserPlus, FileEdit, LineChart as ChartIcon, Megaphone, MoreVertical,
  ChevronRight, Home
} from 'lucide-react';
import {
  AreaChart, Area, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer,
  PieChart, Pie, Cell,
} from 'recharts';

const PRIMARY = '#1E3A8A';
const CARD: React.CSSProperties = {
  background: '#fff',
  borderRadius: 16,
  border: '1px solid #E5E7EB',
};

// ── Data ──────────────────────────────────────────────────────────────────────
const areaData = [
  { day: 'DAY 01', students: 300, exams: 200 },
  { day: 'DAY 05', students: 400, exams: 250 },
  { day: 'DAY 10', students: 350, exams: 230 },
  { day: 'DAY 15', students: 550, exams: 320 },
  { day: 'DAY 20', students: 450, exams: 420 },
  { day: 'DAY 25', students: 650, exams: 400 },
  { day: 'DAY 30', students: 580, exams: 500 },
];

const pieData = [
  { name: 'Biology',     value: 40, color: '#1E3A8A' },
  { name: 'Mathematics', value: 25, color: '#0D9488' },
  { name: 'Physics',     value: 20, color: '#9333EA' },
  { name: 'Other',       value: 15, color: '#F59E0B' },
];

const activityRows = [
  { id: 1, action: 'Ahmed H. updated Biology questions',        staff: 'Ahmed Hassani',  time: '2 mins ago',  status: 'Success'       },
  { id: 2, action: 'New University Application from Stanford',  staff: 'System Bot',     time: '15 mins ago', status: 'Pending'       },
  { id: 3, action: 'Scholarship batch #442 published',          staff: 'Sarah Jenkins',  time: '1 hr ago',    status: 'Success'       },
  { id: 4, action: 'Database optimization triggered',           staff: 'DevOps Admin',   time: '3 hrs ago',   status: 'In Progress'   },
  { id: 5, action: 'Flagged exam attempt #9021 for review',     staff: 'Integrity Team', time: 'Yesterday',   status: 'High Priority' },
];

const upcomingTasks = [
  { title: 'Pending Application Reviews', due: 'DUE: TODAY, 5:00 PM', desc: 'Review 12 pending international student scholarship applications for the Summer intake.', color: '#F59E0B' },
  { title: 'Scheduled Maintenance',       due: 'DUE: TOMORROW, 2:00 AM', desc: 'System-wide backup and server optimization for Mock Exam server node #4.',               color: '#3B82F6' },
  { title: 'Staff Coordination Meeting',  due: 'DUE: WEDNESDAY, 10:00 AM', desc: 'Monthly alignment with academic leads regarding New Revision modules.',                  color: '#22C55E' },
];

const STATUS_STYLE: Record<string, React.CSSProperties> = {
  'Success':       { background: '#DCFCE7', color: '#16A34A' },
  'Pending':       { background: '#FEF3C7', color: '#B45309' },
  'In Progress':   { background: '#DBEAFE', color: '#1D4ED8' },
  'High Priority': { background: '#FEE2E2', color: '#B91C1C' },
};

// ── Sparkline ─────────────────────────────────────────────────────────────────
const SparkLine = ({ data, color }: { data: { v: number }[]; color: string }) => (
  <ResponsiveContainer width="100%" height={52}>
    <AreaChart data={data} margin={{ top: 8, right: 0, left: 0, bottom: 0 }}>
      <defs>
        <linearGradient id={`sg${color.replace('#','')}`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="5%"  stopColor={color} stopOpacity={0.18} />
          <stop offset="95%" stopColor={color} stopOpacity={0}    />
        </linearGradient>
      </defs>
      <Area type="monotone" dataKey="v" stroke={color} strokeWidth={2.5} fill={`url(#sg${color.replace('#','')})`} dot={false} isAnimationActive={false} />
    </AreaChart>
  </ResponsiveContainer>
);

// ── Stat Card ─────────────────────────────────────────────────────────────────
interface StatCardProps {
  title: string; value: string; change: number;
  icon: React.ElementType; iconBg: string; iconColor: string;
  trendColor: string; sparkData: { v: number }[];
}

const StatCard = ({ title, value, change, icon: Icon, iconBg, iconColor, trendColor, sparkData }: StatCardProps) => {
  const pos = change >= 0;
  return (
    <div style={{ ...CARD, display: 'flex', flexDirection: 'column', transition: 'box-shadow 0.2s' }}
      onMouseEnter={e => (e.currentTarget.style.boxShadow = '0 4px 16px rgba(0,0,0,0.08)')}
      onMouseLeave={e => (e.currentTarget.style.boxShadow = 'none')}>
      <div style={{ padding: '24px 24px 0' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 20 }}>
          {/* Icon */}
          <div style={{ width: 44, height: 44, borderRadius: 10, background: iconBg, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <Icon style={{ width: 20, height: 20, color: iconColor }} />
          </div>
          {/* Badge */}
          <div style={{ display: 'flex', alignItems: 'center', gap: 4, padding: '4px 10px', borderRadius: 100, fontSize: 12, fontWeight: 700, background: pos ? '#DCFCE7' : '#FEE2E2', color: pos ? '#16A34A' : '#B91C1C' }}>
            {pos ? <TrendingUp style={{ width: 12, height: 12 }} /> : <TrendingDown style={{ width: 12, height: 12 }} />}
            {pos ? '+' : ''}{change}%
          </div>
        </div>
        <div style={{ fontSize: 13, color: '#64748B', fontWeight: 500, marginBottom: 4 }}>{title}</div>
        <div style={{ fontSize: 32, fontWeight: 800, color: '#0F172A', lineHeight: 1.1 }}>{value}</div>
      </div>
      {/* Sparkline flush to bottom */}
      <div style={{ marginTop: 'auto' }}>
        <SparkLine data={sparkData} color={trendColor} />
      </div>
    </div>
  );
};

// ── Section label ─────────────────────────────────────────────────────────────
const SectionTitle = ({ children }: { children: React.ReactNode }) => (
  <div style={{ fontSize: 17, fontWeight: 700, color: PRIMARY, letterSpacing: '-0.01em' }}>{children}</div>
);

// ── Dashboard ─────────────────────────────────────────────────────────────────
import { useNavigate } from 'react-router-dom';

const Dashboard = () => {
  const navigate = useNavigate();
  const [range, setRange] = useState<'7' | '30'>('30');
  const [stats, setStats] = useState({
    total_students: 0,
    active_students: 0,
    exams_taken: 0,
    avg_score: 0,
    total_exams: 0,
    total_questions: 0,
  });
  const [chartData, setChartData] = useState<any[]>(areaData);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchDashboardData = async () => {
      try {
        const response = await api.get('/api/admin/dashboard/');
        setStats(response.data.stats);
        if (response.data.area_data && response.data.area_data.length > 0) {
          // Map backend area_data format to recharts format
          setChartData(response.data.area_data.map((d: any) => ({
            day: d.day,
            students: d.students,
            exams: d.exams,
          })));
        }
      } catch (error) {
        console.error('Error fetching dashboard data:', error);
      } finally {
        setLoading(false);
      }
    };
    fetchDashboardData();
  }, []);

  return (
    <div style={{ maxWidth: 1600, margin: '0 auto' }}>

      {/* Breadcrumb */}
      <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 28, color: '#64748B' }}>
        <Home style={{ width: 16, height: 16 }} />
        <span style={{ fontSize: 13, fontWeight: 500 }}>Home</span>
        <ChevronRight style={{ width: 14, height: 14, color: '#CBD5E1' }} />
        <span style={{ fontSize: 13, fontWeight: 700, color: PRIMARY }}>Dashboard</span>
      </div>

      {/* ── STAT CARDS ── */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 24, marginBottom: 24 }}>
        <StatCard title="Total Students"  value={loading ? '...' : stats.total_students.toLocaleString()} change={12.5} icon={User}     iconBg="#EFF6FF" iconColor={PRIMARY}   trendColor="#94A3B8" sparkData={[{v:4},{v:2},{v:3},{v:2},{v:4},{v:3},{v:5}]} />
        <StatCard title="Exams Published" value={loading ? '...' : stats.total_exams.toLocaleString()}   change={4.2}  icon={Users}    iconBg="#F0FDF4" iconColor="#22C55E"  trendColor="#22C55E" sparkData={[{v:3},{v:2},{v:4},{v:5},{v:4},{v:6},{v:5}]} />
        <StatCard title="Exams Taken"     value={loading ? '...' : stats.exams_taken.toLocaleString()}   change={-1.8} icon={FileText} iconBg="#FFFBEB" iconColor="#F59E0B" trendColor="#F59E0B" sparkData={[{v:5},{v:6},{v:4},{v:5},{v:3},{v:4},{v:2}]} />
        <StatCard title="Avg Exam Score"  value={loading ? '...' : `${stats.avg_score}%`}                change={8.4}  icon={Activity} iconBg="#F5F3FF" iconColor="#9333EA" trendColor="#9333EA" sparkData={[{v:2},{v:4},{v:3},{v:5},{v:4},{v:6},{v:7}]} />
      </div>

      {/* ── MAIN CONTENT ── */}
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 380px', gap: 24 }}>

        {/* LEFT COL */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>

          {/* Platform Health */}
          <div style={CARD}>
            <div style={{ padding: '20px 24px', borderBottom: '1px solid #E5E7EB', display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: 12 }}>
              <div>
                <SectionTitle>Platform Health</SectionTitle>
                <div style={{ fontSize: 12, color: '#94A3B8', marginTop: 4 }}>Real-time student growth and engagement metrics</div>
              </div>
              <div style={{ display: 'flex', gap: 8 }}>
                {(['7', '30'] as const).map(r => (
                  <button key={r} onClick={() => setRange(r)} style={{
                    padding: '6px 14px', borderRadius: 100, fontSize: 12, fontWeight: 600, cursor: 'pointer', transition: 'all 0.15s',
                    background: range === r ? PRIMARY : '#fff', color: range === r ? '#fff' : '#64748B',
                    border: range === r ? `1px solid ${PRIMARY}` : '1px solid #E5E7EB',
                  }}>
                    Last {r} Days
                  </button>
                ))}
              </div>
            </div>
            <div style={{ padding: '24px', height: 360 }}>
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={chartData} margin={{ top: 0, right: 0, left: -20, bottom: 0 }}>
                  <defs>
                    <linearGradient id="gS" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%"  stopColor={PRIMARY}  stopOpacity={0.18} />
                      <stop offset="95%" stopColor={PRIMARY}  stopOpacity={0}    />
                    </linearGradient>
                    <linearGradient id="gE" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%"  stopColor="#0D9488" stopOpacity={0.18} />
                      <stop offset="95%" stopColor="#0D9488" stopOpacity={0}    />
                    </linearGradient>
                  </defs>
                  <CartesianGrid vertical={false} stroke="#F1F5F9" />
                  <XAxis dataKey="day" tick={{ fontSize: 10, fill: '#94A3B8', fontWeight: 600 }} axisLine={false} tickLine={false} dy={12} />
                  <YAxis tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                  <Tooltip contentStyle={{ borderRadius: 8, border: '1px solid #E5E7EB', fontSize: 12, boxShadow: '0 4px 6px -1px rgba(0,0,0,0.05)' }} labelStyle={{ fontWeight: 600 }} />
                  <Area type="linear" dataKey="students" name="Student Growth"     stroke={PRIMARY}  strokeWidth={2.5} fill="url(#gS)" />
                  <Area type="linear" dataKey="exams"    name="Exam Participation" stroke="#0D9488" strokeWidth={2.5} strokeDasharray="6 4" fill="url(#gE)" />
                </AreaChart>
              </ResponsiveContainer>
            </div>
            <div style={{ padding: '12px 24px', background: '#F8FAFC', borderTop: '1px solid #E5E7EB', borderRadius: '0 0 16px 16px', display: 'flex', gap: 28 }}>
              {[{ color: PRIMARY, label: 'Student Growth' }, { color: '#0D9488', label: 'Exam Participation' }].map(l => (
                <div key={l.label} style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                  <div style={{ width: 10, height: 10, borderRadius: '50%', background: l.color }} />
                  <span style={{ fontSize: 12, fontWeight: 600, color: '#374151' }}>{l.label}</span>
                </div>
              ))}
            </div>
          </div>

          {/* Recent Activity */}
          <div style={{ ...CARD, overflow: 'hidden' }}>
            <div style={{ padding: '20px 24px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <SectionTitle>Recent Activity</SectionTitle>
              <button style={{ fontSize: 13, fontWeight: 700, color: PRIMARY, background: 'none', border: 'none', cursor: 'pointer' }}>View All</button>
            </div>
            <div style={{ overflowX: 'auto' }}>
              <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left' }}>
                <thead>
                  <tr style={{ background: '#F8FAFC', borderTop: '1px solid #E5E7EB', borderBottom: '1px solid #E5E7EB' }}>
                    {['ACTION', 'ADMINISTRATIVE STAFF', 'TIMESTAMP', 'STATUS', ''].map((h, i) => (
                      <th key={i} style={{ padding: '10px 20px', fontSize: 11, fontWeight: 700, color: '#94A3B8', letterSpacing: '0.06em', whiteSpace: 'nowrap', textAlign: i === 4 ? 'right' : 'left' }}>{h}</th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {activityRows.map((row, i) => (
                    <tr key={row.id} style={{ borderBottom: i < activityRows.length - 1 ? '1px solid #F1F5F9' : 'none' }}>
                      <td style={{ padding: '14px 20px', fontSize: 13, fontWeight: 500, color: '#0F172A', maxWidth: 220, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{row.action}</td>
                      <td style={{ padding: '14px 20px', fontSize: 13, fontWeight: 700, color: PRIMARY, whiteSpace: 'nowrap' }}>{row.staff}</td>
                      <td style={{ padding: '14px 20px', fontSize: 12, color: '#94A3B8', whiteSpace: 'nowrap' }}>{row.time}</td>
                      <td style={{ padding: '14px 20px', whiteSpace: 'nowrap' }}>
                        <span style={{ ...STATUS_STYLE[row.status], padding: '3px 10px', borderRadius: 100, fontSize: 11, fontWeight: 700 }}>{row.status}</span>
                      </td>
                      <td style={{ padding: '14px 20px', textAlign: 'right' }}>
                        <button style={{ background: 'none', border: 'none', cursor: 'pointer', color: '#CBD5E1', padding: 4, borderRadius: 6, display: 'flex', alignItems: 'center' }}>
                          <MoreVertical style={{ width: 16, height: 16 }} />
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </div>

        {/* RIGHT COL */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>

          {/* Subject Distribution */}
          <div style={{ ...CARD, padding: 24 }}>
            <SectionTitle>Subject Distribution</SectionTitle>
            <div style={{ position: 'relative', height: 240, margin: '16px 0' }}>
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie data={pieData} cx="50%" cy="50%" innerRadius={76} outerRadius={108} strokeWidth={0} dataKey="value" paddingAngle={3}>
                    {pieData.map(e => <Cell key={e.name} fill={e.color} />)}
                  </Pie>
                  <Tooltip formatter={(v: any) => `${v}%`} contentStyle={{ borderRadius: 8, fontSize: 12, border: '1px solid #E5E7EB', boxShadow: '0 4px 6px rgba(0,0,0,0.05)' }} />
                </PieChart>
              </ResponsiveContainer>
              <div style={{ position: 'absolute', inset: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', pointerEvents: 'none' }}>
                <span style={{ fontSize: 24, fontWeight: 800, color: PRIMARY, lineHeight: 1 }}>100%</span>
                <span style={{ fontSize: 9, fontWeight: 700, letterSpacing: '0.12em', color: '#94A3B8', textTransform: 'uppercase', marginTop: 6 }}>GROWTH</span>
              </div>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              {pieData.map(d => (
                <div key={d.name} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                    <div style={{ width: 10, height: 10, borderRadius: '50%', background: d.color, flexShrink: 0 }} />
                    <span style={{ fontSize: 13, fontWeight: 500, color: '#374151' }}>{d.name}</span>
                  </div>
                  <span style={{ fontSize: 13, fontWeight: 700, color: '#0F172A' }}>{d.value}%</span>
                </div>
              ))}
            </div>
          </div>

          {/* Quick Actions */}
          <div style={{ ...CARD, padding: 24 }}>
            <SectionTitle>Quick Actions</SectionTitle>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12, marginTop: 20 }}>
              <button onClick={() => navigate('/add-student')} style={{ display: 'flex', alignItems: 'center', gap: 10, width: '100%', padding: '12px 18px', background: PRIMARY, color: '#fff', border: 'none', borderRadius: 12, fontSize: 14, fontWeight: 700, cursor: 'pointer', transition: 'background 0.15s', fontFamily: 'Inter, sans-serif' }}>
                <UserPlus style={{ width: 18, height: 18 }} /> Add New Student
              </button>
              {[
                { icon: FileEdit,  label: 'Create Past Exam',               path: '/create-mock-exam' },
                { icon: ChartIcon, label: 'Generate Analytics Report',       path: '/analytics' },
                { icon: Megaphone, label: 'Send Broadcast Notification',     path: '/notifications' },
              ].map(btn => (
                <button key={btn.label} onClick={() => navigate(btn.path)} style={{ display: 'flex', alignItems: 'center', gap: 10, width: '100%', padding: '12px 18px', background: '#fff', color: '#374151', border: '1px solid #E5E7EB', borderRadius: 12, fontSize: 14, fontWeight: 600, cursor: 'pointer', transition: 'all 0.15s', fontFamily: 'Inter, sans-serif' }}>
                  <btn.icon style={{ width: 18, height: 18, color: '#64748B' }} /> {btn.label}
                </button>
              ))}
            </div>
          </div>

          {/* Upcoming Tasks */}
          <div style={{ ...CARD, padding: 24 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 24 }}>
              <SectionTitle>Upcoming Tasks</SectionTitle>
              <div style={{ width: 22, height: 22, borderRadius: '50%', background: '#FEE2E2', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <span style={{ fontSize: 11, fontWeight: 800, color: '#B91C1C' }}>3</span>
              </div>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column' }}>
              {upcomingTasks.map((task, i) => (
                <div key={task.title} style={{ display: 'flex', gap: 14 }}>
                  {/* Timeline */}
                  <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', paddingTop: 5 }}>
                    <div style={{ width: 10, height: 10, borderRadius: '50%', background: task.color, flexShrink: 0, boxShadow: `0 0 0 4px ${task.color}28` }} />
                    {i < upcomingTasks.length - 1 && <div style={{ width: 2, flex: 1, background: '#F1F5F9', margin: '6px 0' }} />}
                  </div>
                  <div style={{ paddingBottom: i < upcomingTasks.length - 1 ? 20 : 0 }}>
                    <div style={{ fontSize: 14, fontWeight: 700, color: PRIMARY, marginBottom: 3, lineHeight: 1.3 }}>{task.title}</div>
                    <div style={{ fontSize: 10, fontWeight: 700, color: '#94A3B8', textTransform: 'uppercase', letterSpacing: '0.1em', marginBottom: 6 }}>{task.due}</div>
                    <div style={{ fontSize: 12, color: '#94A3B8', lineHeight: 1.6 }}>{task.desc}</div>
                  </div>
                </div>
              ))}
            </div>
          </div>

        </div>
      </div>
    </div>
  );
};

export default Dashboard;
