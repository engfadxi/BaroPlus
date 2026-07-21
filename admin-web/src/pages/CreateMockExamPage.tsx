import React, { useState, useEffect } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import {
  ChevronRight, Plus, Trash2, CheckCircle2, Circle,
  Save, Send, Info, ListChecks, Settings2, Calendar, BookOpen
} from 'lucide-react';
import { createExam, getSubjects, getExam, updateExam } from '../services/adminApi';

// ── Constants ──────────────────────────────────────────────────────────────────
const PRIMARY = '#00246f';
const PRIMARY_LIGHT = '#dce1ff';
const SURFACE = '#ffffff';
const BG = '#F8FAFC';
const BORDER = '#c5c6d3';
const BORDER_FOCUS = '#1e3b8a';
const TEXT_MAIN = '#1a1b21';
const TEXT_MUTED = '#444651';
const TEXT_LABEL = '#444651';

// ── Types ──────────────────────────────────────────────────────────────────────
interface Choice { text: string; is_correct: boolean; }
interface Question { text: string; explanation: string; choices: Choice[]; }

const emptyQuestion = (): Question => ({
  text: '',
  explanation: '',
  choices: [
    { text: '', is_correct: false },
    { text: '', is_correct: false },
    { text: '', is_correct: false },
    { text: '', is_correct: false },
  ],
});

const OPTION_LABELS = ['A', 'B', 'C', 'D'];

// ── Input Style ───────────────────────────────────────────────────────────────
const inp: React.CSSProperties = {
  width: '100%', padding: '10px 16px', borderRadius: 8,
  border: `1px solid ${BORDER}`, fontSize: 14, fontFamily: 'Inter, sans-serif',
  color: TEXT_MAIN, outline: 'none', background: SURFACE, boxSizing: 'border-box',
};

// ── Section Card ──────────────────────────────────────────────────────────────
const SectionCard = ({ children, style }: { children: React.ReactNode; style?: React.CSSProperties }) => (
  <div style={{
    background: SURFACE, border: `1px solid ${BORDER}`,
    borderRadius: 12, padding: 32, ...style
  }}>
    {children}
  </div>
);

