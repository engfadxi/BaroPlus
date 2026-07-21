import { useState, useEffect, useCallback, useRef } from 'react';
import {
  getScholarshipStats,
  getScholarships,
  createScholarship,
  updateScholarship,
  deleteScholarship,
  getScholarshipApplications,
  updateScholarshipApplication,
  getScholarshipProviders,
  getScholarshipDocuments,
  verifyScholarshipDocument,
  getScholarshipNews,
  createScholarshipNews,
  createScholarshipProvider,
  uploadVerificationProtocol,
  getTrendingScholarships,
} from '../services/adminApi';

// ─── Types ────────────────────────────────────────────────────────────────────
interface Stats { total_applications: number; active_programs: number; pending_verification: number; pending_apps: number; total_providers: number; }
interface Scholarship { id: number; title: string; type: string; provider: number; provider_name: string; amount: string | null; currency: string; amount_type: string; application_deadline: string; is_active: boolean; is_featured: boolean; is_verified: boolean; applications_count: number; is_open: boolean; days_remaining: number; }
interface Application { id: number; student: number; student_email: string; student_name: string; scholarship: number; scholarship_title: string; scholarship_type: string; status: string; current_gpa: string | null; applied_at: string; documents_count: number; verified_docs_count: number; is_priority: boolean; }
interface Provider { id: number; name: string; short_name: string; type: string; logo: string | null; website: string | null; total_disbursed: string | null; is_verified: boolean; scholarships_count: number; }
interface Document { id: number; application: number; student_email: string; scholarship_title: string; document_type: string; title: string; file_url: string | null; is_verified: boolean; uploaded_at: string; }
interface NewsItem { id: number; scholarship: number; scholarship_title: string; title: string; content: string; news_type: string; published_at: string; }
interface Trending { id: number; title: string; type: string; provider_name: string; saves: number; applications_count: number; amount: string | null; currency: string; amount_type: string; days_remaining: number; }

// ─── Helpers ──────────────────────────────────────────────────────────────────
const fmt = (d: string) => d ? new Date(d).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' }) : 'N/A';
const relTime = (d: string) => {
  const hrs = Math.abs(Date.now() - new Date(d).getTime()) / 3600000;
  if (hrs < 1) return `${Math.floor(hrs * 60)}m ago`;
  if (hrs < 24) return `${Math.floor(hrs)} hours ago`;
  if (hrs < 48) return 'Yesterday';
  return `${Math.floor(hrs / 24)} days ago`;
};
const fmtAmt = (a: string | null, c: string, t: string) => {
  if (t === 'full') return 'Full Coverage';
  if (t === 'varies') return 'Varies';
  if (!a) return '—';
  return `$${parseFloat(a).toLocaleString()}`;
};
const getInitials = (name: string) =>
  name?.split(' ').map(n => n[0]).join('').toUpperCase().slice(0, 2) || '??';
const avatarColor = (name: string) => {
  const c = ['#4F46E5', '#0891B2', '#059669', '#D97706', '#DC2626', '#7C3AED'];
  return c[(name?.charCodeAt(0) || 0) % c.length];
};

// ─── Sub-components ───────────────────────────────────────────────────────────
const Avatar = ({ name, size = 32 }: { name: string; size?: number }) => (
  <div style={{ width: size, height: size, borderRadius: '50%', background: avatarColor(name), display: 'flex', alignItems: 'center', justifyContent: 'center', color: '#fff', fontWeight: 700, fontSize: size * 0.35, flexShrink: 0 }}>
    {getInitials(name)}
  </div>
);

const StatusBadge = ({ status }: { status: string }) => {
  const map: Record<string, [string, string]> = {
    submitted:    ['#FEF3C7', '#92400E'],
    under_review: ['#FFF7ED', '#C2410C'],
    shortlisted:  ['#EFF6FF', '#1D4ED8'],
    interview:    ['#F5F3FF', '#6D28D9'],
    accepted:     ['#F0FDF4', '#15803D'],
    approved:     ['#F0FDF4', '#15803D'],
    rejected:     ['#FEF2F2', '#B91C1C'],
    withdrawn:    ['#F9FAFB', '#6B7280'],
    draft:        ['#F9FAFB', '#9CA3AF'],
    active:       ['#F0FDF4', '#15803D'],
    open:         ['#F0FDF4', '#15803D'],
    closed:       ['#F9FAFB', '#6B7280'],
    reviewing:    ['#FFF7ED', '#C2410C'],
  };
  const key = status.toLowerCase().replace(' ', '_');
  const [bg, text] = map[key] || ['#F9FAFB', '#6B7280'];
  const label = status.replace('_', ' ').toUpperCase();
  return (
    <span style={{ background: bg, color: text, padding: '2px 8px', borderRadius: 4, fontSize: 10, fontWeight: 700, letterSpacing: '0.06em', whiteSpace: 'nowrap' }}>
      {label === 'UNDER REVIEW' ? 'ACTION REQ' : label}
    </span>
  );
};

