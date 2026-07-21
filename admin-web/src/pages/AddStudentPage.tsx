import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { ChevronRight, Save, User, Mail, Users, BookOpen, Camera, Info, Lock } from 'lucide-react';
import { createUser } from '../services/adminApi';

const PRIMARY = '#1E3B8A';
const SURFACE = '#FFFFFF';
const BG = '#F8FAFC';
const BORDER = '#E2E8F0';
const TEXT_MUTED = '#64748B';
const TEXT_MAIN = '#0F172A';

export const AddStudentPage = () => {
  const navigate = useNavigate();
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  // Form state
  const [formData, setFormData] = useState({
    fullName: '',
    dateOfBirth: '',
    gender: '',
    nationality: '',
    email: '',
    phoneNumber: '',
    address: '',
    guardianName: '',
    relationship: '',
    contactNumber: '',
    schoolName: '',
    gradeLevel: '',
    password: ''
  });

  const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement | HTMLTextAreaElement>) => {
    setFormData({ ...formData, [e.target.name]: e.target.value });
  };

  const handleSave = async () => {
    setLoading(true);
    setError(null);
    try {
      // Split full name
      const names = formData.fullName.trim().split(' ');
      const firstName = names[0] || '';
      const lastName = names.length > 1 ? names.slice(1).join(' ') : '';

      const payload = {
        email: formData.email,
        first_name: firstName,
        last_name: lastName,
        role: 'student',
        is_active: true, // Automatically activate new students
        password: formData.password || 'ChangeMe123!' // Default password if empty
      };

      await createUser(payload);
      // Navigate back to dashboard or accounts after success
      navigate('/accounts');
    } catch (err: any) {
      console.error(err);
      
      // Parse Django REST Framework error dictionary
      let errorMessage = 'Failed to create student. Please check your inputs.';
      if (err?.response?.data) {
        if (err.response.data.detail) {
          errorMessage = err.response.data.detail;
        } else if (typeof err.response.data === 'object') {
          // Extract first error message from field errors
          const firstKey = Object.keys(err.response.data)[0];
          if (firstKey) {
            errorMessage = `${firstKey}: ${err.response.data[firstKey][0]}`;
          }
        }
      }
      setError(errorMessage);
    } finally {
      setLoading(false);
    }
  };

  const inputStyle = {
    width: '100%',
    padding: '10px 14px',
    borderRadius: 8,
    border: `1px solid ${BORDER}`,
    fontSize: 14,
    color: TEXT_MAIN,
    fontFamily: 'Inter, sans-serif',
    outline: 'none',
    transition: 'border-color 0.2s',
  };

  const labelStyle = {
    fontSize: 14,
    fontWeight: 600,
    color: TEXT_MAIN,
    marginBottom: 6,
    display: 'block'
  };

  const sectionStyle = {
    background: SURFACE,
    border: `1px solid ${BORDER}`,
    borderRadius: 12,
    padding: 32,
    marginBottom: 24,
    boxShadow: '0 1px 3px rgba(0,0,0,0.02)'
  };

  return (
    <div style={{ maxWidth: 1200, margin: '0 auto', display: 'flex', flexDirection: 'column', minHeight: 'calc(100vh - 64px)' }}>
      <div style={{ flex: 1, padding: '32px 32px 60px' }}>
        
        {/* Header & Breadcrumb */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-end', flexWrap: 'wrap', gap: 16, marginBottom: 32 }}>
          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8, fontSize: 13, color: TEXT_MUTED, marginBottom: 12 }}>
              <span style={{ cursor: 'pointer' }} onClick={() => navigate('/')}>Dashboard</span>
              <ChevronRight style={{ width: 14, height: 14 }} />
              <span>Students</span>
              <ChevronRight style={{ width: 14, height: 14, color: PRIMARY }} />
              <span style={{ color: PRIMARY, fontWeight: 600 }}>Add New</span>
            </div>
            <h1 style={{ fontSize: 36, fontWeight: 800, color: PRIMARY, margin: 0, letterSpacing: '-0.02em', fontFamily: 'Lexend, sans-serif' }}>
              Add New Student
            </h1>
            <p style={{ fontSize: 15, color: TEXT_MUTED, marginTop: 8, margin: '8px 0 0' }}>
              Register a new student profile in the institutional database.
            </p>
          </div>
          <div style={{ display: 'flex', gap: 12 }}>
            <button onClick={() => navigate(-1)} style={{ padding: '10px 20px', borderRadius: 8, border: `1px solid ${BORDER}`, background: SURFACE, color: TEXT_MUTED, fontSize: 14, fontWeight: 600, cursor: 'pointer', fontFamily: 'Inter, sans-serif' }}>
              Cancel
            </button>
            <button onClick={handleSave} disabled={loading} style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 24px', borderRadius: 8, border: 'none', background: PRIMARY, color: '#fff', fontSize: 14, fontWeight: 600, cursor: loading ? 'not-allowed' : 'pointer', fontFamily: 'Inter, sans-serif', boxShadow: '0 2px 8px rgba(30,58,138,0.25)', opacity: loading ? 0.7 : 1 }}>
              <Save style={{ width: 16, height: 16 }} />
              {loading ? 'Saving...' : 'Save Student Profile'}
            </button>
          </div>
        </div>

        {error && (
          <div style={{ padding: 16, background: '#FEE2E2', color: '#B91C1C', borderRadius: 8, marginBottom: 24, fontSize: 14, fontWeight: 500 }}>
            {error}
          </div>
        )}

        <div style={{ display: 'grid', gridTemplateColumns: '1fr 380px', gap: 24 }}>
          {/* Left Column */}
          <div>
            {/* Section 1: Personal Info */}
            <div style={sectionStyle}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 24 }}>
                <div style={{ width: 40, height: 40, borderRadius: 8, background: '#EFF6FF', color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <User style={{ width: 20, height: 20 }} />
                </div>
                <h3 style={{ fontSize: 20, fontWeight: 700, color: PRIMARY, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Personal Information</h3>
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 24 }}>
                <div>
                  <label style={labelStyle}>Full Name</label>
                  <input name="fullName" value={formData.fullName} onChange={handleChange} style={inputStyle} placeholder="e.g. Alexander Hamilton" type="text" />
                </div>
                <div>
                  <label style={labelStyle}>Date of Birth</label>
                  <input name="dateOfBirth" value={formData.dateOfBirth} onChange={handleChange} style={inputStyle} type="date" />
                </div>
                <div>
                  <label style={labelStyle}>Gender</label>
                  <select name="gender" value={formData.gender} onChange={handleChange} style={inputStyle}>
                    <option value="" disabled>Select gender</option>
                    <option value="male">Male</option>
                    <option value="female">Female</option>
                    <option value="other">Other</option>
                    <option value="prefer_not_to_say">Prefer not to say</option>
                  </select>
                </div>
                <div>
                  <label style={labelStyle}>Nationality</label>
                  <input name="nationality" value={formData.nationality} onChange={handleChange} style={inputStyle} placeholder="e.g. British" type="text" />
                </div>
              </div>
            </div>

            {/* Section 2: Contact Details */}
            <div style={sectionStyle}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 24 }}>
                <div style={{ width: 40, height: 40, borderRadius: 8, background: '#FFF7ED', color: '#C2410C', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <Mail style={{ width: 20, height: 20 }} />
                </div>
                <h3 style={{ fontSize: 20, fontWeight: 700, color: PRIMARY, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Contact Details</h3>
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 24 }}>
                <div>
                  <label style={labelStyle}>Email Address</label>
                  <input name="email" value={formData.email} onChange={handleChange} style={inputStyle} placeholder="student.name@example.com" type="email" />
                </div>
                <div>
                  <label style={labelStyle}>Phone Number</label>
                  <input name="phoneNumber" value={formData.phoneNumber} onChange={handleChange} style={inputStyle} placeholder="+44 (0) 7000 000000" type="tel" />
                </div>
                <div style={{ gridColumn: 'span 2' }}>
                  <label style={labelStyle}>Residential Address</label>
                  <textarea name="address" value={formData.address} onChange={handleChange} style={{ ...inputStyle, resize: 'vertical', minHeight: 80 }} placeholder="Street name, Building, City, Postcode" rows={3}></textarea>
                </div>
              </div>
            </div>

            {/* Section 3: Parent/Guardian Info */}
            <div style={sectionStyle}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 24 }}>
                <div style={{ width: 40, height: 40, borderRadius: 8, background: '#F0FDF4', color: '#15803D', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <Users style={{ width: 20, height: 20 }} />
                </div>
                <h3 style={{ fontSize: 20, fontWeight: 700, color: PRIMARY, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Parent/Guardian Info</h3>
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: 24 }}>
                <div>
                  <label style={labelStyle}>Guardian Name</label>
                  <input name="guardianName" value={formData.guardianName} onChange={handleChange} style={inputStyle} placeholder="Full legal name" type="text" />
                </div>
                <div>
                  <label style={labelStyle}>Relationship</label>
                  <select name="relationship" value={formData.relationship} onChange={handleChange} style={inputStyle}>
                    <option value="" disabled>Relationship</option>
                    <option value="father">Father</option>
                    <option value="mother">Mother</option>
                    <option value="guardian">Legal Guardian</option>
                    <option value="other">Other</option>
                  </select>
                </div>
                <div>
                  <label style={labelStyle}>Contact Number</label>
                  <input name="contactNumber" value={formData.contactNumber} onChange={handleChange} style={inputStyle} placeholder="Phone number" type="tel" />
                </div>
              </div>
            </div>
          </div>

          {/* Right Column */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            
            {/* Academic Details */}
            <div style={{ ...sectionStyle, borderLeft: `4px solid ${PRIMARY}` }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 24 }}>
                <div style={{ width: 40, height: 40, borderRadius: 8, background: '#EFF6FF', color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <BookOpen style={{ width: 20, height: 20 }} />
                </div>
                <h3 style={{ fontSize: 20, fontWeight: 700, color: PRIMARY, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Academic Details</h3>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 20 }}>
                <div>
                  <label style={labelStyle}>School Name</label>
                  <select name="schoolName" value={formData.schoolName} onChange={handleChange} style={inputStyle}>
                    <option value="" disabled>Select institution</option>
                    <option value="baropulse_academy">BaroPulse Academy (Main)</option>
                    <option value="north_campus">North Campus Secondary</option>
                    <option value="south_campus">South Campus High</option>
                  </select>
                </div>
                <div>
                  <label style={labelStyle}>Grade Level</label>
                  <select name="gradeLevel" value={formData.gradeLevel} onChange={handleChange} style={inputStyle}>
                    <option value="" disabled>Select grade</option>
                    <option value="y7">Year 7</option>
                    <option value="y8">Year 8</option>
                    <option value="y9">Year 9</option>
                    <option value="y10">Year 10</option>
                    <option value="y11">Year 11</option>
                    <option value="y12">Year 12 (A-Level)</option>
                    <option value="y13">Year 13 (A-Level)</option>
                  </select>
                </div>
                <div>
                  <label style={labelStyle}>Portal Password</label>
                  <input name="password" value={formData.password} onChange={handleChange} style={inputStyle} placeholder="Leave empty for default (ChangeMe123!)" type="text" />
                </div>
                <div>
                  <label style={labelStyle}>Student ID</label>
                  <div style={{ position: 'relative' }}>
                    <input disabled value="STU-2024-XXXX" style={{ ...inputStyle, background: '#F8FAFC', color: TEXT_MUTED, cursor: 'not-allowed', fontFamily: 'monospace' }} type="text" />
                    <Lock style={{ width: 14, height: 14, color: TEXT_MUTED, position: 'absolute', right: 14, top: '50%', transform: 'translateY(-50%)' }} />
                  </div>
                  <p style={{ fontSize: 12, color: TEXT_MUTED, marginTop: 6 }}>Auto-generated upon profile submission.</p>
                </div>
              </div>
            </div>

            {/* Photo Upload */}
            <div style={{ ...sectionStyle, display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center' }}>
              <h3 style={{ fontSize: 20, fontWeight: 700, color: PRIMARY, margin: '0 0 16px 0', width: '100%', textAlign: 'left', fontFamily: 'Lexend, sans-serif' }}>Student Photo</h3>
              <div style={{ width: 128, height: 128, borderRadius: '50%', background: '#F8FAFC', border: `2px dashed ${BORDER}`, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', marginBottom: 16, cursor: 'pointer', transition: 'border-color 0.2s' }} onMouseEnter={e => e.currentTarget.style.borderColor = PRIMARY} onMouseLeave={e => e.currentTarget.style.borderColor = BORDER}>
                <Camera style={{ width: 32, height: 32, color: TEXT_MUTED, marginBottom: 4 }} />
                <span style={{ fontSize: 10, fontWeight: 700, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Upload</span>
              </div>
              <p style={{ fontSize: 12, color: TEXT_MUTED, lineHeight: 1.6 }}>
                Allowed JPG or PNG. <br/>Max size 2MB.
              </p>
            </div>

            {/* Guidelines */}
            <div style={{ padding: 24, background: '#F8FAFC', border: `1px solid ${BORDER}`, borderRadius: 12 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, color: PRIMARY, marginBottom: 12 }}>
                <Info style={{ width: 18, height: 18 }} />
                <span style={{ fontSize: 14, fontWeight: 700 }}>Registration Guidelines</span>
              </div>
              <ul style={{ margin: 0, paddingLeft: 20, fontSize: 12, color: TEXT_MUTED, display: 'flex', flexDirection: 'column', gap: 8 }}>
                <li>Ensure the name matches official government documents.</li>
                <li>Contact details are used for automated exam notifications.</li>
                <li>Mandatory fields are highlighted with institutional blue.</li>
              </ul>
            </div>

          </div>
        </div>
      </div>
    </div>
  );
};

export default AddStudentPage;
