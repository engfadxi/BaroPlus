import React, { useState, useEffect, useCallback } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import {
  ChevronRight, Plus, Edit2, Trash2, CheckCircle, XCircle,
  BookOpen, HelpCircle, Filter, Save, X, AlertCircle
} from 'lucide-react';
import {
  getRevisionSubjects, getRevisionTopics,
  getRevisionQuestions, createRevisionQuestion,
  updateRevisionQuestion, deleteRevisionQuestion
} from '../../services/adminApi';

// ── constants
const PRIMARY = '#00246f';
const PRIMARY_CONTAINER = '#1e3b8a';
const SURFACE = '#ffffff';
const BORDER = '#e2e8f0';
const BG = '#f8fafc';
const TEXT_MAIN = '#0f172a';
const TEXT_MUTED = '#64748b';
const ERROR = '#ba1a1a';
const SUCCESS = '#16a34a';

const DIFFICULTY_COLORS: Record<string, { bg: string; color: string }> = {
  easy:   { bg: '#dcfce7', color: '#15803d' },
  medium: { bg: '#fef9c3', color: '#b45309' },
  hard:   { bg: '#fee2e2', color: '#b91c1c' },
};

const CORRECT_OPTIONS = ['A', 'B', 'C', 'D'] as const;

interface Question {
  question_id: number;
  topic: number;
  topic_name: string;
  subject_name: string;
  question_text: string;
  option_a: string; option_b: string; option_c: string; option_d: string;
  correct_answer: string;
  correct_option_text: string;
  explanation: string;
  difficulty: string;
  is_active: boolean;
  created_at: string;
}

const emptyForm = () => ({
  topic: 0,
  question_text: '',
  option_a: '', option_b: '', option_c: '', option_d: '',
  correct_answer: 'A',
  explanation: '',
  difficulty: 'medium',
  is_active: true,
});

// ── shared input style
const inp = (extra?: React.CSSProperties): React.CSSProperties => ({
  width: '100%', padding: '9px 12px',
  border: `1px solid ${BORDER}`, borderRadius: 8,
  fontSize: 13, fontFamily: 'Inter, sans-serif',
  color: TEXT_MAIN, background: SURFACE, outline: 'none',
  transition: 'border-color 0.15s, box-shadow 0.15s',
  ...extra,
});

const card: React.CSSProperties = {
  background: SURFACE, border: `1px solid ${BORDER}`,
  borderRadius: 12, boxShadow: '0 1px 3px rgba(0,0,0,0.05)',
};

