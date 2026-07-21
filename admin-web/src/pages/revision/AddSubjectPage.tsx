import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { ChevronRight, Save, Info, List, PlusCircle, Trash2, CheckCircle, Eye } from 'lucide-react';
import { createRevisionSubject } from '../../services/adminApi';

const PRIMARY = '#00246f';
const PRIMARY_CONTAINER = '#1e3b8a';
const SURFACE = '#ffffff';
const BORDER = '#c5c6d3';
const BG = '#f8fafc';
const TEXT_MAIN = '#1a1b21';
const TEXT_MUTED = '#444651';
const ERROR = '#ba1a1a';
const ERROR_BG = 'rgba(255,218,214,0.5)';
const INPUT_BG_DISABLED = '#f4f3fa';

export const AddSubjectPage = () => {
  const navigate = useNavigate();
  const [subjectName, setSubjectName] = useState('');
  const [description, setDescription] = useState('');
  const [topics, setTopics] = useState([{ id: Date.now(), topic_name: '', description: '' }]);
  const [isSaving, setIsSaving] = useState(false);

  const handleAddTopic = () => {
    setTopics(prev => [...prev, { id: Date.now(), topic_name: '', description: '' }]);
  };

  const handleRemoveTopic = (id: number) => {
    setTopics(prev => prev.filter(t => t.id !== id));
  };

  const handleTopicChange = (id: number, field: 'topic_name' | 'description', value: string) => {
    setTopics(prev => prev.map(t => t.id === id ? { ...t, [field]: value } : t));
  };

  const handleSave = async () => {
    if (!subjectName.trim()) {
      alert('Subject name is required');
      return;
    }
    setIsSaving(true);
    try {
      const payload = {
        subject_name: subjectName,
        description,
        topics_data: topics
          .filter(t => t.topic_name.trim() !== '')
          .map(t => ({ topic_name: t.topic_name, description: t.description })),
      };
      await createRevisionSubject(payload);
      navigate('/revision');
    } catch (err) {
      console.error(err);
      alert('Failed to create subject. Please try again.');
    } finally {
      setIsSaving(false);
    }
  };

  const today = new Date().toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });

  // ── shared input style
  const inputStyle: React.CSSProperties = {
    width: '100%', padding: '10px 14px',
    background: SURFACE, border: `1px solid ${BORDER}`,
    borderRadius: 8, fontSize: 14, color: TEXT_MAIN,
    outline: 'none', transition: 'border-color 0.2s, box-shadow 0.2s',
    fontFamily: 'Inter, sans-serif',
  };

  const cardStyle: React.CSSProperties = {
    background: SURFACE, border: `1px solid ${BORDER}`,
    borderRadius: 12, padding: 24,
    boxShadow: '0 1px 4px rgba(0,0,0,0.06)',
  };

  const labelStyle: React.CSSProperties = {
    display: 'block', fontSize: 13, fontWeight: 500,
    color: TEXT_MUTED, marginBottom: 6,
  };

  return (
    <div style={{ width: '100%', maxWidth: 1200, margin: '0 auto', fontFamily: 'Inter, sans-serif', color: TEXT_MAIN }}>

      {/* ── Breadcrumb + Title Row ── */}
      <div style={{ display: 'flex', alignItems: 'flex-end', justifyContent: 'space-between', flexWrap: 'wrap', gap: 16, marginBottom: 28 }}>
        <div>
          <nav style={{ display: 'flex', alignItems: 'center', gap: 6, color: TEXT_MUTED, fontSize: 13, marginBottom: 6 }}>
            <span
              style={{ cursor: 'pointer', fontWeight: 500 }}
              onClick={() => navigate('/revision')}
            >
              Revision
            </span>
            <ChevronRight style={{ width: 14, height: 14 }} />
            <span style={{ color: PRIMARY_CONTAINER, fontWeight: 600 }}>Add New Subject</span>
          </nav>
          <h2 style={{ fontSize: 24, fontWeight: 700, color: PRIMARY_CONTAINER, fontFamily: 'Lexend, sans-serif', letterSpacing: '-0.01em', margin: 0 }}>
            Add New Subject
          </h2>
        </div>

        <div style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
          <button
            onClick={() => navigate('/revision')}
            style={{
              padding: '10px 24px', border: `1px solid ${BORDER}`,
              background: 'transparent', borderRadius: 8,
              fontSize: 14, fontWeight: 500, color: PRIMARY, cursor: 'pointer',
              transition: 'background 0.15s',
            }}
            onMouseEnter={e => (e.currentTarget.style.background = '#f4f3fa')}
            onMouseLeave={e => (e.currentTarget.style.background = 'transparent')}
          >
            Cancel
          </button>
          <button
            onClick={handleSave}
            disabled={isSaving}
            style={{
              padding: '10px 24px', background: PRIMARY_CONTAINER,
              color: '#fff', border: 'none', borderRadius: 8,
              fontSize: 14, fontWeight: 600, cursor: isSaving ? 'not-allowed' : 'pointer',
              display: 'flex', alignItems: 'center', gap: 8,
              opacity: isSaving ? 0.7 : 1, transition: 'background 0.15s',
            }}
            onMouseEnter={e => { if (!isSaving) e.currentTarget.style.background = PRIMARY; }}
            onMouseLeave={e => { e.currentTarget.style.background = PRIMARY_CONTAINER; }}
          >
            <Save style={{ width: 16, height: 16 }} />
            {isSaving ? 'Saving…' : 'Save Subject'}
          </button>
        </div>
      </div>

      {/* ── Main 2-col Layout ── */}
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 340px', gap: 24, alignItems: 'start' }}>

        {/* ── LEFT COLUMN ── */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>

          {/* Subject Information */}
          <section style={cardStyle}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8, color: PRIMARY_CONTAINER, marginBottom: 24 }}>
              <Info style={{ width: 20, height: 20 }} />
              <h3 style={{ fontSize: 18, fontWeight: 600, fontFamily: 'Lexend, sans-serif', margin: 0 }}>Subject Information</h3>
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 20 }}>
              {/* Subject Name */}
              <div>
                <label style={labelStyle}>Subject Name</label>
                <input
                  type="text"
                  value={subjectName}
                  onChange={e => setSubjectName(e.target.value)}
                  placeholder="e.g. Advanced Civil Procedure"
                  style={inputStyle}
                  onFocus={e => { e.currentTarget.style.borderColor = PRIMARY_CONTAINER; e.currentTarget.style.boxShadow = `0 0 0 3px rgba(30,59,138,0.12)`; }}
                  onBlur={e => { e.currentTarget.style.borderColor = BORDER; e.currentTarget.style.boxShadow = 'none'; }}
                />
              </div>

              {/* Created At */}
              <div>
                <label style={labelStyle}>Created At</label>
                <input
                  type="text"
                  value={today}
                  disabled
                  style={{ ...inputStyle, background: INPUT_BG_DISABLED, color: TEXT_MUTED, cursor: 'not-allowed' }}
                />
              </div>

              {/* Description - full width */}
              <div style={{ gridColumn: '1 / -1' }}>
                <label style={labelStyle}>Description</label>
                <textarea
                  value={description}
                  onChange={e => setDescription(e.target.value)}
                  placeholder="Brief overview of the curriculum and learning outcomes…"
                  rows={4}
                  style={{ ...inputStyle, resize: 'vertical', lineHeight: 1.6 }}
                  onFocus={e => { e.currentTarget.style.borderColor = PRIMARY_CONTAINER; e.currentTarget.style.boxShadow = `0 0 0 3px rgba(30,59,138,0.12)`; }}
                  onBlur={e => { e.currentTarget.style.borderColor = BORDER; e.currentTarget.style.boxShadow = 'none'; }}
                />
              </div>
            </div>
          </section>

          {/* Topics Management */}
          <section style={cardStyle}>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 24 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, color: PRIMARY_CONTAINER }}>
                <List style={{ width: 20, height: 20 }} />
                <h3 style={{ fontSize: 18, fontWeight: 600, fontFamily: 'Lexend, sans-serif', margin: 0 }}>Subject Topics</h3>
              </div>
              <button
                onClick={handleAddTopic}
                style={{
                  display: 'flex', alignItems: 'center', gap: 6,
                  background: 'none', border: 'none', cursor: 'pointer',
                  color: PRIMARY_CONTAINER, fontSize: 14, fontWeight: 500,
                  transition: 'color 0.15s',
                }}
                onMouseEnter={e => e.currentTarget.style.color = PRIMARY}
                onMouseLeave={e => e.currentTarget.style.color = PRIMARY_CONTAINER}
              >
                <PlusCircle style={{ width: 16, height: 16 }} />
                Add another Topic
              </button>
            </div>

            {/* Table Header */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 2fr 40px', gap: 16, padding: '0 8px 10px', borderBottom: `1px solid ${BORDER}`, marginBottom: 12 }}>
              <span style={{ fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.07em' }}>Topic Name</span>
              <span style={{ fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.07em' }}>Description</span>
              <span />
            </div>

            {/* Topics List */}
            <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
              {topics.map(topic => (
                <div key={topic.id} style={{ display: 'grid', gridTemplateColumns: '1fr 2fr 40px', gap: 16, alignItems: 'center' }}>
                  <input
                    type="text"
                    value={topic.topic_name}
                    onChange={e => handleTopicChange(topic.id, 'topic_name', e.target.value)}
                    placeholder="Topic title"
                    style={{ ...inputStyle, padding: '8px 12px', fontSize: 13 }}
                    onFocus={e => { e.currentTarget.style.borderColor = PRIMARY; e.currentTarget.style.boxShadow = `0 0 0 3px rgba(0,36,111,0.10)`; }}
                    onBlur={e => { e.currentTarget.style.borderColor = BORDER; e.currentTarget.style.boxShadow = 'none'; }}
                  />
                  <input
                    type="text"
                    value={topic.description}
                    onChange={e => handleTopicChange(topic.id, 'description', e.target.value)}
                    placeholder="Brief summary"
                    style={{ ...inputStyle, padding: '8px 12px', fontSize: 13 }}
                    onFocus={e => { e.currentTarget.style.borderColor = PRIMARY; e.currentTarget.style.boxShadow = `0 0 0 3px rgba(0,36,111,0.10)`; }}
                    onBlur={e => { e.currentTarget.style.borderColor = BORDER; e.currentTarget.style.boxShadow = 'none'; }}
                  />
                  <button
                    onClick={() => handleRemoveTopic(topic.id)}
                    title="Remove topic"
                    style={{
                      width: 32, height: 32, borderRadius: '50%', border: 'none',
                      background: 'transparent', cursor: 'pointer', display: 'flex',
                      alignItems: 'center', justifyContent: 'center',
                      color: ERROR, transition: 'background 0.15s',
                    }}
                    onMouseEnter={e => e.currentTarget.style.background = ERROR_BG}
                    onMouseLeave={e => e.currentTarget.style.background = 'transparent'}
                  >
                    <Trash2 style={{ width: 18, height: 18 }} />
                  </button>
                </div>
              ))}
            </div>
          </section>
        </div>

        {/* ── RIGHT COLUMN ── */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>

          {/* Preview Card */}
          <section style={{ ...cardStyle, padding: 0, overflow: 'hidden' }}>
            {/* Hero Banner */}
            <div style={{ height: 160, background: PRIMARY_CONTAINER, position: 'relative', overflow: 'hidden' }}>
              {/* dot grid overlay */}
              <div style={{
                position: 'absolute', inset: 0, opacity: 0.2,
                backgroundImage: 'radial-gradient(circle at 2px 2px, white 1px, transparent 0)',
                backgroundSize: '24px 24px',
              }} />
              <div style={{ position: 'absolute', bottom: 16, left: 20, color: '#fff' }}>
                <p style={{ fontSize: 10, textTransform: 'uppercase', letterSpacing: '0.15em', fontWeight: 700, opacity: 0.7, margin: 0 }}>Preview</p>
                <h4 style={{ fontSize: 18, fontWeight: 700, fontFamily: 'Lexend, sans-serif', margin: '4px 0 0' }}>
                  {subjectName || 'New Subject'}
                </h4>
              </div>
            </div>

            <div style={{ padding: 20 }}>
              <p style={{ fontSize: 13, color: TEXT_MUTED, lineHeight: 1.6, marginBottom: 16 }}>
                Adding a subject automatically makes it available in the Revision portal and Mock Exam generator for eligible students.
              </p>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
                {['Public visibility toggle', 'Revision resource linking', 'Auto-archiving enabled'].map(txt => (
                  <div key={txt} style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                    <CheckCircle style={{ width: 16, height: 16, color: PRIMARY, flexShrink: 0 }} />
                    <span style={{ fontSize: 13, color: TEXT_MUTED }}>{txt}</span>
                  </div>
                ))}
              </div>
            </div>
          </section>

          {/* Visual Branding */}
          <section style={{ ...cardStyle, background: 'rgba(30,59,138,0.04)', border: '1px solid rgba(30,59,138,0.12)' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8, color: PRIMARY_CONTAINER, marginBottom: 16 }}>
              <Eye style={{ width: 18, height: 18 }} />
              <h4 style={{ fontSize: 14, fontWeight: 700, margin: 0 }}>Subject Visual Branding</h4>
            </div>
            <div style={{ borderRadius: 8, overflow: 'hidden', border: `1px solid ${BORDER}`, position: 'relative' }}>
              <img
                src="https://lh3.googleusercontent.com/aida-public/AB6AXuBU2LjfatZy2OysQwcEnDXnTd0QBkW3vrzGuVRObf53LtoqmNIaGlmJZUGlc8qdgfpn22Ccn4pIBJtPuhNUjfodg867EMp0jJlV1Dq_k-a5uh4RzDxcM7rm3wIPfO5wA3dYFJedUy6vHC6I8CQ8K_t-LJK60-GKbUQd-ynDQRHMMHi0WeVWiv2H-gRkMLY1EFX9SywZHSqUmpWFyry1m2ySdT6pBg1kWtNuGEhPMXM65_QkpDwxWdzOVg"
                alt="Branding thumbnail"
                style={{ width: '100%', height: 140, objectFit: 'cover', display: 'block' }}
              />
            </div>
            <p style={{ marginTop: 10, fontSize: 11, color: TEXT_MUTED, lineHeight: 1.6 }}>
              This visual will be used as the thumbnail in the Student Portal library view.
            </p>
          </section>
        </div>
      </div>
    </div>
  );
};