const SectionHeader = ({ icon: Icon, iconBg, title }: { icon: React.ElementType; iconBg: string; title: string }) => (
  <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 24 }}>
    <div style={{ width: 32, height: 32, borderRadius: 6, background: iconBg, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
      <Icon style={{ width: 18, height: 18, color: PRIMARY }} />
    </div>
    <h3 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>{title}</h3>
  </div>
);

// ── Main Component ────────────────────────────────────────────────────────────
export const CreateMockExamPage = () => {
  const navigate = useNavigate();
  const { id } = useParams();
  const isEdit = !!id;
  const [subjects, setSubjects] = useState<any[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState(false);

  // Form state
  const [title, setTitle] = useState('');
  const [subjectId, setSubjectId] = useState('');
  const [gradeLevel, setGradeLevel] = useState('');
  const [year, setYear] = useState(new Date().getFullYear().toString());
  const [duration, setDuration] = useState('60');
  const [totalMarks, setTotalMarks] = useState('100');
  const [passingScore, setPassingScore] = useState('40');
  const [examDate, setExamDate] = useState('');
  const [startTime, setStartTime] = useState('');
  const [expiryDate, setExpiryDate] = useState('');

  // Questions
  const [questions, setQuestions] = useState<Question[]>([]);
  const [currentQ, setCurrentQ] = useState<Question>(emptyQuestion());
  const [showQForm, setShowQForm] = useState(true);

  // Load subjects from backend
  useEffect(() => {
    getSubjects({ page_size: 100 })
      .then(r => setSubjects(r.data.results || []))
      .catch(() => {});
  }, []);

  // Load existing exam if in edit mode
  useEffect(() => {
    if (isEdit && id) {
      setLoading(true);
      getExam(Number(id)).then(res => {
        const d = res.data;
        setTitle(d.title || '');
        setSubjectId(d.subject?.toString() || '');
        // gradeLevel logic not fully mapped, skipped
        setYear(d.year?.toString() || new Date().getFullYear().toString());
        setDuration(d.duration_minutes?.toString() || '60');
        setPassingScore(d.pass_percentage?.toString() || '40');
        if (d.start_date) {
          const dateObj = new Date(d.start_date);
          setExamDate(dateObj.toISOString().split('T')[0]);
          setStartTime(dateObj.toISOString().split('T')[1].substring(0,5));
        }
        if (d.end_date) {
          setExpiryDate(new Date(d.end_date).toISOString().split('T')[0]);
        }
        
        if (d.questions && Array.isArray(d.questions)) {
          const mappedQ = d.questions.map((q: any) => ({
            text: q.text,
            explanation: q.explanation || '',
            choices: (q.choices || []).concat(Array(Math.max(0, 4 - (q.choices?.length || 0))).fill({ text: '', is_correct: false })).slice(0, 4)
          }));
          setQuestions(mappedQ);
        }
      }).catch(e => {
        setError('Failed to load exam details.');
      }).finally(() => {
        setLoading(false);
      });
    }
  }, [id, isEdit]);

  // ── Question helpers ────────────────────────────────────────────────────────
  const handleChoiceText = (i: number, val: string) => {
    const c = [...currentQ.choices];
    c[i] = { ...c[i], text: val };
    setCurrentQ({ ...currentQ, choices: c });
  };

  const handleCorrectChoice = (i: number) => {
    const c = currentQ.choices.map((ch, idx) => ({ ...ch, is_correct: idx === i }));
    setCurrentQ({ ...currentQ, choices: c });
  };

  const addQuestion = () => {
    if (!currentQ.text.trim()) { setError('Question text is required.'); return; }
    if (currentQ.choices.filter(c => c.text.trim()).length < 2) { setError('Add at least 2 options.'); return; }
    if (!currentQ.choices.some(c => c.is_correct)) { setError('Select the correct answer.'); return; }
    setError(null);
    setQuestions([...questions, currentQ]);
    setCurrentQ(emptyQuestion());
  };

  const removeQuestion = (idx: number) => {
    setQuestions(questions.filter((_, i) => i !== idx));
  };

  // ── Submit ──────────────────────────────────────────────────────────────────
  const handleSubmit = async (publish: boolean) => {
    if (!title.trim()) { setError('Exam title is required.'); return; }
    if (!subjectId) { setError('Please select a subject.'); return; }
    if (!duration) { setError('Duration is required.'); return; }

    setLoading(true);
    setError(null);
    try {
      const startDatetime = examDate && startTime ? `${examDate}T${startTime}:00` : undefined;
      const endDatetime = expiryDate ? `${expiryDate}T23:59:59` : undefined;

      const payload = {
        title,
        exam_type: 'past_exam',
        year: Number(year),
        subject: Number(subjectId),
        duration_minutes: Number(duration),
        pass_percentage: Number(passingScore),
        is_published: publish,
        start_date: startDatetime || null,
        end_date: endDatetime || null,
        questions: questions.map(q => ({
          text: q.text,
          explanation: q.explanation,
          choices: q.choices.filter(c => c.text.trim()),
        })),
      };

      if (isEdit && id) {
        await updateExam(Number(id), payload);
      } else {
        await createExam(payload);
      }
      setSuccess(true);
      setTimeout(() => navigate('/mock-exams'), 1500);
    } catch (e: any) {
      const d = e?.response?.data;
      if (d && typeof d === 'object') {
        const key = Object.keys(d)[0];
        setError(key ? `${key}: ${d[key]}` : `Failed to ${isEdit ? 'update' : 'create'} exam.`);
      } else {
        setError(`Failed to ${isEdit ? 'update' : 'create'} exam. Please try again.`);
      }
    } finally {
      setLoading(false);
    }
  };

  const estimatedLoad = questions.length === 0 ? 'Low' : questions.length < 10 ? 'Medium' : 'High';

  // ── Render ──────────────────────────────────────────────────────────────────
  return (
    <div style={{ maxWidth: 1440, margin: '0 auto', fontFamily: 'Inter, sans-serif' }}>

      {/* ── Header ── */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-end', flexWrap: 'wrap', gap: 16, marginBottom: 32 }}>
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontSize: 13, color: TEXT_MUTED, marginBottom: 8 }}>
            <span style={{ cursor: 'pointer', color: TEXT_MUTED }} onClick={() => navigate('/mock-exams')}>Mock Exams</span>
            <ChevronRight style={{ width: 14, height: 14 }} />
            <span style={{ color: PRIMARY, fontWeight: 500 }}>{isEdit ? 'Edit Past Exam' : 'Create Past Exam'}</span>
          </div>
          <h1 style={{ fontSize: 24, fontWeight: 700, color: TEXT_MAIN, margin: '0 0 4px', fontFamily: 'Lexend, sans-serif', letterSpacing: '-0.01em' }}>
            {isEdit ? 'Edit Past Exam' : 'Create New Past Exam'}
          </h1>
          <p style={{ fontSize: 14, color: TEXT_MUTED, margin: 0 }}>
            Design a comprehensive assessment with custom questions and strict scheduling.
          </p>
        </div>
        <div style={{ display: 'flex', gap: 12 }}>
          <button onClick={() => handleSubmit(false)} disabled={loading} style={{ padding: '10px 24px', borderRadius: 8, border: `1px solid ${BORDER}`, background: SURFACE, color: PRIMARY, fontSize: 14, fontWeight: 500, cursor: 'pointer', fontFamily: 'Inter, sans-serif' }}>
            <Save style={{ width: 15, height: 15, display: 'inline', marginRight: 6 }} />
            Save as Draft
          </button>
          <button onClick={() => handleSubmit(true)} disabled={loading} style={{ padding: '10px 24px', borderRadius: 8, border: 'none', background: PRIMARY, color: '#fff', fontSize: 14, fontWeight: 600, cursor: 'pointer', fontFamily: 'Inter, sans-serif', boxShadow: '0 2px 8px rgba(0,36,111,0.25)', opacity: loading ? 0.7 : 1 }}>
            <Send style={{ width: 15, height: 15, display: 'inline', marginRight: 6 }} />
            {loading ? 'Saving...' : (isEdit ? 'Update Exam' : 'Publish Exam')}
          </button>
        </div>
      </div>

      {/* Success */}
      {success && (
        <div style={{ padding: 16, background: '#F0FDF4', border: '1px solid #86EFAC', borderRadius: 10, marginBottom: 24, fontSize: 14, color: '#166534', fontWeight: 600, display: 'flex', alignItems: 'center', gap: 8 }}>
          <CheckCircle2 style={{ width: 18, height: 18 }} /> Exam {isEdit ? 'updated' : 'created'} successfully! Redirecting...
        </div>
      )}

      {/* Error */}
      {error && (
        <div style={{ padding: 16, background: '#FEF2F2', border: '1px solid #FCA5A5', borderRadius: 10, marginBottom: 24, fontSize: 14, color: '#B91C1C', fontWeight: 500 }}>
          {error}
        </div>
      )}

      {/* ── Grid ── */}
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 360px', gap: 24, alignItems: 'start' }}>

        {/* LEFT COLUMN */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>

          {/* Exam Basics */}
          <SectionCard>
            <SectionHeader icon={Info} iconBg={PRIMARY_LIGHT} title="Exam Basics" />
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 20 }}>
              <div style={{ gridColumn: 'span 2' }}>
                <label style={{ display: 'block', fontSize: 14, fontWeight: 500, color: TEXT_LABEL, marginBottom: 6 }}>Exam Title</label>
                <input value={title} onChange={e => setTitle(e.target.value)} style={inp} placeholder="e.g., Physics Mid-term: Advanced Mechanics" />
              </div>
              <div>
                <label style={{ display: 'block', fontSize: 14, fontWeight: 500, color: TEXT_LABEL, marginBottom: 6 }}>Subject</label>
                <select value={subjectId} onChange={e => setSubjectId(e.target.value)} style={{ ...inp, cursor: 'pointer' }}>
                  <option value="">Select Subject</option>
                  {subjects.map(s => <option key={s.id} value={s.id}>{s.name}</option>)}
                </select>
              </div>
              <div>
                <label style={{ display: 'block', fontSize: 14, fontWeight: 500, color: TEXT_LABEL, marginBottom: 6 }}>Grade Level</label>
                <select value={gradeLevel} onChange={e => setGradeLevel(e.target.value)} style={{ ...inp, cursor: 'pointer' }}>
                  <option value="">Select Level</option>
                  <option value="grade_10">Grade 10</option>
                  <option value="grade_11">Grade 11</option>
                  <option value="grade_12">Grade 12</option>
                  <option value="undergraduate">Undergraduate</option>
                </select>
              </div>
              <div>
                <label style={{ display: 'block', fontSize: 14, fontWeight: 500, color: TEXT_LABEL, marginBottom: 6 }}>Year (Optional)</label>
                <input type="number" value={year} onChange={e => setYear(e.target.value)} style={inp} placeholder="e.g. 2023" />
              </div>
            </div>
          </SectionCard>

          {/* Question Management */}
          <SectionCard>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 24 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                <div style={{ width: 32, height: 32, borderRadius: 6, background: PRIMARY_LIGHT, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <ListChecks style={{ width: 18, height: 18, color: PRIMARY }} />
                </div>
                <h3 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Question Management</h3>
              </div>
              <span style={{ fontSize: 13, color: TEXT_MUTED }}>{questions.length} Question{questions.length !== 1 ? 's' : ''} added</span>
            </div>

            {/* Added Questions List */}
            {questions.length === 0 ? (
              <div style={{ background: BG, border: `1.5px dashed ${BORDER}`, borderRadius: 10, padding: '32px 24px', textAlign: 'center', marginBottom: 24 }}>
                <BookOpen style={{ width: 36, height: 36, color: BORDER, margin: '0 auto 8px' }} />
                <p style={{ fontSize: 14, color: TEXT_MUTED, margin: 0 }}>No questions added yet. Start by creating your first question below.</p>
              </div>
            ) : (
              <div style={{ display: 'flex', flexDirection: 'column', gap: 12, marginBottom: 24 }}>
                {questions.map((q, i) => (
                  <div key={i} style={{ background: BG, border: `1px solid ${BORDER}`, borderRadius: 10, padding: '16px 20px', display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 12 }}>
                    <div style={{ flex: 1 }}>
                      <div style={{ fontSize: 12, fontWeight: 700, color: PRIMARY, letterSpacing: '0.05em', marginBottom: 4 }}>Q{i + 1}</div>
                      <p style={{ fontSize: 14, color: TEXT_MAIN, margin: '0 0 8px', fontWeight: 500 }}>{q.text}</p>
                      <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
                        {q.choices.filter(c => c.text).map((c, ci) => (
                          <span key={ci} style={{ fontSize: 12, padding: '2px 10px', borderRadius: 100, background: c.is_correct ? '#D1FAE5' : '#F1F5F9', color: c.is_correct ? '#065F46' : TEXT_MUTED, fontWeight: c.is_correct ? 700 : 400 }}>
                            {OPTION_LABELS[ci]}. {c.text}
                          </span>
                        ))}
                      </div>
                    </div>
                    <button onClick={() => removeQuestion(i)} style={{ background: 'none', border: 'none', cursor: 'pointer', color: '#EF4444', padding: 4 }}>
                      <Trash2 style={{ width: 16, height: 16 }} />
                    </button>
                  </div>
                ))}
              </div>
            )}

            {/* New Question Form */}
            <div style={{ border: `1px solid ${BORDER}`, borderRadius: 12, padding: 24, background: SURFACE }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 16 }}>
                <div style={{ width: 8, height: 8, borderRadius: '50%', background: PRIMARY }} />
                <span style={{ fontSize: 14, fontWeight: 700, color: TEXT_MAIN }}>New Question</span>
              </div>

              <div style={{ marginBottom: 16 }}>
                <label style={{ display: 'block', fontSize: 14, fontWeight: 500, color: TEXT_LABEL, marginBottom: 6 }}>Question Text</label>
                <textarea
                  value={currentQ.text}
                  onChange={e => setCurrentQ({ ...currentQ, text: e.target.value })}
                  rows={3}
                  style={{ ...inp, resize: 'vertical' }}
                  placeholder="Enter the question text here..."
                />
              </div>

              {/* Options Grid */}
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16, marginBottom: 16 }}>
                {currentQ.choices.map((choice, i) => (
                  <div key={i} style={{ border: `1px solid ${choice.is_correct ? BORDER_FOCUS : BORDER}`, borderRadius: 10, padding: 16, background: choice.is_correct ? '#EFF6FF' : BG, transition: 'all 0.15s' }}>
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 8 }}>
                      <label style={{ fontSize: 13, fontWeight: 500, color: TEXT_LABEL }}>Option {OPTION_LABELS[i]}</label>
                      <button onClick={() => handleCorrectChoice(i)} style={{ background: 'none', border: 'none', cursor: 'pointer', display: 'flex', alignItems: 'center', padding: 0 }}>
                        {choice.is_correct
                          ? <CheckCircle2 style={{ width: 20, height: 20, color: PRIMARY }} />
                          : <Circle style={{ width: 20, height: 20, color: BORDER }} />
                        }
                      </button>
                    </div>
                    <input
                      value={choice.text}
                      onChange={e => handleChoiceText(i, e.target.value)}
                      style={{ ...inp, background: SURFACE }}
                      placeholder={`Enter option ${OPTION_LABELS[i]}...`}
                    />
                  </div>
                ))}
              </div>

              <div style={{ marginBottom: 16 }}>
                <label style={{ display: 'block', fontSize: 14, fontWeight: 500, color: TEXT_LABEL, marginBottom: 6 }}>Explanation (Visible after submission)</label>
                <textarea
                  value={currentQ.explanation}
                  onChange={e => setCurrentQ({ ...currentQ, explanation: e.target.value })}
                  rows={2}
                  style={{ ...inp, resize: 'vertical' }}
                  placeholder="Provide context or a breakdown of the solution..."
                />
              </div>

              <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 10 }}>
                <button onClick={() => setCurrentQ(emptyQuestion())} style={{ padding: '8px 16px', borderRadius: 8, border: 'none', background: 'none', color: PRIMARY, fontSize: 14, fontWeight: 500, cursor: 'pointer' }}>
                  Cancel
                </button>
                <button onClick={addQuestion} style={{ display: 'flex', alignItems: 'center', gap: 6, padding: '8px 20px', borderRadius: 8, border: 'none', background: PRIMARY, color: '#fff', fontSize: 14, fontWeight: 600, cursor: 'pointer', fontFamily: 'Inter, sans-serif' }}>
                  <Plus style={{ width: 16, height: 16 }} /> Add Question
                </button>
              </div>
            </div>
          </SectionCard>
        </div>

        {/* RIGHT COLUMN */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: 24, position: 'sticky', top: 24 }}>

          {/* Configuration */}
          <SectionCard style={{ padding: 24 }}>
            <SectionHeader icon={Settings2} iconBg={PRIMARY_LIGHT} title="Configuration" />
            <div style={{ display: 'flex', flexDirection: 'column', gap: 18 }}>
              {[
                { label: 'Duration (Minutes)', value: duration, set: setDuration, ph: '60' },
                { label: 'Total Marks', value: totalMarks, set: setTotalMarks, ph: '100' },
                { label: 'Passing Score (%)', value: passingScore, set: setPassingScore, ph: '40' },
              ].map(f => (
                <div key={f.label}>
                  <label style={{ display: 'block', fontSize: 14, fontWeight: 500, color: TEXT_LABEL, marginBottom: 6 }}>{f.label}</label>
                  <input type="number" value={f.value} onChange={e => f.set(e.target.value)} style={inp} placeholder={f.ph} />
                </div>
              ))}
            </div>
          </SectionCard>

          {/* Scheduling */}
          <SectionCard style={{ padding: 24 }}>
            <SectionHeader icon={Calendar} iconBg={PRIMARY_LIGHT} title="Scheduling" />
            <div style={{ display: 'flex', flexDirection: 'column', gap: 18 }}>
              <div>
                <label style={{ display: 'block', fontSize: 14, fontWeight: 500, color: TEXT_LABEL, marginBottom: 6 }}>Exam Date</label>
                <input type="date" value={examDate} onChange={e => setExamDate(e.target.value)} style={inp} />
              </div>
              <div>
                <label style={{ display: 'block', fontSize: 14, fontWeight: 500, color: TEXT_LABEL, marginBottom: 6 }}>Start Time</label>
                <input type="time" value={startTime} onChange={e => setStartTime(e.target.value)} style={inp} />
              </div>
              <div>
                <label style={{ display: 'block', fontSize: 14, fontWeight: 500, color: TEXT_LABEL, marginBottom: 6 }}>Expiry Date</label>
                <input type="date" value={expiryDate} onChange={e => setExpiryDate(e.target.value)} style={inp} />
                <p style={{ fontSize: 11, color: TEXT_MUTED, marginTop: 4, fontStyle: 'italic' }}>Exam will be locked for new participants after this date.</p>
              </div>
            </div>
          </SectionCard>

          {/* Publish Summary Card */}
          <div style={{ background: PRIMARY, borderRadius: 12, padding: 24, position: 'relative', overflow: 'hidden', boxShadow: '0 4px 16px rgba(0,36,111,0.25)' }}>
            <div style={{ position: 'relative', zIndex: 1 }}>
              <h4 style={{ fontSize: 18, fontWeight: 700, color: '#fff', margin: '0 0 8px', fontFamily: 'Lexend, sans-serif' }}>{isEdit ? 'Ready to Update?' : 'Ready to Publish?'}</h4>
              <p style={{ fontSize: 13, color: 'rgba(255,255,255,0.75)', lineHeight: 1.6, marginBottom: 20 }}>
                Ensure all questions are reviewed. {isEdit ? 'Updated exams are modified immediately.' : 'Published exams appear immediately in student portals.'}
              </p>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 10, marginBottom: 20 }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 13, color: 'rgba(255,255,255,0.85)' }}>
                  <span>Total Questions:</span>
                  <span style={{ fontWeight: 700 }}>{questions.length}</span>
                </div>
                <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 13, color: 'rgba(255,255,255,0.85)' }}>
                  <span>Estimated Load:</span>
                  <span style={{ fontWeight: 700 }}>{estimatedLoad}</span>
                </div>
                <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 13, color: 'rgba(255,255,255,0.85)' }}>
                  <span>Status:</span>
                  <span style={{ fontWeight: 700 }}>Draft</span>
                </div>
              </div>
              <button onClick={() => handleSubmit(true)} disabled={loading} style={{ width: '100%', padding: '12px', borderRadius: 8, border: 'none', background: '#fff', color: PRIMARY, fontSize: 14, fontWeight: 700, cursor: 'pointer', fontFamily: 'Inter, sans-serif' }}>
                {isEdit ? 'Finalize & Update' : 'Finalize & Publish'}
              </button>
            </div>
            <div style={{ position: 'absolute', right: -40, bottom: -40, width: 160, height: 160, background: 'rgba(255,255,255,0.05)', borderRadius: '50%', filter: 'blur(32px)' }} />
          </div>

        </div>
      </div>
    </div>
  );
};

export default CreateMockExamPage;