export const RevisionQuestionsPage = () => {
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();

  // ── filter state
  const [subjects, setSubjects] = useState<any[]>([]);
  const [topics, setTopics] = useState<any[]>([]);
  const [selectedSubjectId, setSelectedSubjectId] = useState<number | null>(null);
  const [selectedTopicId, setSelectedTopicId] = useState<number | null>(null);

  // ── questions state
  const [questions, setQuestions] = useState<Question[]>([]);
  const [loading, setLoading] = useState(false);

  // ── modal state
  const [showModal, setShowModal] = useState(false);
  const [editingQuestion, setEditingQuestion] = useState<Question | null>(null);
  const [form, setForm] = useState(emptyForm());
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  // ── confirm delete
  const [deleteId, setDeleteId] = useState<number | null>(null);

  // load subjects
  useEffect(() => {
    getRevisionSubjects({ page_size: 100 })
      .then(r => setSubjects(r.data.results || r.data))
      .catch(() => {});
  }, []);

  // load topics when subject changes
  useEffect(() => {
    if (!selectedSubjectId) { setTopics([]); setSelectedTopicId(null); return; }
    getRevisionTopics({ subject_id: selectedSubjectId, page_size: 100 })
      .then(r => setTopics(r.data.results || r.data))
      .catch(() => {});
    setSelectedTopicId(null);
  }, [selectedSubjectId]);

  // load questions
  const loadQuestions = useCallback(() => {
    if (!selectedTopicId && !selectedSubjectId) { setQuestions([]); return; }
    setLoading(true);
    const params: any = { page_size: 100 };
    if (selectedTopicId) params.topic_id = selectedTopicId;
    else if (selectedSubjectId) params.subject_id = selectedSubjectId;
    getRevisionQuestions(params)
      .then(r => setQuestions(r.data.results || r.data))
      .catch(() => {})
      .finally(() => setLoading(false));
  }, [selectedTopicId, selectedSubjectId]);

  useEffect(() => { loadQuestions(); }, [loadQuestions]);

  // ── open Add modal
  const openAdd = () => {
    setEditingQuestion(null);
    setForm({ ...emptyForm(), topic: selectedTopicId || 0 });
    setError('');
    setShowModal(true);
  };

  // ── open Edit modal
  const openEdit = (q: Question) => {
    setEditingQuestion(q);
    setForm({
      topic: q.topic,
      question_text: q.question_text,
      option_a: q.option_a, option_b: q.option_b,
      option_c: q.option_c, option_d: q.option_d,
      correct_answer: q.correct_answer,
      explanation: q.explanation || '',
      difficulty: q.difficulty,
      is_active: q.is_active,
    });
    setError('');
    setShowModal(true);
  };

  // ── save
  const handleSave = async () => {
    if (!form.topic) { setError('Please select a topic.'); return; }
    if (!form.question_text.trim()) { setError('Question text is required.'); return; }
    if (!form.option_a.trim() || !form.option_b.trim() || !form.option_c.trim() || !form.option_d.trim()) {
      setError('All four options are required.'); return;
    }
    setSaving(true); setError('');
    try {
      if (editingQuestion) {
        await updateRevisionQuestion(editingQuestion.question_id, form);
      } else {
        await createRevisionQuestion(form);
      }
      setShowModal(false);
      loadQuestions();
    } catch (e: any) {
      setError(e?.response?.data?.detail || JSON.stringify(e?.response?.data) || 'Save failed.');
    } finally { setSaving(false); }
  };

  // ── delete
  const handleDelete = async () => {
    if (!deleteId) return;
    try { await deleteRevisionQuestion(deleteId); loadQuestions(); }
    catch {} finally { setDeleteId(null); }
  };

  // ── toggle active
  const toggleActive = async (q: Question) => {
    try {
      await updateRevisionQuestion(q.question_id, { is_active: !q.is_active });
      loadQuestions();
    } catch {}
  };

  const formField = (label: string, key: keyof typeof form, placeholder = '') => (
    <div>
      <label style={{ display: 'block', fontSize: 12, fontWeight: 600, color: TEXT_MUTED, marginBottom: 4, textTransform: 'uppercase', letterSpacing: '0.05em' }}>{label}</label>
      <input
        style={inp()}
        placeholder={placeholder}
        value={String(form[key])}
        onChange={e => setForm(f => ({ ...f, [key]: e.target.value }))}
        onFocus={e => { e.currentTarget.style.borderColor = PRIMARY_CONTAINER; e.currentTarget.style.boxShadow = '0 0 0 3px rgba(30,59,138,0.1)'; }}
        onBlur={e => { e.currentTarget.style.borderColor = BORDER; e.currentTarget.style.boxShadow = 'none'; }}
      />
    </div>
  );

  return (
    <div style={{ width: '100%', maxWidth: 1200, margin: '0 auto', fontFamily: 'Inter, sans-serif' }}>

      {/* ── Header ── */}
      <div style={{ display: 'flex', alignItems: 'flex-end', justifyContent: 'space-between', flexWrap: 'wrap', gap: 16, marginBottom: 28 }}>
        <div>
          <nav style={{ display: 'flex', alignItems: 'center', gap: 6, color: TEXT_MUTED, fontSize: 13, marginBottom: 6 }}>
            <span style={{ cursor: 'pointer', fontWeight: 500 }} onClick={() => navigate('/revision')}>Revision</span>
            <ChevronRight style={{ width: 14, height: 14 }} />
            <span style={{ color: PRIMARY_CONTAINER, fontWeight: 600 }}>Revision Questions</span>
          </nav>
          <h2 style={{ fontSize: 24, fontWeight: 700, color: PRIMARY_CONTAINER, fontFamily: 'Lexend, sans-serif', margin: 0 }}>
            Revision Questions
          </h2>
          <p style={{ fontSize: 13, color: TEXT_MUTED, marginTop: 4 }}>
            Select a subject and topic to manage MCQ questions.
          </p>
        </div>
        <button
          onClick={openAdd}
          disabled={!selectedTopicId}
          style={{
            display: 'flex', alignItems: 'center', gap: 8,
            padding: '10px 20px', background: selectedTopicId ? PRIMARY_CONTAINER : '#e2e8f0',
            color: selectedTopicId ? '#fff' : TEXT_MUTED,
            border: 'none', borderRadius: 8, fontSize: 14, fontWeight: 600,
            cursor: selectedTopicId ? 'pointer' : 'not-allowed',
            transition: 'background 0.15s',
          }}
          onMouseEnter={e => { if (selectedTopicId) e.currentTarget.style.background = PRIMARY; }}
          onMouseLeave={e => { e.currentTarget.style.background = selectedTopicId ? PRIMARY_CONTAINER : '#e2e8f0'; }}
        >
          <Plus style={{ width: 16, height: 16 }} />
          Add Revision Question
        </button>
      </div>

      {/* ── Filter Row ── */}
      <div style={{ ...card, padding: '16px 20px', marginBottom: 24, display: 'flex', gap: 16, flexWrap: 'wrap', alignItems: 'center' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, color: TEXT_MUTED }}>
          <Filter style={{ width: 16, height: 16 }} />
          <span style={{ fontSize: 13, fontWeight: 600 }}>Filter:</span>
        </div>

        {/* Subject select */}
        <div style={{ flex: 1, minWidth: 180 }}>
          <label style={{ display: 'block', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, marginBottom: 4, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Subject</label>
          <select
            style={inp()}
            value={selectedSubjectId || ''}
            onChange={e => setSelectedSubjectId(e.target.value ? Number(e.target.value) : null)}
          >
            <option value="">— Select Subject —</option>
            {subjects.map(s => <option key={s.subject_id} value={s.subject_id}>{s.subject_name}</option>)}
          </select>
        </div>

        {/* Topic select */}
        <div style={{ flex: 1, minWidth: 180 }}>
          <label style={{ display: 'block', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, marginBottom: 4, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Topic</label>
          <select
            style={inp({ background: selectedSubjectId ? SURFACE : '#f8fafc' })}
            value={selectedTopicId || ''}
            onChange={e => setSelectedTopicId(e.target.value ? Number(e.target.value) : null)}
            disabled={!selectedSubjectId}
          >
            <option value="">— All Topics —</option>
            {topics.map(t => <option key={t.topic_id} value={t.topic_id}>{t.topic_name}</option>)}
          </select>
        </div>

        {/* Stats pill */}
        {questions.length > 0 && (
          <div style={{ marginLeft: 'auto', background: '#eff6ff', color: PRIMARY_CONTAINER, borderRadius: 20, padding: '4px 14px', fontSize: 12, fontWeight: 700 }}>
            {questions.length} question{questions.length !== 1 ? 's' : ''}
          </div>
        )}
      </div>

      {/* ── Empty / Loading states ── */}
      {!selectedSubjectId && (
        <div style={{ ...card, padding: 60, textAlign: 'center', color: TEXT_MUTED }}>
          <BookOpen style={{ width: 48, height: 48, margin: '0 auto 16px', opacity: 0.3 }} />
          <p style={{ fontSize: 15, fontWeight: 500 }}>Select a subject to get started</p>
          <p style={{ fontSize: 13, marginTop: 4 }}>Then choose a topic to view or add revision questions.</p>
        </div>
      )}

      {selectedSubjectId && !selectedTopicId && topics.length > 0 && (
        <div style={{ ...card, padding: 40, textAlign: 'center', color: TEXT_MUTED }}>
          <HelpCircle style={{ width: 40, height: 40, margin: '0 auto 12px', opacity: 0.3 }} />
          <p style={{ fontSize: 14, fontWeight: 500 }}>Select a topic to view questions</p>
        </div>
      )}

      {loading && (
        <div style={{ ...card, padding: 40, textAlign: 'center', color: TEXT_MUTED }}>
          <p>Loading questions…</p>
        </div>
      )}

      {/* ── Questions Table ── */}
      {!loading && selectedTopicId && (
        <div style={card}>
          {/* Table header */}
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 100px 80px 80px 80px 80px', gap: 12, padding: '12px 20px', borderBottom: `1px solid ${BORDER}`, background: BG, borderRadius: '12px 12px 0 0' }}>
            {['Question', 'Topic', 'Difficulty', 'Answer', 'Active', 'Actions'].map(h => (
              <span key={h} style={{ fontSize: 11, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>{h}</span>
            ))}
          </div>

          {questions.length === 0 ? (
            <div style={{ padding: 40, textAlign: 'center', color: TEXT_MUTED }}>
              <p style={{ fontSize: 14 }}>No questions for this topic yet.</p>
              <button
                onClick={openAdd}
                style={{ marginTop: 12, padding: '8px 20px', background: PRIMARY_CONTAINER, color: '#fff', border: 'none', borderRadius: 8, fontSize: 13, fontWeight: 600, cursor: 'pointer' }}
              >
                + Add First Question
              </button>
            </div>
          ) : (
            questions.map((q, i) => {
              const diff = DIFFICULTY_COLORS[q.difficulty] || DIFFICULTY_COLORS.medium;
              return (
                <div
                  key={q.question_id}
                  style={{
                    display: 'grid', gridTemplateColumns: '1fr 100px 80px 80px 80px 80px',
                    gap: 12, padding: '14px 20px', alignItems: 'center',
                    borderBottom: i < questions.length - 1 ? `1px solid ${BORDER}` : 'none',
                    transition: 'background 0.1s',
                  }}
                  onMouseEnter={e => (e.currentTarget.style.background = BG)}
                  onMouseLeave={e => (e.currentTarget.style.background = 'transparent')}
                >
                  {/* Question text */}
                  <div>
                    <p style={{ fontSize: 13, fontWeight: 500, color: TEXT_MAIN, margin: 0, lineHeight: 1.4 }}>
                      {q.question_text.length > 90 ? q.question_text.slice(0, 90) + '…' : q.question_text}
                    </p>
                    <p style={{ fontSize: 11, color: TEXT_MUTED, margin: '3px 0 0' }}>
                      ✓ {q.correct_answer}: {q.correct_option_text?.slice(0, 40)}
                    </p>
                  </div>

                  {/* Topic */}
                  <span style={{ fontSize: 11, color: TEXT_MUTED, fontWeight: 500 }}>{q.topic_name}</span>

                  {/* Difficulty badge */}
                  <span style={{ padding: '3px 10px', borderRadius: 20, fontSize: 11, fontWeight: 700, background: diff.bg, color: diff.color, textTransform: 'capitalize', display: 'inline-block' }}>
                    {q.difficulty}
                  </span>

                  {/* Correct answer */}
                  <span style={{ fontSize: 13, fontWeight: 700, color: PRIMARY_CONTAINER }}>{q.correct_answer}</span>

                  {/* Active toggle */}
                  <button onClick={() => toggleActive(q)} style={{ background: 'none', border: 'none', cursor: 'pointer', display: 'flex', alignItems: 'center' }}>
                    {q.is_active
                      ? <CheckCircle style={{ width: 18, height: 18, color: SUCCESS }} />
                      : <XCircle style={{ width: 18, height: 18, color: '#94a3b8' }} />
                    }
                  </button>

                  {/* Actions */}
                  <div style={{ display: 'flex', gap: 6 }}>
                    <button
                      onClick={() => openEdit(q)}
                      style={{ width: 30, height: 30, borderRadius: 6, border: 'none', background: '#eff6ff', color: PRIMARY_CONTAINER, cursor: 'pointer', display: 'flex', alignItems: 'center', justifyContent: 'center' }}
                    >
                      <Edit2 style={{ width: 14, height: 14 }} />
                    </button>
                    <button
                      onClick={() => setDeleteId(q.question_id)}
                      style={{ width: 30, height: 30, borderRadius: 6, border: 'none', background: '#fef2f2', color: ERROR, cursor: 'pointer', display: 'flex', alignItems: 'center', justifyContent: 'center' }}
                    >
                      <Trash2 style={{ width: 14, height: 14 }} />
                    </button>
                  </div>
                </div>
              );
            })
          )}
        </div>
      )}

      {/* ── Add/Edit Modal ── */}
      {showModal && (
        <div style={{ position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.4)', zIndex: 1000, display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 20 }}>
          <div style={{ background: SURFACE, borderRadius: 16, width: '100%', maxWidth: 680, maxHeight: '90vh', overflowY: 'auto', boxShadow: '0 20px 60px rgba(0,0,0,0.2)' }}>
            {/* Modal Header */}
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '20px 24px', borderBottom: `1px solid ${BORDER}` }}>
              <h3 style={{ fontSize: 18, fontWeight: 700, color: PRIMARY_CONTAINER, fontFamily: 'Lexend, sans-serif', margin: 0 }}>
                {editingQuestion ? 'Edit Question' : 'Add Revision Question'}
              </h3>
              <button onClick={() => setShowModal(false)} style={{ background: 'none', border: 'none', cursor: 'pointer', color: TEXT_MUTED }}>
                <X style={{ width: 20, height: 20 }} />
              </button>
            </div>

            <div style={{ padding: '20px 24px', display: 'flex', flexDirection: 'column', gap: 16 }}>

              {/* Error */}
              {error && (
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 14px', background: '#fef2f2', border: `1px solid #fecaca`, borderRadius: 8, color: ERROR, fontSize: 13 }}>
                  <AlertCircle style={{ width: 16, height: 16, flexShrink: 0 }} />
                  {error}
                </div>
              )}

              {/* Topic selector */}
              <div>
                <label style={{ display: 'block', fontSize: 12, fontWeight: 600, color: TEXT_MUTED, marginBottom: 4, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Topic *</label>
                <select
                  style={inp()}
                  value={form.topic || ''}
                  onChange={e => setForm(f => ({ ...f, topic: Number(e.target.value) }))}
                >
                  <option value="">— Select Topic —</option>
                  {topics.map(t => <option key={t.topic_id} value={t.topic_id}>{t.topic_name}</option>)}
                </select>
              </div>

              {/* Question text */}
              <div>
                <label style={{ display: 'block', fontSize: 12, fontWeight: 600, color: TEXT_MUTED, marginBottom: 4, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Question *</label>
                <textarea
                  style={{ ...inp(), resize: 'vertical', lineHeight: 1.6 }}
                  rows={3}
                  placeholder="Enter the question text…"
                  value={form.question_text}
                  onChange={e => setForm(f => ({ ...f, question_text: e.target.value }))}
                  onFocus={e => { e.currentTarget.style.borderColor = PRIMARY_CONTAINER; e.currentTarget.style.boxShadow = '0 0 0 3px rgba(30,59,138,0.1)'; }}
                  onBlur={e => { e.currentTarget.style.borderColor = BORDER; e.currentTarget.style.boxShadow = 'none'; }}
                />
              </div>

              {/* Options 2×2 grid */}
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                {(['option_a', 'option_b', 'option_c', 'option_d'] as const).map((key, idx) => {
                  const label = ['Option A', 'Option B', 'Option C', 'Option D'][idx];
                  const letter = ['A', 'B', 'C', 'D'][idx];
                  const isCorrect = form.correct_answer === letter;
                  return (
                    <div key={key} style={{ position: 'relative' }}>
                      <label style={{ display: 'block', fontSize: 12, fontWeight: 600, color: isCorrect ? SUCCESS : TEXT_MUTED, marginBottom: 4, textTransform: 'uppercase', letterSpacing: '0.05em' }}>
                        {label} {isCorrect && '✓ Correct'}
                      </label>
                      <input
                        style={inp({ borderColor: isCorrect ? '#86efac' : BORDER, background: isCorrect ? '#f0fdf4' : SURFACE })}
                        placeholder={`Enter option ${letter}`}
                        value={form[key]}
                        onChange={e => setForm(f => ({ ...f, [key]: e.target.value }))}
                        onFocus={e => { e.currentTarget.style.borderColor = isCorrect ? '#4ade80' : PRIMARY_CONTAINER; e.currentTarget.style.boxShadow = '0 0 0 3px rgba(30,59,138,0.1)'; }}
                        onBlur={e => { e.currentTarget.style.borderColor = isCorrect ? '#86efac' : BORDER; e.currentTarget.style.boxShadow = 'none'; }}
                      />
                    </div>
                  );
                })}
              </div>

              {/* Correct Answer + Difficulty row */}
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                <div>
                  <label style={{ display: 'block', fontSize: 12, fontWeight: 600, color: TEXT_MUTED, marginBottom: 4, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Correct Answer *</label>
                  <div style={{ display: 'flex', gap: 8 }}>
                    {CORRECT_OPTIONS.map(opt => (
                      <button
                        key={opt}
                        onClick={() => setForm(f => ({ ...f, correct_answer: opt }))}
                        style={{
                          flex: 1, padding: '8px 0', border: `2px solid ${form.correct_answer === opt ? SUCCESS : BORDER}`,
                          borderRadius: 8, background: form.correct_answer === opt ? '#f0fdf4' : SURFACE,
                          color: form.correct_answer === opt ? SUCCESS : TEXT_MUTED,
                          fontWeight: 700, fontSize: 14, cursor: 'pointer', transition: 'all 0.1s',
                        }}
                      >
                        {opt}
                      </button>
                    ))}
                  </div>
                </div>
                <div>
                  <label style={{ display: 'block', fontSize: 12, fontWeight: 600, color: TEXT_MUTED, marginBottom: 4, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Difficulty *</label>
                  <div style={{ display: 'flex', gap: 8 }}>
                    {(['easy', 'medium', 'hard'] as const).map(d => {
                      const dc = DIFFICULTY_COLORS[d];
                      const active = form.difficulty === d;
                      return (
                        <button
                          key={d}
                          onClick={() => setForm(f => ({ ...f, difficulty: d }))}
                          style={{
                            flex: 1, padding: '8px 0',
                            border: `2px solid ${active ? dc.color : BORDER}`,
                            borderRadius: 8,
                            background: active ? dc.bg : SURFACE,
                            color: active ? dc.color : TEXT_MUTED,
                            fontWeight: 700, fontSize: 12, cursor: 'pointer',
                            textTransform: 'capitalize', transition: 'all 0.1s',
                          }}
                        >
                          {d}
                        </button>
                      );
                    })}
                  </div>
                </div>
              </div>

              {/* Explanation */}
              <div>
                <label style={{ display: 'block', fontSize: 12, fontWeight: 600, color: TEXT_MUTED, marginBottom: 4, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Explanation (optional)</label>
                <textarea
                  style={{ ...inp(), resize: 'vertical', lineHeight: 1.6 }}
                  rows={2}
                  placeholder="Explain why the correct answer is right…"
                  value={form.explanation}
                  onChange={e => setForm(f => ({ ...f, explanation: e.target.value }))}
                  onFocus={e => { e.currentTarget.style.borderColor = PRIMARY_CONTAINER; e.currentTarget.style.boxShadow = '0 0 0 3px rgba(30,59,138,0.1)'; }}
                  onBlur={e => { e.currentTarget.style.borderColor = BORDER; e.currentTarget.style.boxShadow = 'none'; }}
                />
              </div>

              {/* Is Active */}
              <label style={{ display: 'flex', alignItems: 'center', gap: 10, cursor: 'pointer', userSelect: 'none' }}>
                <div
                  onClick={() => setForm(f => ({ ...f, is_active: !f.is_active }))}
                  style={{
                    width: 40, height: 22, borderRadius: 11,
                    background: form.is_active ? SUCCESS : '#cbd5e1',
                    position: 'relative', transition: 'background 0.2s', cursor: 'pointer',
                  }}
                >
                  <div style={{
                    position: 'absolute', top: 3, left: form.is_active ? 20 : 3,
                    width: 16, height: 16, borderRadius: '50%', background: '#fff',
                    transition: 'left 0.2s', boxShadow: '0 1px 3px rgba(0,0,0,0.2)',
                  }} />
                </div>
                <span style={{ fontSize: 13, fontWeight: 500, color: TEXT_MAIN }}>Active (visible to students)</span>
              </label>
            </div>

            {/* Modal Footer */}
            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 12, padding: '16px 24px', borderTop: `1px solid ${BORDER}` }}>
              <button
                onClick={() => setShowModal(false)}
                style={{ padding: '9px 20px', border: `1px solid ${BORDER}`, background: 'transparent', borderRadius: 8, fontSize: 14, fontWeight: 500, color: TEXT_MUTED, cursor: 'pointer' }}
              >
                Cancel
              </button>
              <button
                onClick={handleSave}
                disabled={saving}
                style={{
                  display: 'flex', alignItems: 'center', gap: 8,
                  padding: '9px 24px', background: PRIMARY_CONTAINER, color: '#fff',
                  border: 'none', borderRadius: 8, fontSize: 14, fontWeight: 600,
                  cursor: saving ? 'not-allowed' : 'pointer', opacity: saving ? 0.7 : 1,
                }}
              >
                <Save style={{ width: 15, height: 15 }} />
                {saving ? 'Saving…' : (editingQuestion ? 'Update Question' : 'Save Question')}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* ── Delete Confirm Modal ── */}
      {deleteId !== null && (
        <div style={{ position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.4)', zIndex: 1000, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <div style={{ background: SURFACE, borderRadius: 12, padding: 28, width: 360, boxShadow: '0 20px 50px rgba(0,0,0,0.2)' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 16 }}>
              <div style={{ width: 40, height: 40, borderRadius: '50%', background: '#fef2f2', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <AlertCircle style={{ width: 20, height: 20, color: ERROR }} />
              </div>
              <div>
                <h4 style={{ margin: 0, fontSize: 16, fontWeight: 700, color: TEXT_MAIN }}>Delete Question?</h4>
                <p style={{ margin: 0, fontSize: 12, color: TEXT_MUTED }}>This action cannot be undone.</p>
              </div>
            </div>
            <div style={{ display: 'flex', gap: 10, justifyContent: 'flex-end' }}>
              <button onClick={() => setDeleteId(null)} style={{ padding: '8px 18px', border: `1px solid ${BORDER}`, background: 'transparent', borderRadius: 8, fontSize: 13, cursor: 'pointer' }}>Cancel</button>
              <button onClick={handleDelete} style={{ padding: '8px 18px', background: ERROR, color: '#fff', border: 'none', borderRadius: 8, fontSize: 13, fontWeight: 600, cursor: 'pointer' }}>Delete</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
