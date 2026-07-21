import React, { useState, useRef } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  ChevronRight, Save, X, Upload, Building2, MapPin, Globe,
  FileText, ShieldCheck, Image as ImageIcon, Loader2, CheckCircle, AlertCircle
} from 'lucide-react';
import { createUniversity } from '../services/adminApi';

const PRIMARY = '#1E3B8A';
const PRIMARY_CONTAINER = '#1e3b8a';
const SURFACE = '#FFFFFF';
const BG = '#F8FAFC';
const BORDER = '#E2E8F0';
const TEXT_MUTED = '#64748B';
const TEXT_MAIN = '#0F172A';
const TEXT_SECONDARY = '#444651';

// ─── Reusable Field Components ────────────────────────────────────────────────
const Label: React.FC<{ children: React.ReactNode; required?: boolean }> = ({ children, required }) => (
  <label style={{ display: 'block', fontSize: 14, fontWeight: 500, color: TEXT_MAIN, marginBottom: 8 }}>
    {children} {required && <span style={{ color: '#BA1A1A' }}>*</span>}
  </label>
);

const inputStyle: React.CSSProperties = {
  width: '100%', boxSizing: 'border-box',
  background: '#fff', border: `1px solid ${BORDER}`,
  borderRadius: 8, padding: '10px 12px',
  fontSize: 14, color: TEXT_MAIN,
  transition: 'border-color 0.2s, box-shadow 0.2s',
  outline: 'none',
};

const Field: React.FC<{
  label: string; placeholder?: string; type?: string;
  required?: boolean; value: string;
  onChange: (v: string) => void; prefix?: string;
}> = ({ label, placeholder, type = 'text', required, value, onChange, prefix }) => (
  <div>
    <Label required={required}>{label}</Label>
    <div style={{ position: 'relative' }}>
      {prefix && (
        <span style={{ position: 'absolute', left: 12, top: '50%', transform: 'translateY(-50%)', fontSize: 13, color: TEXT_MUTED, fontFamily: 'monospace', pointerEvents: 'none' }}>
          {prefix}
        </span>
      )}
      <input
        type={type}
        placeholder={placeholder}
        value={value}
        required={required}
        onChange={e => onChange(e.target.value)}
        style={{ ...inputStyle, paddingLeft: prefix ? 60 : 12 }}
        onFocus={e => { e.target.style.borderColor = PRIMARY; e.target.style.boxShadow = '0 0 0 2px rgba(30,59,138,0.1)'; }}
        onBlur={e => { e.target.style.borderColor = BORDER; e.target.style.boxShadow = 'none'; }}
      />
    </div>
  </div>
);

const SelectField: React.FC<{
  label: string; required?: boolean; value: string;
  onChange: (v: string) => void; options: string[];
}> = ({ label, required, value, onChange, options }) => (
  <div>
    <Label required={required}>{label}</Label>
    <select
      value={value}
      required={required}
      onChange={e => onChange(e.target.value)}
      style={{ ...inputStyle, appearance: 'none', cursor: 'pointer', backgroundImage: `url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='%2364748B' stroke-width='2'%3E%3Cpolyline points='6 9 12 15 18 9'%3E%3C/polyline%3E%3C/svg%3E")`, backgroundRepeat: 'no-repeat', backgroundPosition: 'right 12px center' }}
      onFocus={e => { e.target.style.borderColor = PRIMARY; e.target.style.boxShadow = '0 0 0 2px rgba(30,59,138,0.1)'; }}
      onBlur={e => { e.target.style.borderColor = BORDER; e.target.style.boxShadow = 'none'; }}
    >
      {options.map(opt => <option key={opt} value={opt.toLowerCase()}>{opt}</option>)}
    </select>
  </div>
);

const TextAreaField: React.FC<{
  label: string; placeholder?: string; rows?: number;
  value: string; onChange: (v: string) => void;
}> = ({ label, placeholder, rows = 5, value, onChange }) => (
  <div>
    <Label>{label}</Label>
    <textarea
      rows={rows}
      placeholder={placeholder}
      value={value}
      onChange={e => onChange(e.target.value)}
      style={{ ...inputStyle, resize: 'none', lineHeight: 1.6 }}
      onFocus={e => { e.target.style.borderColor = PRIMARY; e.target.style.boxShadow = '0 0 0 2px rgba(30,59,138,0.1)'; }}
      onBlur={e => { e.target.style.borderColor = BORDER; e.target.style.boxShadow = 'none'; }}
    />
  </div>
);

