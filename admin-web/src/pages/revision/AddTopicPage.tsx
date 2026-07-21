import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { ChevronRight, Save, Info, PlusCircle, Trash2, Library, BookOpen, Upload, HelpCircle, CheckCircle } from 'lucide-react';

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

import { getRevisionSubjects, createRevisionTopic } from '../../services/adminApi';

export const AddTopicPage = () => {
  const navigate = useNavigate();

  // Topic Information
  const [subjects, setSubjects] = useState<any[]>([]);
  const [selectedSubject, setSelectedSubject] = useState('');
  const [topicName, setTopicName] = useState('');
  const [description, setDescription] = useState('');
  const [status, setStatus] = useState('Draft');

  useEffect(() => {
    getRevisionSubjects().then(res => {
      const data = res.data.results || [];
      setSubjects(data);
      if (data.length > 0) {
        setSelectedSubject(data[0].subject_id.toString());
      }
    }).catch(console.error);
  }, []);

  // Materials
  const [materials, setMaterials] = useState([
    { id: Date.now(), title: '', pdf_file: '', video_url: '' }
  ]);

  // Questions
  const [questions, setQuestions] = useState([
    { id: Date.now(), question_text: '', option_a: '', option_b: '', option_c: '', option_d: '', correct_answer: 'A', difficulty: 'Easy', year: '2024' }
  ]);

  const [isSaving, setIsSaving] = useState(false);

  const handleAddMaterial = () => setMaterials(prev => [...prev, { id: Date.now(), title: '', pdf_file: '', video_url: '' }]);
  const handleRemoveMaterial = (id: number) => {
    if (materials.length > 1) setMaterials(prev => prev.filter(m => m.id !== id));
    else alert('At least one material entry is required.');
  };
  const handleMaterialChange = (id: number, field: string, value: string) => {
    setMaterials(prev => prev.map(m => m.id === id ? { ...m, [field]: value } : m));
  };

  const handleAddQuestion = () => setQuestions(prev => [...prev, { id: Date.now(), question_text: '', option_a: '', option_b: '', option_c: '', option_d: '', correct_answer: 'A', difficulty: 'Easy', year: '2024' }]);
  const handleRemoveQuestion = (id: number) => {
    if (questions.length > 1) setQuestions(prev => prev.filter(q => q.id !== id));
    else alert('At least one question entry is required.');
  };
  const handleQuestionChange = (id: number, field: string, value: string) => {
    setQuestions(prev => prev.map(q => q.id === id ? { ...q, [field]: value } : q));
  };

  const handleSave = async () => {
    if (!topicName.trim() || !selectedSubject) {
      alert('Subject and Topic name are required');
      return;
    }
    setIsSaving(true);
    try {
      const payload = {
        subject: parseInt(selectedSubject),
        topic_name: topicName,
        description,
        materials_data: materials.filter(m => m.title.trim() !== '').map(m => ({
          title: m.title,
          video_url: m.video_url
        })),
        questions_data: questions.filter(q => q.question_text.trim() !== '').map(q => ({
          question_text: q.question_text,
          option_a: q.option_a,
          option_b: q.option_b,
          option_c: q.option_c,
          option_d: q.option_d,
          correct_answer: q.correct_answer,
          difficulty: q.difficulty,
          year: q.year ? parseInt(q.year) : null
        }))
      };
      
      await createRevisionTopic(payload);
      navigate('/revision');
    } catch (err) {
      console.error(err);
      alert('Failed to save topic. Please try again.');
    } finally {
      setIsSaving(false);
    }
  };

  const today = new Date().toISOString().split('T')[0];

  // ── styles ──
  const inputStyle: React.CSSProperties = {
    width: '100%', padding: '10px 14px',
    background: SURFACE, border: `1px solid ${BORDER}`,
    borderRadius: 8, fontSize: 14, color: TEXT_MAIN,
    outline: 'none', transition: 'border-color 0.2s, box-shadow 0.2s',
    fontFamily: 'Inter, sans-serif',
  };

  const labelStyle: React.CSSProperties = {
    display: 'block', fontSize: 14, fontWeight: 500,
    color: TEXT_MUTED, marginBottom: 8,
  };

  const tinyLabelStyle: React.CSSProperties = {
    display: 'block', fontSize: 11, fontWeight: 700,
    color: '#757682', marginBottom: 4, textTransform: 'uppercase',
  };

  const cardStyle: React.CSSProperties = {
    background: SURFACE, border: `1px solid ${BORDER}`,
    borderRadius: 12, padding: 24,
    boxShadow: '0 1px 4px rgba(0,0,0,0.06)',
  };

  return (
    <div style={{ width: '100%', maxWidth: 1440, margin: '0 auto', fontFamily: 'Inter, sans-serif', color: TEXT_MAIN, display: 'flex', flexDirection: 'column', minHeight: 'calc(100vh - 64px)' }}>
      
      {/* ── Main Content ── */}
      <div style={{ flex: 1, padding: '32px 24px', paddingBottom: 100 }}>
        
        {/* Action Bar (Top) */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: 16, marginBottom: 24 }}>
          <div>
            <nav style={{ display: 'flex', alignItems: 'center', gap: 6, color: TEXT_MUTED, fontSize: 13, marginBottom: 6 }}>
              <span style={{ cursor: 'pointer', fontWeight: 500 }} onClick={() => navigate('/revision')}>Revision Portal</span>
              <span style={{ color: BORDER }}>/</span>
              <span style={{ color: PRIMARY, fontWeight: 700 }}>New Topic</span>
            </nav>
            <h3 style={{ fontSize: 32, fontWeight: 700, color: TEXT_MAIN, fontFamily: 'Lexend, sans-serif', letterSpacing: '-0.02em', margin: 0 }}>
              Topic Configuration
            </h3>
            <p style={{ fontSize: 14, color: TEXT_MUTED, marginTop: 4, margin: 0 }}>
              Fill in the details below to create a new revision module.
            </p>
          </div>
          <div style={{ display: 'flex', gap: 16 }}>
            <button
              onClick={() => navigate('/revision')}
              style={{ padding: '10px 24px', border: `1px solid ${BORDER}`, borderRadius: 8, fontSize: 14, fontWeight: 500, color: PRIMARY, background: SURFACE, cursor: 'pointer' }}
            >
              Cancel
            </button>
            <button
              onClick={handleSave}
              disabled={isSaving}
              style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 24px', background: PRIMARY_CONTAINER, color: '#fff', border: 'none', borderRadius: 8, fontSize: 14, fontWeight: 500, cursor: isSaving ? 'not-allowed' : 'pointer', boxShadow: '0 2px 4px rgba(30,59,138,0.2)' }}
            >
              <Save style={{ width: 18, height: 18 }} />
              {isSaving ? 'Saving...' : 'Save Topic'}
            </button>
          </div>
        </div>

        {/* ── Main Grid ── */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(12, 1fr)', gap: 24, alignItems: 'start' }}>
          
          {/* Left Column: Info & Materials */}
          <div style={{ gridColumn: 'span 8', display: 'flex', flexDirection: 'column', gap: 24 }}>
            
            {/* Topic Information */}
            <section style={cardStyle}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, color: PRIMARY, marginBottom: 24 }}>
                <Info style={{ width: 20, height: 20 }} />
                <h4 style={{ margin: 0, fontSize: 18, fontWeight: 600, fontFamily: 'Lexend, sans-serif' }}>Topic Information</h4>
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 24 }}>
                <div style={{ gridColumn: '1 / -1' }}>
                  <label style={labelStyle}>Subject</label>
                  <select
                    style={inputStyle}
                    value={selectedSubject}
                    onChange={e => setSelectedSubject(e.target.value)}
                  >
                    {subjects.map(s => (
                      <option key={s.subject_id} value={s.subject_id}>{s.subject_name}</option>
                    ))}
                  </select>
                </div>
                <div style={{ gridColumn: '1 / -1' }}>
                  <label style={labelStyle}>Topic Name</label>
                  <input
                    style={inputStyle}
                    placeholder="e.g. Advanced Fluid Dynamics"
                    value={topicName}
                    onChange={e => setTopicName(e.target.value)}
                  />
                </div>
                <div style={{ gridColumn: '1 / -1' }}>
                  <label style={labelStyle}>Description</label>
                  <textarea
                    style={{ ...inputStyle, resize: 'vertical' }}
                    rows={4}
                    placeholder="Brief summary of what this topic covers..."
                    value={description}
                    onChange={e => setDescription(e.target.value)}
                  />
                </div>
                <div>
                  <label style={labelStyle}>Created At</label>
                  <input
                    type="date"
                    style={{ ...inputStyle, background: INPUT_BG_DISABLED, color: TEXT_MUTED }}
                    value={today}
                    disabled
                  />
                </div>
                <div>
                  <label style={labelStyle}>Status</label>
                  <select
                    style={inputStyle}
                    value={status}
                    onChange={e => setStatus(e.target.value)}
                  >
                    <option>Draft</option>
                    <option>Published</option>
                    <option>Archived</option>
                  </select>
                </div>
              </div>
            </section>

            {/* Revision Materials */}
            <section style={cardStyle}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 24 }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, color: PRIMARY }}>
                  <BookOpen style={{ width: 20, height: 20 }} />
                  <h4 style={{ margin: 0, fontSize: 18, fontWeight: 600, fontFamily: 'Lexend, sans-serif' }}>Revision Materials</h4>
                </div>
                <button
                  onClick={handleAddMaterial}
                  style={{ display: 'flex', alignItems: 'center', gap: 4, background: 'none', border: 'none', color: PRIMARY, fontSize: 14, fontWeight: 500, cursor: 'pointer' }}
                >
                  <PlusCircle style={{ width: 18, height: 18 }} />
                  <span style={{ textDecoration: 'underline' }}>Add another Revision Material</span>
                </button>
              </div>

              <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
                {materials.map((mat) => (
                  <div key={mat.id} style={{ padding: 16, border: `1px solid ${BORDER}`, borderRadius: 8, background: '#f4f3fa', display: 'flex', gap: 16, alignItems: 'flex-start', position: 'relative' }}>
                    <div style={{ flex: 1, display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 16 }}>
                      <div>
                        <label style={tinyLabelStyle}>Title</label>
                        <input
                          style={{ ...inputStyle, padding: '8px 12px', fontSize: 13 }}
                          placeholder="Material title"
                          value={mat.title}
                          onChange={e => handleMaterialChange(mat.id, 'title', e.target.value)}
                        />
                      </div>
                      <div>
                        <label style={tinyLabelStyle}>PDF File</label>
                        <div style={{ display: 'flex', gap: 8 }}>
                          <input
                            style={{ ...inputStyle, padding: '8px 12px', fontSize: 13, flex: 1, background: INPUT_BG_DISABLED }}
                            placeholder="Upload or link..."
                            value={mat.pdf_file}
                            disabled
                          />
                          <button style={{ padding: '0 12px', background: '#d0e1fb', color: '#54647a', border: 'none', borderRadius: 6, cursor: 'pointer', display: 'flex', alignItems: 'center' }}>
                            <Upload style={{ width: 18, height: 18 }} />
                          </button>
                        </div>
                      </div>
                      <div>
                        <label style={tinyLabelStyle}>Video URL</label>
                        <input
                          style={{ ...inputStyle, padding: '8px 12px', fontSize: 13 }}
                          placeholder="https://youtube.com/..."
                          type="url"
                          value={mat.video_url}
                          onChange={e => handleMaterialChange(mat.id, 'video_url', e.target.value)}
                        />
                      </div>
                    </div>
                    <button
                      onClick={() => handleRemoveMaterial(mat.id)}
                      style={{ padding: 8, background: 'transparent', color: ERROR, border: 'none', borderRadius: '50%', cursor: 'pointer', marginTop: 18 }}
                    >
                      <Trash2 style={{ width: 18, height: 18 }} />
                    </button>
                  </div>
                ))}
              </div>
            </section>
          </div>

          {/* Right Column: Question Builder */}
          <div style={{ gridColumn: 'span 4', display: 'flex', flexDirection: 'column', gap: 24 }}>
            <section style={{ ...cardStyle, position: 'sticky', top: 20 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, color: PRIMARY, marginBottom: 24 }}>
                <HelpCircle style={{ width: 20, height: 20 }} />
                <h4 style={{ margin: 0, fontSize: 18, fontWeight: 600, fontFamily: 'Lexend, sans-serif' }}>Question Builder</h4>
              </div>

              <div style={{ maxHeight: 'calc(100vh - 350px)', overflowY: 'auto', paddingRight: 8, display: 'flex', flexDirection: 'column', gap: 24 }}>
                {questions.map((q, idx) => (
                  <div key={q.id} style={{ padding: 20, border: `1px solid ${BORDER}`, borderRadius: 12, background: SURFACE, display: 'flex', flexDirection: 'column', gap: 16 }}>
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
                      <span style={{ background: '#dce1ff', color: PRIMARY, padding: '4px 8px', borderRadius: 4, fontSize: 11, fontWeight: 700, textTransform: 'uppercase' }}>
                        Question #{idx + 1}
                      </span>
                      <button
                        onClick={() => handleRemoveQuestion(q.id)}
                        style={{ color: ERROR, background: 'none', border: 'none', cursor: 'pointer' }}
                      >
                        <Trash2 style={{ width: 20, height: 20 }} />
                      </button>
                    </div>

                    <div>
                      <label style={labelStyle}>Question Text</label>
                      <textarea
                        style={{ ...inputStyle, resize: 'vertical' }}
                        rows={2}
                        placeholder="Enter question..."
                        value={q.question_text}
                        onChange={e => handleQuestionChange(q.id, 'question_text', e.target.value)}
                      />
                    </div>

                    <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                      <div>
                        <label style={tinyLabelStyle}>Option A</label>
                        <input style={{ ...inputStyle, padding: '6px 12px', fontSize: 13 }} value={q.option_a} onChange={e => handleQuestionChange(q.id, 'option_a', e.target.value)} />
                      </div>
                      <div>
                        <label style={tinyLabelStyle}>Option B</label>
                        <input style={{ ...inputStyle, padding: '6px 12px', fontSize: 13 }} value={q.option_b} onChange={e => handleQuestionChange(q.id, 'option_b', e.target.value)} />
                      </div>
                      <div>
                        <label style={tinyLabelStyle}>Option C</label>
                        <input style={{ ...inputStyle, padding: '6px 12px', fontSize: 13 }} value={q.option_c} onChange={e => handleQuestionChange(q.id, 'option_c', e.target.value)} />
                      </div>
                      <div>
                        <label style={tinyLabelStyle}>Option D</label>
                        <input style={{ ...inputStyle, padding: '6px 12px', fontSize: 13 }} value={q.option_d} onChange={e => handleQuestionChange(q.id, 'option_d', e.target.value)} />
                      </div>
                    </div>

                    <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12, paddingTop: 8 }}>
                      <div>
                        <label style={tinyLabelStyle}>Correct Answer</label>
                        <select style={{ ...inputStyle, padding: '6px 12px', fontSize: 13 }} value={q.correct_answer} onChange={e => handleQuestionChange(q.id, 'correct_answer', e.target.value)}>
                          <option>A</option>
                          <option>B</option>
                          <option>C</option>
                          <option>D</option>
                        </select>
                      </div>
                      <div>
                        <label style={tinyLabelStyle}>Difficulty</label>
                        <select style={{ ...inputStyle, padding: '6px 12px', fontSize: 13 }} value={q.difficulty} onChange={e => handleQuestionChange(q.id, 'difficulty', e.target.value)}>
                          <option>Easy</option>
                          <option>Medium</option>
                          <option>Hard</option>
                        </select>
                      </div>
                      <div style={{ gridColumn: '1 / -1' }}>
                        <label style={tinyLabelStyle}>Year</label>
                        <input type="number" style={{ ...inputStyle, padding: '6px 12px', fontSize: 13 }} value={q.year} onChange={e => handleQuestionChange(q.id, 'year', e.target.value)} />
                      </div>
                    </div>
                  </div>
                ))}

                <button
                  onClick={handleAddQuestion}
                  style={{ width: '100%', padding: 12, border: `2px dashed ${BORDER}`, borderRadius: 12, background: 'transparent', color: '#757682', fontSize: 14, fontWeight: 500, display: 'flex', justifyContent: 'center', alignItems: 'center', gap: 8, cursor: 'pointer', transition: 'all 0.2s' }}
                >
                  <PlusCircle style={{ width: 18, height: 18 }} />
                  Add another Revision Question
                </button>
              </div>
            </section>
          </div>
        </div>

      </div>

      {/* Footer Secondary Action Bar */}
      <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 16, padding: '24px 32px', borderTop: `1px solid ${BORDER}`, background: SURFACE, marginTop: 'auto' }}>
        <button
          style={{ padding: '12px 32px', border: `1px solid #757682`, borderRadius: 8, fontSize: 14, fontWeight: 500, color: TEXT_MUTED, background: SURFACE, cursor: 'pointer' }}
        >
          Save as Draft
        </button>
        <button
          onClick={handleSave}
          style={{ padding: '12px 40px', background: PRIMARY, color: '#fff', border: 'none', borderRadius: 8, fontSize: 14, fontWeight: 500, cursor: 'pointer', boxShadow: '0 2px 4px rgba(0,36,111,0.2)' }}
        >
          Publish Topic
        </button>
      </div>

    </div>
  );
};