// ─── Add Program Modal ────────────────────────────────────────────────────────
const AddProgramModal = ({ providers, onClose, onSaved }: { providers: Provider[]; onClose: () => void; onSaved: () => void }) => {
  const [form, setForm] = useState({ title: '', type: 'merit', provider: '', amount: '', currency: 'USD', amount_type: 'fixed', application_deadline: '', description: '', requirements: '', benefits: '', is_active: true });
  const [saving, setSaving] = useState(false);
  const [err, setErr] = useState('');
  const handle = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!form.title || !form.provider || !form.application_deadline) { setErr('Title, provider and deadline are required.'); return; }
    setSaving(true);
    try { await createScholarship({ ...form, provider: parseInt(form.provider) }); onSaved(); onClose(); }
    catch (e: any) { setErr(e?.response?.data?.detail || 'Failed to save.'); }
    finally { setSaving(false); }
  };
  return (
    <div style={{ position: 'fixed', inset: 0, zIndex: 50, background: 'rgba(0,0,0,0.45)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
      <div style={{ background: '#fff', borderRadius: 16, width: '100%', maxWidth: 520, maxHeight: '90vh', overflowY: 'auto', boxShadow: '0 24px 64px rgba(0,0,0,0.18)', margin: '0 16px' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '20px 24px', borderBottom: '1px solid #E5E7EB' }}>
          <span style={{ fontWeight: 700, fontSize: 16, color: '#111827', fontFamily: 'Lexend, sans-serif' }}>Add Scholarship Program</span>
          <button onClick={onClose} style={{ background: 'none', border: 'none', cursor: 'pointer', color: '#9CA3AF', fontSize: 20 }}>✕</button>
        </div>
        <form onSubmit={handle} style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 16 }}>
          {err && <div style={{ background: '#FEF2F2', border: '1px solid #FECACA', borderRadius: 8, padding: '10px 14px', color: '#B91C1C', fontSize: 13 }}>{err}</div>}
          {[['Title *', 'title', 'text', 'e.g. STEM Excellence Award']].map(([label, field, type, ph]) => (
            <div key={field as string}>
              <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>{label}</label>
              <input type={type as string} placeholder={ph as string} value={(form as any)[field as string]}
                onChange={e => setForm(f => ({ ...f, [field as string]: e.target.value }))}
                style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none', boxSizing: 'border-box' }} />
            </div>
          ))}
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
            <div>
              <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Type</label>
              <select value={form.type} onChange={e => setForm(f => ({ ...f, type: e.target.value }))}
                style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none' }}>
                {[['merit','Merit-based'],['need','Need-based'],['research','Research'],['international','International'],['women','Women in STEM'],['community','Community']].map(([v,l]) => <option key={v} value={v}>{l}</option>)}
              </select>
            </div>
            <div>
              <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Provider *</label>
              <select value={form.provider} onChange={e => setForm(f => ({ ...f, provider: e.target.value }))}
                style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none' }}>
                <option value="">Select…</option>
                {providers.map(p => <option key={p.id} value={p.id}>{p.name}</option>)}
              </select>
            </div>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: 12 }}>
            <div>
              <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Amount Type</label>
              <select value={form.amount_type} onChange={e => setForm(f => ({ ...f, amount_type: e.target.value }))}
                style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none' }}>
                {[['fixed','Fixed'],['full','Full'],['partial','Partial'],['varies','Varies']].map(([v,l]) => <option key={v} value={v}>{l}</option>)}
              </select>
            </div>
            <div>
              <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Amount</label>
              <input type="number" placeholder="5000" value={form.amount} onChange={e => setForm(f => ({ ...f, amount: e.target.value }))}
                style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none', boxSizing: 'border-box' }} />
            </div>
            <div>
              <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Currency</label>
              <select value={form.currency} onChange={e => setForm(f => ({ ...f, currency: e.target.value }))}
                style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none' }}>
                <option>USD</option><option>ETB</option><option>EUR</option><option>GBP</option>
              </select>
            </div>
          </div>
          <div>
            <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Application Deadline *</label>
            <input type="date" value={form.application_deadline} onChange={e => setForm(f => ({ ...f, application_deadline: e.target.value }))}
              style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none', boxSizing: 'border-box' }} />
          </div>
          <div>
            <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Description</label>
            <textarea rows={2} value={form.description} onChange={e => setForm(f => ({ ...f, description: e.target.value }))}
              style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none', resize: 'vertical', boxSizing: 'border-box' }} />
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
            <button type="button" onClick={onClose}
              style={{ padding: '10px 16px', border: '1px solid #D1D5DB', borderRadius: 8, background: '#fff', cursor: 'pointer', fontSize: 14, fontWeight: 600, color: '#374151' }}>
              Cancel
            </button>
            <button type="submit" disabled={saving}
              style={{ padding: '10px 16px', border: 'none', borderRadius: 8, background: '#00246F', cursor: saving ? 'not-allowed' : 'pointer', fontSize: 14, fontWeight: 600, color: '#fff', opacity: saving ? 0.7 : 1 }}>
              {saving ? 'Creating…' : 'Create Program'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

// ─── Add Provider Modal ───────────────────────────────────────────────────────
const AddProviderModal = ({ onClose, onSaved }: { onClose: () => void; onSaved: () => void }) => {
  const [form, setForm] = useState({ name: '', short_name: '', type: 'foundation', description: '', website: '' });
  const [saving, setSaving] = useState(false);
  const [err, setErr] = useState('');
  const handle = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!form.name) { setErr('Name is required.'); return; }
    setSaving(true);
    try { await createScholarshipProvider(form); onSaved(); onClose(); }
    catch (e: any) { setErr(e?.response?.data?.detail || 'Failed to save.'); }
    finally { setSaving(false); }
  };
  return (
    <div style={{ position: 'fixed', inset: 0, zIndex: 50, background: 'rgba(0,0,0,0.45)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
      <div style={{ background: '#fff', borderRadius: 16, width: '100%', maxWidth: 420, boxShadow: '0 24px 64px rgba(0,0,0,0.18)', margin: '0 16px' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '20px 24px', borderBottom: '1px solid #E5E7EB' }}>
          <span style={{ fontWeight: 700, fontSize: 16, color: '#111827', fontFamily: 'Lexend, sans-serif' }}>Add Provider</span>
          <button onClick={onClose} style={{ background: 'none', border: 'none', cursor: 'pointer', color: '#9CA3AF', fontSize: 20 }}>✕</button>
        </div>
        <form onSubmit={handle} style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 16 }}>
          {err && <div style={{ background: '#FEF2F2', border: '1px solid #FECACA', borderRadius: 8, padding: '10px 14px', color: '#B91C1C', fontSize: 13 }}>{err}</div>}
          {[['Name *', 'name', 'text', 'e.g. Heritage Foundation'], ['Short Name', 'short_name', 'text', 'e.g. THF'], ['Website', 'website', 'url', 'https://...']].map(([label, field, type, ph]) => (
            <div key={field as string}>
              <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>{label}</label>
              <input type={type as string} placeholder={ph as string} value={(form as any)[field as string]}
                onChange={e => setForm(f => ({ ...f, [field as string]: e.target.value }))}
                style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none', boxSizing: 'border-box' }} />
            </div>
          ))}
          <div>
            <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Type</label>
            <select value={form.type} onChange={e => setForm(f => ({ ...f, type: e.target.value }))}
              style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none' }}>
              {[['government','Government'],['university','University'],['corporate','Corporate'],['foundation','Foundation'],['ngo','NGO']].map(([v,l]) => <option key={v} value={v}>{l}</option>)}
            </select>
          </div>
          <div>
            <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Description</label>
            <textarea rows={2} value={form.description} onChange={e => setForm(f => ({ ...f, description: e.target.value }))}
              style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none', resize: 'vertical', boxSizing: 'border-box' }} />
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
            <button type="button" onClick={onClose} style={{ padding: '10px 16px', border: '1px solid #D1D5DB', borderRadius: 8, background: '#fff', cursor: 'pointer', fontSize: 14, fontWeight: 600, color: '#374151' }}>Cancel</button>
            <button type="submit" disabled={saving} style={{ padding: '10px 16px', border: 'none', borderRadius: 8, background: '#00246F', cursor: saving ? 'not-allowed' : 'pointer', fontSize: 14, fontWeight: 600, color: '#fff', opacity: saving ? 0.7 : 1 }}>
              {saving ? 'Creating…' : 'Create Provider'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

// ─── Add News Modal ───────────────────────────────────────────────────────────
const AddNewsModal = ({ scholarships, onClose, onSaved }: { scholarships: Scholarship[]; onClose: () => void; onSaved: () => void }) => {
  const [form, setForm] = useState({ title: '', content: '', news_type: 'update', scholarship: '', is_published: true });
  const [saving, setSaving] = useState(false);
  const [err, setErr] = useState('');
  const handle = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!form.title || !form.content) { setErr('Title and content are required.'); return; }
    setSaving(true);
    try { 
      const payload: any = { ...form };
      if (form.scholarship) payload.scholarship = parseInt(form.scholarship);
      else delete payload.scholarship;
      await createScholarshipNews(payload); 
      onSaved(); 
      onClose(); 
    }
    catch (e: any) { setErr(e?.response?.data?.detail || 'Failed to save.'); }
    finally { setSaving(false); }
  };
  return (
    <div style={{ position: 'fixed', inset: 0, zIndex: 50, background: 'rgba(0,0,0,0.45)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
      <div style={{ background: '#fff', borderRadius: 16, width: '100%', maxWidth: 420, boxShadow: '0 24px 64px rgba(0,0,0,0.18)', margin: '0 16px' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '20px 24px', borderBottom: '1px solid #E5E7EB' }}>
          <span style={{ fontWeight: 700, fontSize: 16, color: '#111827', fontFamily: 'Lexend, sans-serif' }}>Post News Update</span>
          <button onClick={onClose} style={{ background: 'none', border: 'none', cursor: 'pointer', color: '#9CA3AF', fontSize: 20 }}>✕</button>
        </div>
        <form onSubmit={handle} style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 16 }}>
          {err && <div style={{ background: '#FEF2F2', border: '1px solid #FECACA', borderRadius: 8, padding: '10px 14px', color: '#B91C1C', fontSize: 13 }}>{err}</div>}
          <div>
            <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Title *</label>
            <input type="text" placeholder="e.g. Deadline Extended" value={form.title} onChange={e => setForm(f => ({ ...f, title: e.target.value }))}
              style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none', boxSizing: 'border-box' }} />
          </div>
          <div>
            <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Type</label>
            <select value={form.news_type} onChange={e => setForm(f => ({ ...f, news_type: e.target.value }))}
              style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none' }}>
              {[['announcement','Announcement'],['update','Update'],['deadline','Deadline'],['result','Result']].map(([v,l]) => <option key={v} value={v}>{l}</option>)}
            </select>
          </div>
          <div>
            <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Related Program (Optional)</label>
            <select value={form.scholarship} onChange={e => setForm(f => ({ ...f, scholarship: e.target.value }))}
              style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none' }}>
              <option value="">None</option>
              {scholarships.map(s => <option key={s.id} value={s.id}>{s.title}</option>)}
            </select>
          </div>
          <div>
            <label style={{ display: 'block', fontSize: 13, fontWeight: 600, color: '#374151', marginBottom: 4 }}>Content *</label>
            <textarea rows={3} value={form.content} onChange={e => setForm(f => ({ ...f, content: e.target.value }))}
              style={{ width: '100%', border: '1px solid #D1D5DB', borderRadius: 8, padding: '8px 12px', fontSize: 14, outline: 'none', resize: 'vertical', boxSizing: 'border-box' }} />
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
            <button type="button" onClick={onClose} style={{ padding: '10px 16px', border: '1px solid #D1D5DB', borderRadius: 8, background: '#fff', cursor: 'pointer', fontSize: 14, fontWeight: 600, color: '#374151' }}>Cancel</button>
            <button type="submit" disabled={saving} style={{ padding: '10px 16px', border: 'none', borderRadius: 8, background: '#00246F', cursor: saving ? 'not-allowed' : 'pointer', fontSize: 14, fontWeight: 600, color: '#fff', opacity: saving ? 0.7 : 1 }}>
              {saving ? 'Posting…' : 'Post News'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

// ─── Main Page ────────────────────────────────────────────────────────────────
const ScholarshipsPage = () => {
  const [stats, setStats] = useState<Stats | null>(null);
  const [scholarships, setScholarships] = useState<Scholarship[]>([]);
  const [applications, setApplications] = useState<Application[]>([]);
  const [providers, setProviders] = useState<Provider[]>([]);
  const [documents, setDocuments] = useState<Document[]>([]);
  const [news, setNews] = useState<NewsItem[]>([]);
  const [trending, setTrending] = useState<Trending[]>([]);
  const [loading, setLoading] = useState(true);
  const [appStatus, setAppStatus] = useState('');
  const [showAdd, setShowAdd] = useState(false);
  const [showAddProvider, setShowAddProvider] = useState(false);
  const [showAddNews, setShowAddNews] = useState(false);
  const [updatingApp, setUpdatingApp] = useState<number | null>(null);
  const [verifyingDoc, setVerifyingDoc] = useState<number | null>(null);
  const [uploadingProtocol, setUploadingProtocol] = useState(false);
  const [scholarshipSearch, setScholarshipSearch] = useState('');
  const [debouncedSchSearch, setDebouncedSchSearch] = useState('');
  const schSearchTimer = useRef<ReturnType<typeof setTimeout> | null>(null);

  const handleSchSearchChange = (val: string) => {
    setScholarshipSearch(val);
    if (schSearchTimer.current) clearTimeout(schSearchTimer.current);
    schSearchTimer.current = setTimeout(() => setDebouncedSchSearch(val), 500);
  };

  const fetchAll = useCallback(async () => {
    setLoading(true);
    try {
      const results = await Promise.allSettled([
        getScholarshipStats(),
        getScholarships(debouncedSchSearch ? { search: debouncedSchSearch } : undefined),
        getScholarshipApplications({ status: appStatus || undefined }),
        getScholarshipProviders(),
        getScholarshipDocuments({ is_verified: 'false' }),
        getScholarshipNews(),
        getTrendingScholarships(),
      ]);

      const rejected = results.filter(r => r.status === 'rejected');
      if (rejected.length > 0) {
        console.error('Some API calls failed:', rejected);
        // Only alert if we don't have ANY data at all to prevent spam
        if (results[1].status === 'rejected') {
          alert('Failed to connect to the Django database. Please make sure you are logged in as Admin and the backend server is running.');
        }
      }

      if (results[0].status === 'fulfilled') setStats(results[0].value.data);
      if (results[1].status === 'fulfilled') setScholarships(results[1].value.data.results || []);
      if (results[2].status === 'fulfilled') setApplications(results[2].value.data.results || []);
      if (results[3].status === 'fulfilled') setProviders(results[3].value.data.results || []);
      if (results[4].status === 'fulfilled') setDocuments(results[4].value.data.results || []);
      if (results[5].status === 'fulfilled') setNews(results[5].value.data.results || []);
      if (results[6].status === 'fulfilled') setTrending(results[6].value.data.results || []);
    } finally { setLoading(false); }
  }, [appStatus, debouncedSchSearch]);

  useEffect(() => { fetchAll(); }, [fetchAll]);

  const handleToggleActive = async (s: Scholarship) => { await updateScholarship(s.id, { is_active: !s.is_active }); fetchAll(); };
  const handleDelete = async (id: number) => { if (!window.confirm('Delete this program?')) return; await deleteScholarship(id); fetchAll(); };
  const handleUpdateApp = async (id: number, newStatus: string) => {
    setUpdatingApp(id);
    try { await updateScholarshipApplication(id, { status: newStatus }); fetchAll(); }
    finally { setUpdatingApp(null); }
  };
  const handleVerifyDoc = async (id: number) => {
    setVerifyingDoc(id);
    try { await verifyScholarshipDocument(id); fetchAll(); }
    finally { setVerifyingDoc(null); }
  };

  const handleProtocolUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setUploadingProtocol(true);
    try {
      const formData = new FormData();
      formData.append('file', file);
      await uploadVerificationProtocol(formData);
      alert('Verification protocol uploaded successfully!');
    } catch (err) {
      alert('Failed to upload protocol.');
    } finally {
      setUploadingProtocol(false);
      // clear input
      e.target.value = '';
    }
  };

  const statCards = [
    { label: 'Total Applications', value: stats?.total_applications, icon: 'description', sub: '+12% from last term', subStyle: { color: '#16A34A' }, subIcon: 'trending_up' },
    { label: 'Funds Allocated',    value: '$1.2M',                   icon: 'payments',     sub: 'Target: $1.5M',        subStyle: { color: '#6B7280' } },
    { label: 'Programs Active',    value: stats?.active_programs,    icon: 'verified_user',sub: '2 opening next week',  subStyle: { color: '#6B7280' } },
    { label: 'Verify Pending',     value: stats?.pending_verification, icon: 'pending_actions', sub: 'Average 24h turnaround', subStyle: { color: '#6B7280' }, valueStyle: { color: '#DC2626' } },
  ];

  const newsTypeLabel: Record<string, string> = { announcement: 'ANNOUNCEMENT', update: 'UPDATE', deadline: 'DEADLINE', result: 'RESULT' };
  const newsTypeColor: Record<string, string> = { announcement: '#2563EB', update: '#059669', deadline: '#D97706', result: '#7C3AED' };

  // Static eligibility profiles (can be dynamic later)
  const eligibilityProfiles = [
    { title: 'Undergrad Merit-Based', desc: 'GPA > 3.8, Financial Need: No' },
    { title: 'International STEM', desc: 'Non-Res, SAT > 1400, Major: Eng/CS' },
    { title: 'Need-Based Grant', desc: 'Financial Need: High, Local Res' },
  ];

  const card = (children: React.ReactNode, style?: React.CSSProperties) => (
    <div style={{ background: '#fff', borderRadius: 12, border: '1px solid #E5E7EB', boxShadow: '0 1px 3px rgba(0,0,0,0.05)', overflow: 'hidden', ...style }}>
      {children}
    </div>
  );

  const sectionHeader = (title: string, right?: React.ReactNode) => (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '14px 20px', borderBottom: '1px solid #F3F4F6' }}>
      <span style={{ fontWeight: 700, fontSize: 15, color: '#111827', fontFamily: 'Lexend, sans-serif' }}>{title}</span>
      {right}
    </div>
  );

  const skeleton = (w: string | number = '100%', h: string | number = 16) => (
    <div style={{ width: w, height: h, background: '#F3F4F6', borderRadius: 6, animation: 'pulse 1.5s ease infinite' }} />
  );

  return (
    <div style={{ minHeight: '100vh', background: '#F8F9FB', padding: '24px', fontFamily: 'Inter, sans-serif' }}>
      <style>{`
        @keyframes pulse { 0%,100%{opacity:1} 50%{opacity:0.5} }
        @keyframes spin { to{transform:rotate(360deg)} }
        select:focus,input:focus,textarea:focus { outline:2px solid #00246F; outline-offset:0; border-color:#00246F; }
        tr:hover { background:#FAFAFA; }
        .doc-row:hover { background:#F9FAFB; }
        .provider-row:hover { background:#F9FAFB; }
        .trending-row:hover { background:#F9FAFB; }
      `}</style>

      <div style={{ maxWidth: 1280, margin: '0 auto', display: 'flex', flexDirection: 'column', gap: 20 }}>

        {/* ── Stat Cards ─────────────────────────────────────────────────── */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: 16 }}>
          {statCards.map(c => (
            <div key={c.label} style={{ background: '#fff', borderRadius: 12, border: '1px solid #E5E7EB', padding: '18px 20px', boxShadow: '0 1px 3px rgba(0,0,0,0.05)' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 10 }}>
                <span style={{ fontSize: 13, color: '#6B7280', fontWeight: 500 }}>{c.label}</span>
                <span className="material-symbols-outlined" style={{ fontSize: 22, color: '#00246F' }}>{c.icon}</span>
              </div>
              <p style={{ fontSize: 28, fontWeight: 800, color: '#00246F', fontFamily: 'Lexend, sans-serif', margin: '0 0 4px', ...(c.valueStyle || {}) }}>
                {loading ? skeleton(60, 28) : c.value ?? '—'}
              </p>
              <p style={{ fontSize: 12, margin: 0, display: 'flex', alignItems: 'center', gap: 3, ...c.subStyle }}>
                {c.subIcon && <span className="material-symbols-outlined" style={{ fontSize: 14 }}>{c.subIcon}</span>}
                {c.sub}
              </p>
            </div>
          ))}
        </div>

        {/* ── Row 2: Programs + Eligibility Profiles ───────────────────── */}
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 340px', gap: 16 }}>

          {/* Programs Table */}
          {card(
            <>
              {sectionHeader('Scholarship Programs',
                <div style={{ display: 'flex', gap: 8 }}>
                  <button onClick={() => setShowAdd(true)}
                    style={{ display: 'flex', alignItems: 'center', gap: 6, background: '#00246F', color: '#fff', border: 'none', borderRadius: 8, padding: '7px 14px', fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>
                    <span className="material-symbols-outlined" style={{ fontSize: 16 }}>add</span> Add Program
                  </button>
                  <button style={{ background: '#fff', color: '#374151', border: '1px solid #D1D5DB', borderRadius: 8, padding: '7px 14px', fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>
                    View All
                  </button>
                </div>
              )}
              {/* Search Bar */}
              <div style={{ padding: '10px 0 14px 0', position: 'relative' }}>
                <span className="material-symbols-outlined" style={{ position: 'absolute', left: 10, top: '50%', transform: 'translateY(-50%)', fontSize: 18, color: '#9CA3AF', pointerEvents: 'none' }}>search</span>
                <input
                  type="text"
                  placeholder="Search programs or providers..."
                  value={scholarshipSearch}
                  onChange={e => handleSchSearchChange(e.target.value)}
                  style={{ width: '100%', boxSizing: 'border-box', paddingLeft: 36, paddingRight: 12, paddingTop: 9, paddingBottom: 9, background: '#F9FAFB', border: '1px solid #E5E7EB', borderRadius: 10, fontSize: 13, outline: 'none', fontFamily: 'Inter, sans-serif', color: '#111827' }}
                />
              </div>
              <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 13 }}>
                <thead>
                  <tr style={{ background: '#F9FAFB' }}>
                    {['PROGRAM NAME', 'DEADLINE', 'STATUS', 'TOTAL FUND', 'ACTIONS'].map(h => (
                      <th key={h} style={{ padding: '10px 16px', textAlign: 'left', fontSize: 11, fontWeight: 700, color: '#6B7280', letterSpacing: '0.06em', borderBottom: '1px solid #F3F4F6' }}>{h}</th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {loading ? Array.from({ length: 4 }).map((_, i) => (
                    <tr key={i}><td colSpan={5} style={{ padding: '12px 16px' }}>{skeleton()}</td></tr>
                  )) : scholarships.length === 0 ? (
                    <tr><td colSpan={5} style={{ padding: '40px 16px', textAlign: 'center', color: '#9CA3AF', fontSize: 13 }}>
                      No programs found.
                      <button onClick={() => setShowAdd(true)} style={{ display: 'block', margin: '8px auto 0', color: '#00246F', background: 'none', border: 'none', cursor: 'pointer', fontWeight: 600, fontSize: 13 }}>+ Add your first program</button>
                    </td></tr>
                  ) : scholarships.map(s => (
                    <tr key={s.id} style={{ borderBottom: '1px solid #F9FAFB' }}>
                      <td style={{ padding: '14px 16px' }}>
                        <span style={{ color: '#1D4ED8', fontWeight: 600, cursor: 'pointer' }}>{s.title}</span>
                        <div style={{ fontSize: 11, color: '#9CA3AF', textTransform: 'capitalize', marginTop: 2 }}>{s.type} · {s.provider_name}</div>
                      </td>
                      <td style={{ padding: '14px 16px', color: '#374151', whiteSpace: 'nowrap' }}>{fmt(s.application_deadline)}</td>
                      <td style={{ padding: '14px 16px' }}>
                        <StatusBadge status={s.is_open ? (s.is_active ? 'active' : 'closed') : 'closed'} />
                      </td>
                      <td style={{ padding: '14px 16px', color: '#374151', fontWeight: 600 }}>{fmtAmt(s.amount, s.currency, s.amount_type)}</td>
                      <td style={{ padding: '14px 16px' }}>
                        <div style={{ display: 'flex', gap: 8 }}>
                          <button title={s.is_active ? 'Deactivate' : 'Activate'} onClick={() => handleToggleActive(s)}
                            style={{ background: 'none', border: 'none', cursor: 'pointer', color: '#6B7280', padding: 4, borderRadius: 4 }}>
                            <span className="material-symbols-outlined" style={{ fontSize: 18 }}>edit</span>
                          </button>
                          <button title="View" style={{ background: 'none', border: 'none', cursor: 'pointer', color: '#6B7280', padding: 4, borderRadius: 4 }}>
                            <span className="material-symbols-outlined" style={{ fontSize: 18 }}>visibility</span>
                          </button>
                          <button title="Delete" onClick={() => handleDelete(s.id)}
                            style={{ background: 'none', border: 'none', cursor: 'pointer', color: '#EF4444', padding: 4, borderRadius: 4 }}>
                            <span className="material-symbols-outlined" style={{ fontSize: 18 }}>delete</span>
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </>
          )}

          {/* Eligibility Profiles */}
          {card(
            <>
              {sectionHeader('Eligibility Profiles',
                <button style={{ fontSize: 12, color: '#00246F', background: 'none', border: 'none', cursor: 'pointer', fontWeight: 600 }}>Manage Rules</button>
              )}
              <div style={{ padding: '12px 16px', display: 'flex', flexDirection: 'column', gap: 10 }}>
                {eligibilityProfiles.map((p, i) => (
                  <div key={i} style={{ background: i === 0 ? '#F8F9FF' : '#fff', border: '1px solid #E5E7EB', borderRadius: 10, padding: '12px 14px' }}>
                    <div style={{ fontWeight: 700, fontSize: 14, color: '#111827', marginBottom: 3 }}>{p.title}</div>
                    <div style={{ fontSize: 12, color: '#6B7280' }}>{p.desc}</div>
                  </div>
                ))}
                <button style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 6, border: '2px dashed #D1D5DB', background: 'none', borderRadius: 10, padding: '12px', cursor: 'pointer', color: '#6B7280', fontSize: 13, fontWeight: 600, marginTop: 4 }}>
                  <span className="material-symbols-outlined" style={{ fontSize: 18 }}>add_circle</span> Add New Profile
                </button>
              </div>
            </>
          )}
        </div>

        {/* ── Recent Applications ───────────────────────────────────────── */}
        {card(
          <>
            {sectionHeader(
              <span>
                Recent Applications
                <div style={{ fontSize: 12, color: '#6B7280', fontWeight: 400, marginTop: 1 }}>Live tracking of incoming submissions</div>
              </span> as any,
              <div style={{ display: 'flex', gap: 10 }}>
                <select value={appStatus} onChange={e => setAppStatus(e.target.value)}
                  style={{ border: '1px solid #D1D5DB', borderRadius: 8, padding: '6px 28px 6px 12px', fontSize: 13, color: '#374151', cursor: 'pointer', outline: 'none', appearance: 'auto' }}>
                  <option value="">Status: All</option>
                  {['submitted','under_review','shortlisted','interview','accepted','rejected'].map(s => (
                    <option key={s} value={s}>{s.replace('_', ' ')}</option>
                  ))}
                </select>
                <button style={{ background: '#00246F', color: '#fff', border: 'none', borderRadius: 8, padding: '6px 16px', fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>
                  Track Status
                </button>
              </div>
            )}
            <div style={{ padding: 16, display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 14 }}>
              {loading ? Array.from({ length: 3 }).map((_, i) => (
                <div key={i} style={{ border: '1px solid #E5E7EB', borderRadius: 10, padding: 16 }}>{skeleton()}</div>
              )) : applications.length === 0 ? (
                <div style={{ gridColumn: '1/-1', padding: '40px 16px', textAlign: 'center', color: '#9CA3AF', fontSize: 13 }}>
                  <span className="material-symbols-outlined" style={{ fontSize: 40, display: 'block', marginBottom: 8, color: '#E5E7EB' }}>inbox</span>
                  No applications found.
                </div>
              ) : applications.slice(0, 6).map(app => (
                <div key={app.id} style={{ border: '1px solid #E5E7EB', borderRadius: 10, padding: 16, display: 'flex', flexDirection: 'column', gap: 10, background: '#fff' }}>
                  <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between' }}>
                    <div>
                      <div style={{ fontWeight: 700, fontSize: 14, color: '#111827' }}>{app.student_name || app.student_email.split('@')[0]}</div>
                      <div style={{ fontSize: 11, color: '#9CA3AF', marginTop: 2 }}>Applied: {relTime(app.applied_at)}</div>
                    </div>
                    <StatusBadge status={app.status} />
                  </div>
                  <div style={{ fontSize: 13, color: '#374151' }}>{app.scholarship_title}</div>
                  <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                    <div style={{ display: 'flex', gap: 4 }}>
                      <Avatar name={app.student_name || app.student_email} size={28} />
                    </div>
                    <div style={{ display: 'flex', gap: 8 }}>
                      {app.status === 'submitted' && (
                        <button onClick={() => handleUpdateApp(app.id, 'under_review')} disabled={updatingApp === app.id}
                          style={{ fontSize: 12, color: '#1D4ED8', background: 'none', border: 'none', cursor: 'pointer', fontWeight: 600 }}>
                          Verify Docs
                        </button>
                      )}
                      {app.status === 'under_review' && (
                        <button onClick={() => handleUpdateApp(app.id, 'shortlisted')} disabled={updatingApp === app.id}
                          style={{ fontSize: 12, color: '#1D4ED8', background: 'none', border: 'none', cursor: 'pointer', fontWeight: 600 }}>
                          Review Flag
                        </button>
                      )}
                      {(app.status === 'accepted' || app.status === 'rejected') && (
                        <button style={{ fontSize: 12, color: '#1D4ED8', background: 'none', border: 'none', cursor: 'pointer', fontWeight: 600 }}>
                          View Decision
                        </button>
                      )}
                      {app.status === 'shortlisted' && (
                        <button onClick={() => handleUpdateApp(app.id, 'interview')} disabled={updatingApp === app.id}
                          style={{ fontSize: 12, color: '#7C3AED', background: 'none', border: 'none', cursor: 'pointer', fontWeight: 600 }}>
                          Schedule Interview
                        </button>
                      )}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </>
        )}

        {/* ── Row 4: Document Verification + Providers ─────────────────── */}
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 340px', gap: 16 }}>

          {/* Document Verification */}
          {card(
            <>
              {sectionHeader('Document Verification')}
              <div style={{ padding: '8px 0' }}>
                {loading ? Array.from({ length: 3 }).map((_, i) => (
                  <div key={i} className="doc-row" style={{ padding: '14px 20px', display: 'flex', gap: 14, alignItems: 'center' }}>
                    <div style={{ width: 38, height: 38, background: '#FEE2E2', borderRadius: 8, flexShrink: 0 }} />
                    <div style={{ flex: 1 }}>{skeleton()}</div>
                  </div>
                )) : documents.length === 0 ? (
                  <div style={{ padding: '36px 20px', textAlign: 'center' }}>
                    <span className="material-symbols-outlined" style={{ fontSize: 40, color: '#BBF7D0', display: 'block', marginBottom: 8 }}>task_alt</span>
                    <p style={{ color: '#374151', fontWeight: 600, fontSize: 14, margin: '0 0 4px' }}>All documents verified!</p>
                    <p style={{ color: '#9CA3AF', fontSize: 12, margin: 0 }}>No pending documents in the queue.</p>
                  </div>
                ) : documents.map((doc, i) => (
                  <div key={doc.id} className="doc-row" style={{ display: 'flex', alignItems: 'center', gap: 14, padding: '14px 20px', borderBottom: i < documents.length - 1 ? '1px solid #F9FAFB' : 'none', cursor: 'default' }}>
                    <div style={{ width: 38, height: 38, background: doc.document_type === 'transcript' ? '#FEE2E2' : '#EFF6FF', borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
                      <span className="material-symbols-outlined" style={{ fontSize: 20, color: doc.document_type === 'transcript' ? '#DC2626' : '#2563EB' }}>
                        {doc.document_type === 'transcript' ? 'picture_as_pdf' : 'description'}
                      </span>
                    </div>
                    <div style={{ flex: 1, minWidth: 0 }}>
                      <div style={{ fontWeight: 600, fontSize: 14, color: '#111827', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{doc.title}</div>
                      <div style={{ fontSize: 12, color: '#9CA3AF' }}>Waiting for registrar verification · {doc.student_email}</div>
                    </div>
                    {doc.file_url && (
                      <a href={doc.file_url} target="_blank" rel="noreferrer"
                        style={{ color: '#6B7280', display: 'flex', alignItems: 'center' }}>
                        <span className="material-symbols-outlined" style={{ fontSize: 18 }}>chevron_right</span>
                      </a>
                    )}
                    <button onClick={() => handleVerifyDoc(doc.id)} disabled={verifyingDoc === doc.id}
                      style={{ background: 'none', border: 'none', cursor: 'pointer', color: verifyingDoc === doc.id ? '#9CA3AF' : '#16A34A', display: 'flex', alignItems: 'center' }}>
                      <span className="material-symbols-outlined" style={{ fontSize: 20, animation: verifyingDoc === doc.id ? 'spin 1s linear infinite' : 'none' }}>
                        {verifyingDoc === doc.id ? 'refresh' : 'check_circle'}
                      </span>
                    </button>
                  </div>
                ))}
                <div style={{ padding: '14px 20px', textAlign: 'center', borderTop: '1px solid #F3F4F6' }}>
                  <label style={{ display: 'inline-block', color: uploadingProtocol ? '#9CA3AF' : '#2563EB', background: 'none', border: 'none', cursor: uploadingProtocol ? 'not-allowed' : 'pointer', fontSize: 13, fontWeight: 600 }}>
                    {uploadingProtocol ? 'Uploading...' : 'Upload New Verification Protocol'}
                    <input type="file" style={{ display: 'none' }} accept=".pdf,.doc,.docx" onChange={handleProtocolUpload} disabled={uploadingProtocol} />
                  </label>
                </div>
              </div>
            </>
          )}

          {/* Providers & Funders */}
          {card(
            <>
              {sectionHeader('Providers & Funders',
                <button onClick={() => setShowAddProvider(true)} style={{ width: 28, height: 28, background: '#00246F', border: 'none', borderRadius: '50%', cursor: 'pointer', color: '#fff', display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 700, fontSize: 18 }}>+</button>
              )}
              <div style={{ padding: '8px 0' }}>
                {loading ? Array.from({ length: 4 }).map((_, i) => (
                  <div key={i} className="provider-row" style={{ padding: '14px 20px', display: 'flex', gap: 12 }}>
                    <div style={{ width: 40, height: 40, background: '#F3F4F6', borderRadius: 8, flexShrink: 0 }} />
                    <div style={{ flex: 1 }}>{skeleton()}</div>
                  </div>
                )) : providers.length === 0 ? (
                  <div style={{ padding: '30px 20px', textAlign: 'center', color: '#9CA3AF', fontSize: 13 }}>No providers yet.</div>
                ) : providers.map((p, i) => (
                  <div key={p.id} className="provider-row" style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '14px 20px', borderBottom: i < providers.length - 1 ? '1px solid #F9FAFB' : 'none', cursor: 'default' }}>
                    <div style={{ width: 40, height: 40, background: '#EFF6FF', borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
                      {p.logo
                        ? <img src={p.logo} alt={p.name} style={{ width: 32, height: 32, objectFit: 'contain', borderRadius: 4 }} />
                        : <Avatar name={p.short_name || p.name} size={30} />
                      }
                    </div>
                    <div style={{ flex: 1, minWidth: 0 }}>
                      <div style={{ fontWeight: 700, fontSize: 14, color: '#111827', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{p.name}</div>
                      <div style={{ fontSize: 12, color: '#9CA3AF' }}>
                        {p.total_disbursed ? `Endowment: ${p.total_disbursed} · ` : ''}{p.scholarships_count} Active Program{p.scholarships_count !== 1 ? 's' : ''}
                      </div>
                    </div>
                    {p.is_verified && <span className="material-symbols-outlined" style={{ fontSize: 16, color: '#2563EB', flexShrink: 0 }} title="Verified">verified</span>}
                  </div>
                ))}
              </div>
            </>
          )}
        </div>

        {/* ── Row 5: News + Trending ────────────────────────────────────── */}
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 340px', gap: 16, paddingBottom: 8 }}>

          {/* Scholarship News & Updates */}
          {card(
            <>
              {sectionHeader('Scholarship News & Updates',
                <button onClick={() => setShowAddNews(true)} style={{ fontSize: 12, color: '#374151', background: '#F3F4F6', border: 'none', borderRadius: 6, padding: '5px 12px', fontWeight: 600, cursor: 'pointer' }}>
                  POST NEWS
                </button>
              )}
              <div style={{ padding: 16, display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: 14 }}>
                {loading ? Array.from({ length: 4 }).map((_, i) => (
                  <div key={i} style={{ border: '1px solid #E5E7EB', borderRadius: 10, overflow: 'hidden' }}>
                    <div style={{ height: 90, background: '#F3F4F6' }} />
                    <div style={{ padding: 14 }}>{skeleton()}</div>
                  </div>
                )) : news.length === 0 ? (
                  <div style={{ gridColumn: '1/-1', padding: '30px 16px', textAlign: 'center', color: '#9CA3AF', fontSize: 13 }}>No news articles yet.</div>
                ) : news.slice(0, 4).map((item, idx) => {
                  const gradients = [
                    'linear-gradient(135deg,#1E3A8A 0%,#2563EB 100%)',
                    'linear-gradient(135deg,#064E3B 0%,#059669 100%)',
                    'linear-gradient(135deg,#78350F 0%,#D97706 100%)',
                    'linear-gradient(135deg,#4C1D95 0%,#7C3AED 100%)',
                  ];
                  const type = item.news_type || 'update';
                  const hrsDiff = Math.abs(Date.now() - new Date(item.published_at).getTime()) / 3600000;
                  const timeLabel = hrsDiff < 1 ? `${Math.floor(hrsDiff * 60)}M AGO` : hrsDiff < 24 ? `${Math.floor(hrsDiff)}H AGO` : `${Math.floor(hrsDiff / 24)}D AGO`;
                  return (
                    <div key={item.id} style={{ border: '1px solid #E5E7EB', borderRadius: 10, overflow: 'hidden', cursor: 'pointer', transition: 'box-shadow 0.2s' }}
                      onMouseEnter={e => (e.currentTarget.style.boxShadow = '0 4px 12px rgba(0,0,0,0.1)')}
                      onMouseLeave={e => (e.currentTarget.style.boxShadow = 'none')}>
                      <div style={{ height: 90, background: gradients[idx % gradients.length], display: 'flex', alignItems: 'flex-end', padding: '10px 12px' }}>
                        <span style={{ background: 'rgba(255,255,255,0.2)', color: '#fff', fontSize: 10, fontWeight: 700, padding: '2px 8px', borderRadius: 4, letterSpacing: '0.06em' }}>
                          {newsTypeLabel[type] || type.toUpperCase()}
                        </span>
                      </div>
                      <div style={{ padding: '12px 14px' }}>
                        <div style={{ fontSize: 10, color: newsTypeColor[type] || '#6B7280', fontWeight: 700, letterSpacing: '0.05em', marginBottom: 4 }}>
                          {(newsTypeLabel[type] || type).toUpperCase()} · {timeLabel}
                        </div>
                        <div style={{ fontWeight: 700, fontSize: 14, color: '#111827', lineHeight: 1.4, marginBottom: 6 }}>{item.title}</div>
                        <div style={{ fontSize: 12, color: '#6B7280', lineHeight: 1.5, display: '-webkit-box', WebkitLineClamp: 2, WebkitBoxOrient: 'vertical' as any, overflow: 'hidden' }}>
                          {item.content}
                        </div>
                      </div>
                    </div>
                  );
                })}
              </div>
            </>
          )}

          {/* Trending Programs */}
          {card(
            <>
              {sectionHeader('Trending Programs',
                <span className="material-symbols-outlined" style={{ fontSize: 18, color: '#F59E0B' }}>trending_up</span>
              )}
              <div style={{ padding: '8px 0' }}>
                {loading ? Array.from({ length: 4 }).map((_, i) => (
                  <div key={i} className="trending-row" style={{ padding: '14px 20px', display: 'flex', gap: 12 }}>
                    <div style={{ flex: 1 }}>{skeleton()}</div>
                  </div>
                )) : trending.length === 0 ? (
                  <div style={{ padding: '30px 20px', textAlign: 'center', color: '#9CA3AF', fontSize: 13 }}>No trending programs yet.</div>
                ) : trending.map((t, i) => (
                  <div key={t.id} className="trending-row" style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '13px 20px', borderBottom: i < trending.length - 1 ? '1px solid #F9FAFB' : 'none', cursor: 'default' }}>
                    <div style={{ fontSize: 13, fontWeight: 700, color: '#9CA3AF', width: 20, textAlign: 'center', flexShrink: 0 }}>{i + 1}</div>
                    <div style={{ flex: 1, minWidth: 0 }}>
                      <div style={{ fontWeight: 700, fontSize: 14, color: '#111827', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{t.title}</div>
                      <div style={{ fontSize: 12, color: '#9CA3AF', marginTop: 2 }}>
                        {t.saves.toLocaleString()} saves this week
                      </div>
                    </div>
                    <button style={{ background: 'none', border: 'none', cursor: 'pointer', color: '#F59E0B', padding: 4 }}>
                      <span className="material-symbols-outlined" style={{ fontSize: 18 }}>star</span>
                    </button>
                  </div>
                ))}
              </div>
            </>
          )}
        </div>

        {/* ── Footer ────────────────────────────────────────────────────── */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', paddingTop: 12, borderTop: '1px solid #E5E7EB', fontSize: 12, color: '#9CA3AF' }}>
          <span>© 2024 BaroPulse Enterprise. All rights reserved.</span>
          <div style={{ display: 'flex', gap: 20 }}>
            {['Privacy Policy', 'Terms of Service', 'Security'].map(l => (
              <a key={l} href="#" style={{ color: '#6B7280', textDecoration: 'none', fontWeight: 500 }}
                onMouseEnter={e => (e.currentTarget.style.color = '#00246F')}
                onMouseLeave={e => (e.currentTarget.style.color = '#6B7280')}>
                {l}
              </a>
            ))}
          </div>
        </div>

      </div>

      {showAdd && <AddProgramModal providers={providers} onClose={() => setShowAdd(false)} onSaved={fetchAll} />}
      {showAddProvider && <AddProviderModal onClose={() => setShowAddProvider(false)} onSaved={fetchAll} />}
      {showAddNews && <AddNewsModal scholarships={scholarships} onClose={() => setShowAddNews(false)} onSaved={fetchAll} />}
    </div>
  );
};

export default ScholarshipsPage;