// ─── Section Card ─────────────────────────────────────────────────────────────
const SectionCard: React.FC<{ icon: React.ReactNode; title: string; children: React.ReactNode; style?: React.CSSProperties }> = ({ icon, title, children, style }) => (
  <section style={{ background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 12, padding: 24, ...style }}>
    <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 20, paddingBottom: 16, borderBottom: `1px solid ${BORDER}` }}>
      <span style={{ color: PRIMARY_CONTAINER }}>{icon}</span>
      <h3 style={{ fontSize: 18, fontWeight: 600, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>{title}</h3>
    </div>
    {children}
  </section>
);

// ─── Toggle ───────────────────────────────────────────────────────────────────
const Toggle: React.FC<{ label: string; subtitle: string; checked: boolean; onChange: (v: boolean) => void }> = ({ label, subtitle, checked, onChange }) => (
  <label style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', cursor: 'pointer', padding: '4px 0' }}>
    <div>
      <p style={{ fontSize: 14, fontWeight: 500, color: TEXT_MAIN, margin: 0 }}>{label}</p>
      <p style={{ fontSize: 13, color: TEXT_MUTED, margin: '2px 0 0' }}>{subtitle}</p>
    </div>
    <div
      onClick={() => onChange(!checked)}
      style={{
        width: 44, height: 24, borderRadius: 99, background: checked ? PRIMARY : '#CBD5E1',
        position: 'relative', transition: 'background 0.2s', flexShrink: 0,
        cursor: 'pointer',
      }}
    >
      <div style={{
        width: 20, height: 20, borderRadius: '50%', background: '#fff',
        position: 'absolute', top: 2,
        left: checked ? 22 : 2, transition: 'left 0.2s',
        boxShadow: '0 1px 3px rgba(0,0,0,0.2)',
      }} />
    </div>
  </label>
);

// ─── Upload Box ───────────────────────────────────────────────────────────────
const UploadBox: React.FC<{ label: string; hint: string; minHeight?: number; preview?: string; onFile: (f: File) => void }> = ({ label, hint, minHeight = 140, preview, onFile }) => {
  const ref = useRef<HTMLInputElement>(null);
  const [hover, setHover] = useState(false);
  return (
    <div>
      <Label>{label}</Label>
      <div
        onClick={() => ref.current?.click()}
        onMouseEnter={() => setHover(true)}
        onMouseLeave={() => setHover(false)}
        style={{
          border: `2px dashed ${hover ? PRIMARY : BORDER}`,
          borderRadius: 12, padding: 16, cursor: 'pointer',
          background: hover ? '#EFF6FF' : '#F8FAFC',
          display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
          minHeight, transition: 'all 0.2s', position: 'relative', overflow: 'hidden',
        }}
      >
        {preview
          ? <img src={preview} alt="Preview" style={{ width: '100%', height: '100%', objectFit: 'cover', position: 'absolute', inset: 0, borderRadius: 10 }} />
          : <>
            <Upload style={{ width: 36, height: 36, color: hover ? PRIMARY : TEXT_MUTED, marginBottom: 8 }} />
            <p style={{ fontSize: 13, color: hover ? PRIMARY : TEXT_MUTED, margin: 0, fontWeight: 500 }}>Click to upload</p>
            <p style={{ fontSize: 11, color: TEXT_MUTED, margin: '4px 0 0', textTransform: 'uppercase', letterSpacing: '0.05em' }}>{hint}</p>
          </>
        }
        {preview && (
          <div style={{ position: 'absolute', inset: 0, background: 'rgba(0,0,0,0.4)', display: hover ? 'flex' : 'none', alignItems: 'center', justifyContent: 'center', borderRadius: 10 }}>
            <ImageIcon style={{ color: '#fff', width: 24, height: 24 }} />
          </div>
        )}
      </div>
      <input ref={ref} type="file" accept="image/*" style={{ display: 'none' }} onChange={e => e.target.files?.[0] && onFile(e.target.files[0])} />
    </div>
  );
};

// ─── Main Page ────────────────────────────────────────────────────────────────
const AddInstitutionPage: React.FC = () => {
  const navigate = useNavigate();
  const [submitting, setSubmitting] = useState(false);
  const [success, setSuccess] = useState(false);
  const [error, setError] = useState<string | null>(null);

  // Form state
  const [name, setName] = useState('');
  const [shortName, setShortName] = useState('');
  const [code, setCode] = useState('');
  const [type, setType] = useState('public');
  const [foundedYear, setFoundedYear] = useState('');
  const [streetAddress, setStreetAddress] = useState('');
  const [city, setCity] = useState('');
  const [region, setRegion] = useState('');
  const [country, setCountry] = useState('Somalia');
  const [website, setWebsite] = useState('');
  const [email, setEmail] = useState('');
  const [phone, setPhone] = useState('');
  const [description, setDescription] = useState('');
  const [history, setHistory] = useState('');
  const [totalStudents, setTotalStudents] = useState('');
  const [acceptanceRate, setAcceptanceRate] = useState('');
  const [nationalRank, setNationalRank] = useState('');
  const [intlRank, setIntlRank] = useState('');
  const [isActive, setIsActive] = useState(true);
  const [isVerified, setIsVerified] = useState(false);
  const [logoPreview, setLogoPreview] = useState<string | undefined>();
  const [coverPreview, setCoverPreview] = useState<string | undefined>();

  const handleLogoFile = (f: File) => setLogoPreview(URL.createObjectURL(f));
  const handleCoverFile = (f: File) => setCoverPreview(URL.createObjectURL(f));

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!name || !city || !country) {
      setError('Please fill in all required fields (Name, City, Country).');
      return;
    }
    setSubmitting(true);
    setError(null);
    try {
      const payload = {
        name, short_name: shortName, code: code || undefined,
        type, founded_year: foundedYear ? parseInt(foundedYear) : undefined,
        location: streetAddress || city,
        city, region, country,
        website: website ? `https://${website}` : undefined,
        email, phone,
        description, history,
        total_students: totalStudents ? parseInt(totalStudents) : 0,
        acceptance_rate: acceptanceRate ? parseFloat(acceptanceRate) : undefined,
        national_rank: nationalRank ? parseInt(nationalRank) : undefined,
        international_rank: intlRank ? parseInt(intlRank) : undefined,
        is_active: isActive, is_verified: isVerified,
      };
      await createUniversity(payload);
      setSuccess(true);
      setTimeout(() => navigate('/universities'), 1800);
    } catch (err: any) {
      const detail = err?.response?.data;
      if (typeof detail === 'object') {
        const msgs = Object.entries(detail).map(([k, v]) => `${k}: ${Array.isArray(v) ? v.join(', ') : v}`).join(' | ');
        setError(msgs);
      } else {
        setError('Failed to add institution. Please try again.');
      }
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div style={{ maxWidth: 1440, margin: '0 auto' }}>
      {/* Breadcrumb */}
      <div style={{ padding: '20px 32px 0', display: 'flex', alignItems: 'center', gap: 6, fontSize: 12, fontWeight: 500, color: TEXT_MUTED }}>
        <span style={{ cursor: 'pointer', color: PRIMARY }} onClick={() => navigate('/universities')}>University Portal</span>
        <ChevronRight style={{ width: 14, height: 14 }} />
        <span style={{ color: TEXT_MAIN }}>Add New Institution</span>
      </div>

      {/* Page Header */}
      <div style={{ padding: '20px 32px', display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: 16 }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
          <Building2 style={{ width: 28, height: 28, color: PRIMARY }} strokeWidth={1.5} />
          <h2 style={{ fontSize: 24, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Add New Institution</h2>
        </div>
        <div style={{ display: 'flex', gap: 12 }}>
          <button type="button" onClick={() => navigate('/universities')}
            style={{ padding: '10px 20px', borderRadius: 8, border: `1px solid ${BORDER}`, background: SURFACE, color: PRIMARY, fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>
            Cancel
          </button>
          <button type="submit" form="institution-form" disabled={submitting}
            style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 20px', borderRadius: 8, border: 'none', background: PRIMARY, color: '#fff', fontSize: 13, fontWeight: 600, cursor: submitting ? 'not-allowed' : 'pointer', opacity: submitting ? 0.7 : 1 }}>
            {submitting ? <Loader2 style={{ width: 16, height: 16, animation: 'spin 1s linear infinite' }} /> : <Building2 style={{ width: 16, height: 16 }} />}
            Add Institution
          </button>
        </div>
      </div>

      {/* Success Banner */}
      {success && (
        <div style={{ margin: '0 32px 16px', padding: '14px 20px', background: '#F0FDF4', border: '1px solid #DCFCE7', borderRadius: 10, display: 'flex', alignItems: 'center', gap: 10 }}>
          <CheckCircle style={{ width: 20, height: 20, color: '#16A34A' }} />
          <span style={{ fontSize: 14, fontWeight: 600, color: '#15803D' }}>Institution added successfully! Redirecting…</span>
        </div>
      )}

      {/* Error Banner */}
      {error && (
        <div style={{ margin: '0 32px 16px', padding: '14px 20px', background: '#FFF1F2', border: '1px solid #FECDD3', borderRadius: 10, display: 'flex', alignItems: 'flex-start', gap: 10 }}>
          <AlertCircle style={{ width: 20, height: 20, color: '#E11D48', flexShrink: 0, marginTop: 1 }} />
          <span style={{ fontSize: 14, color: '#BE123C', lineHeight: 1.5 }}>{error}</span>
          <X style={{ width: 16, height: 16, color: '#E11D48', marginLeft: 'auto', cursor: 'pointer', flexShrink: 0 }} onClick={() => setError(null)} />
        </div>
      )}

      {/* ── Bento Grid Form ── */}
      <form id="institution-form" onSubmit={handleSubmit} style={{ display: 'grid', gridTemplateColumns: 'repeat(12, 1fr)', gap: 24, padding: '0 32px 60px' }}>

        {/* ── Left Column (8 cols) ── */}
        <div style={{ gridColumn: 'span 8', display: 'flex', flexDirection: 'column', gap: 24 }}>
          {/* ── Basic Information ── */}
          <SectionCard icon={<FileText style={{ width: 20, height: 20 }} />} title="Basic Information">
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
              <div style={{ gridColumn: '1 / -1' }}>
                <Field label="Institution Name" placeholder="e.g. Somali National University" required value={name} onChange={setName} />
              </div>
              <Field label="Short Name / Acronym" placeholder="e.g. SNU" value={shortName} onChange={setShortName} />
              <Field label="Institution Code" placeholder="e.g. UNIV-001" value={code} onChange={setCode} />
              <SelectField label="Institution Type" required value={type} onChange={setType}
                options={['Public', 'Private', 'Government', 'International']} />
              <Field label="Founded Year" placeholder="YYYY" type="number" value={foundedYear} onChange={setFoundedYear} />
            </div>
          </SectionCard>



          {/* ── Location Details ── */}
          <SectionCard icon={<MapPin style={{ width: 20, height: 20 }} />} title="Location Details">
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
              <div style={{ gridColumn: '1 / -1' }}>
                <Field label="Street Address" placeholder="e.g. 123 Academic Way" value={streetAddress} onChange={setStreetAddress} />
              </div>
              <Field label="City" placeholder="e.g. Mogadishu" required value={city} onChange={setCity} />
              <Field label="Region / State" placeholder="e.g. Banadir" value={region} onChange={setRegion} />
              <div style={{ gridColumn: '1 / -1' }}>
                <SelectField label="Country" required value={country} onChange={setCountry}
                  options={['Somalia', 'Ethiopia', 'Kenya', 'Uganda', 'Tanzania', 'United States', 'United Kingdom', 'Canada', 'Australia']} />
              </div>
            </div>
          </SectionCard>

          {/* ── Contact & Online Presence ── */}
          <SectionCard icon={<Globe style={{ width: 20, height: 20 }} />} title="Contact & Online Presence">
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
              <div style={{ gridColumn: '1 / -1' }}>
                <Field label="Official Website URL" placeholder="www.university.edu" prefix="https://" value={website} onChange={setWebsite} />
              </div>
              <Field label="Admissions Email" placeholder="admissions@university.edu" type="email" value={email} onChange={setEmail} />
              <Field label="Contact Phone" placeholder="+252 000 000 000" type="tel" value={phone} onChange={setPhone} />
            </div>
          </SectionCard>
        </div>

        {/* ── Right Column (4 cols) ── */}
        <div style={{ gridColumn: 'span 4', display: 'flex', flexDirection: 'column', gap: 24 }}>
          {/* Media */}
          <SectionCard icon={<ImageIcon style={{ width: 20, height: 20 }} />} title="Media Assets">
            <div style={{ display: 'flex', flexDirection: 'column', gap: 20 }}>
              <UploadBox label="Institution Logo" hint="PNG, JPG up to 5MB (Square)" preview={logoPreview} onFile={handleLogoFile} />
              <UploadBox label="Cover Image" hint="PNG, JPG up to 5MB (Wide)" minHeight={128} preview={coverPreview} onFile={handleCoverFile} />
            </div>
          </SectionCard>

          {/* Status */}
          <SectionCard icon={<ShieldCheck style={{ width: 20, height: 20 }} />} title="Status & Verification">
            <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
              <Toggle label="Is Active" subtitle="Visible on the platform" checked={isActive} onChange={setIsActive} />
              <div style={{ height: 1, background: BORDER }} />
              <Toggle label="Is Verified" subtitle="Trust badge verification" checked={isVerified} onChange={setIsVerified} />
            </div>
          </SectionCard>
        </div>

        {/* ── Institutional Narrative & Scale (full width) ── */}
        <div style={{ gridColumn: 'span 12' }}>
          <SectionCard icon={<FileText style={{ width: 20, height: 20 }} />} title="Institutional Narrative & Scale">
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
              <TextAreaField label="Description" placeholder="Briefly describe the institution's mission and focus..." value={description} onChange={setDescription} />
              <TextAreaField label="Institutional History" placeholder="Key historical milestones..." value={history} onChange={setHistory} />
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
                <Field label="Total Students" placeholder="0" type="number" value={totalStudents} onChange={setTotalStudents} />
                <Field label="Acceptance Rate (%)" placeholder="0.0" type="number" value={acceptanceRate} onChange={setAcceptanceRate} />
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
                <Field label="National Rank" placeholder="#" type="number" value={nationalRank} onChange={setNationalRank} />
                <Field label="International Rank" placeholder="#" type="number" value={intlRank} onChange={setIntlRank} />
              </div>
            </div>
          </SectionCard>
        </div>

        {/* ── Final Submit Bar ── */}
        <div style={{ gridColumn: 'span 12', display: 'flex', justifyContent: 'flex-end', gap: 16, paddingTop: 16, borderTop: `1px solid ${BORDER}` }}>
          <button type="button" onClick={() => navigate('/universities')}
            style={{ padding: '12px 28px', borderRadius: 8, border: `1px solid ${BORDER}`, background: SURFACE, color: TEXT_MAIN, fontSize: 14, fontWeight: 600, cursor: 'pointer' }}>
            Cancel
          </button>
          <button type="submit" disabled={submitting}
            style={{ display: 'flex', alignItems: 'center', gap: 10, padding: '12px 32px', borderRadius: 8, border: 'none', background: PRIMARY, color: '#fff', fontSize: 14, fontWeight: 600, cursor: submitting ? 'not-allowed' : 'pointer', opacity: submitting ? 0.7 : 1, boxShadow: '0 4px 14px rgba(30,59,138,0.25)' }}>
            {submitting
              ? <><Loader2 style={{ width: 18, height: 18, animation: 'spin 1s linear infinite' }} /> Saving…</>
              : <><Save style={{ width: 18, height: 18 }} /> Submit Institution Data</>
            }
          </button>
        </div>
      </form>

      <style>{`@keyframes spin { from { transform: rotate(0deg); } to { transform: rotate(360deg); } }`}</style>
    </div>
  );
};

export default AddInstitutionPage;
