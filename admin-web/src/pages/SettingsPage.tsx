import React, { useState } from 'react';
import {
  CloudDownload, SlidersHorizontal, Palette, Shield, Server,
  Code2, History, Upload, CheckCircle2, AlertTriangle,
  Copy, Trash2, Save, ChevronRight, Plus
} from 'lucide-react';

const PRIMARY = '#1E3B8A';
const SURFACE = '#FFFFFF';
const BG = '#F8FAFC';
const BORDER = '#E2E8F0';
const TEXT_MUTED = '#64748B';
const TEXT_MAIN = '#0F172A';

const roles = [
  { id: 1, name: 'Administrators', count: '12 USERS', countBg: '#DBEAFE', countColor: PRIMARY, icon: Shield },
  { id: 2, name: 'Content Editors', count: '45 USERS', countBg: '#DBEAFE', countColor: PRIMARY, icon: Code2 },
  { id: 3, name: 'Auditors / Viewers', count: '8 USERS', countBg: '#F1F5F9', countColor: TEXT_MUTED, icon: History }
];

const services = [
  { id: 1, name: 'Main Database', status: 'STABLE', statusColor: '#16A34A', icon: CheckCircle2, iconColor: '#16A34A' },
  { id: 2, name: 'Email Gateway', status: 'STABLE', statusColor: '#16A34A', icon: CheckCircle2, iconColor: '#16A34A' },
  { id: 3, name: 'Storage (S3)', status: 'LATENCY', statusColor: '#D97706', icon: AlertTriangle, iconColor: '#D97706' },
  { id: 4, name: 'Audit Logger', status: 'STABLE', statusColor: '#16A34A', icon: CheckCircle2, iconColor: '#16A34A' }
];

const webhooks = [
  { id: 1, name: 'Discord Notifications', events: 'events: payment.success, exam.posted', status: 'ENABLED', statusBg: '#DBEAFE', statusColor: PRIMARY },
  { id: 2, name: 'External CRM Sync', events: 'events: user.created', status: 'DISABLED', statusBg: '#F1F5F9', statusColor: TEXT_MUTED }
];

const logs = [
  { id: 1, userInitials: 'AR', userBg: '#DBEAFE', userName: 'Alex Rivera', action: 'Modified Security Policy: 2FA Enforcement', time: 'Oct 24, 2023 · 14:32:11', ip: '192.168.1.1', status: 'SUCCESS', statusColor: '#16A34A' },
  { id: 2, userInitials: 'SD', userBg: '#F1F5F9', userName: 'Sarah Doe', action: 'Updated Brand Primary Color', time: 'Oct 24, 2023 · 12:15:04', ip: '172.16.254.1', status: 'SUCCESS', statusColor: '#16A34A' },
  { id: 3, userInitials: 'AR', userBg: '#DBEAFE', userName: 'Alex Rivera', action: 'Failed Login Attempt (Root Admin)', time: 'Oct 24, 2023 · 09:44:28', ip: '82.14.99.102', status: 'FAILED', statusColor: '#DC2626' }
];

// Helper components for toggles
const Toggle = ({ active, onClick }: { active: boolean, onClick: () => void }) => (
  <button onClick={onClick} style={{
    width: 44, height: 24, borderRadius: 12, border: 'none', cursor: 'pointer', position: 'relative',
    background: active ? PRIMARY : '#CBD5E1', transition: 'background 0.2s'
  }}>
    <div style={{
      width: 20, height: 20, borderRadius: '50%', background: '#fff', position: 'absolute', top: 2,
      left: active ? 22 : 2, transition: 'left 0.2s', boxShadow: '0 1px 3px rgba(0,0,0,0.2)'
    }}></div>
  </button>
);

export const SettingsPage = () => {
  const [maintenance, setMaintenance] = useState(false);
  const [darkMode, setDarkMode] = useState(false);
  const [twoFactor, setTwoFactor] = useState(true);

  return (
    <div style={{ maxWidth: 1440, margin: '0 auto', display: 'flex', flexDirection: 'column', minHeight: 'calc(100vh - 64px)' }}>
      <div style={{ flex: 1, padding: '32px 32px 100px', display: 'flex', flexDirection: 'column', gap: 24 }}>
        
        {/* ── Page Header ── */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-end', flexWrap: 'wrap', gap: 16 }}>
          <div>
            <h1 style={{ fontSize: 32, fontWeight: 800, color: PRIMARY, letterSpacing: '-0.02em', margin: 0, fontFamily: 'Lexend, sans-serif' }}>
              System Settings
            </h1>
            <p style={{ fontSize: 14, color: TEXT_MUTED, marginTop: 8, margin: '8px 0 0' }}>
              Configure platform global parameters, security protocols, and third-party integrations.
            </p>
          </div>
          <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 20px', borderRadius: 8, border: `1px solid ${BORDER}`, background: SURFACE, color: PRIMARY, fontSize: 13, fontWeight: 600, cursor: 'pointer', transition: 'background 0.2s' }}
                  onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = SURFACE}>
            <CloudDownload style={{ width: 18, height: 18 }} /> Export Backup
          </button>
        </div>

        {/* ── Top Row (7 / 5) ── */}
        <div style={{ display: 'grid', gridTemplateColumns: '7fr 5fr', gap: 24 }}>
          
          {/* General Configuration */}
          <section style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, padding: 24 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 24 }}>
              <div style={{ width: 36, height: 36, borderRadius: 8, background: '#DBEAFE', color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <SlidersHorizontal style={{ width: 20, height: 20 }} />
              </div>
              <h2 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>General Configuration</h2>
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 24 }}>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <label style={{ fontSize: 13, fontWeight: 600, color: TEXT_MUTED }}>Portal Name</label>
                <input type="text" defaultValue="BaroPulse Enterprise" style={{ padding: '10px 16px', borderRadius: 8, border: `1px solid ${BORDER}`, fontSize: 14, color: TEXT_MAIN, outline: 'none' }} />
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <label style={{ fontSize: 13, fontWeight: 600, color: TEXT_MUTED }}>Contact Email</label>
                <input type="email" defaultValue="admin@baropulse.edu" style={{ padding: '10px 16px', borderRadius: 8, border: `1px solid ${BORDER}`, fontSize: 14, color: TEXT_MAIN, outline: 'none' }} />
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <label style={{ fontSize: 13, fontWeight: 600, color: TEXT_MUTED }}>Default Timezone</label>
                <select style={{ padding: '10px 16px', borderRadius: 8, border: `1px solid ${BORDER}`, fontSize: 14, color: TEXT_MAIN, outline: 'none', background: SURFACE, cursor: 'pointer' }}>
                  <option>(GMT-05:00) Eastern Time</option>
                  <option>(GMT+00:00) London</option>
                  <option>(GMT+01:00) Lagos</option>
                </select>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <label style={{ fontSize: 13, fontWeight: 600, color: TEXT_MUTED }}>Maintenance Mode</label>
                <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginTop: 4 }}>
                  <Toggle active={maintenance} onClick={() => setMaintenance(!maintenance)} />
                  <span style={{ fontSize: 13, color: TEXT_MUTED }}>{maintenance ? 'Currently Enabled' : 'Currently Disabled'}</span>
                </div>
              </div>
            </div>
          </section>

          {/* Appearance */}
          <section style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, padding: 24 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 24 }}>
              <div style={{ width: 36, height: 36, borderRadius: 8, background: '#DBEAFE', color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <Palette style={{ width: 20, height: 20 }} />
              </div>
              <h2 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Appearance</h2>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: 16, background: BG, borderRadius: 8, border: `1px solid ${BORDER}` }}>
                <div>
                  <p style={{ fontSize: 14, fontWeight: 600, color: TEXT_MAIN, margin: '0 0 4px' }}>Brand Primary Color</p>
                  <p style={{ fontSize: 13, color: TEXT_MUTED, margin: 0 }}>#00246F (Deep Blue)</p>
                </div>
                <div style={{ width: 40, height: 40, borderRadius: '50%', background: '#00246F', border: `2px solid ${SURFACE}`, boxShadow: '0 0 0 1px #E2E8F0', cursor: 'pointer' }}></div>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
                <label style={{ fontSize: 13, fontWeight: 600, color: TEXT_MUTED }}>Logo Asset</label>
                <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
                  <div style={{ width: 80, height: 80, borderRadius: 12, border: `2px dashed ${BORDER}`, display: 'flex', alignItems: 'center', justifyContent: 'center', color: TEXT_MUTED, cursor: 'pointer', transition: 'all 0.2s' }}
                       onMouseEnter={e => e.currentTarget.style.color = PRIMARY} onMouseLeave={e => e.currentTarget.style.color = TEXT_MUTED}>
                    <Upload style={{ width: 24, height: 24 }} />
                  </div>
                  <div>
                    <p style={{ fontSize: 14, fontWeight: 600, color: TEXT_MAIN, margin: '0 0 4px' }}>Upload Brand Logo</p>
                    <p style={{ fontSize: 13, color: TEXT_MUTED, margin: '0 0 8px' }}>SVG or PNG. Max 2MB.</p>
                    <button style={{ background: 'none', border: 'none', color: PRIMARY, fontSize: 13, fontWeight: 600, cursor: 'pointer', padding: 0 }} onMouseEnter={e => e.currentTarget.style.textDecoration = 'underline'} onMouseLeave={e => e.currentTarget.style.textDecoration = 'none'}>Replace Current</button>
                  </div>
                </div>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <span style={{ fontSize: 13, fontWeight: 600, color: TEXT_MUTED }}>Default Dark Mode</span>
                <Toggle active={darkMode} onClick={() => setDarkMode(!darkMode)} />
              </div>
            </div>
          </section>

        </div>

        {/* ── Middle Row (8 / 4) ── */}
        <div style={{ display: 'grid', gridTemplateColumns: '8fr 4fr', gap: 24 }}>
          
          {/* Security & Permissions */}
          <section style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, padding: 24 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 24 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                <div style={{ width: 36, height: 36, borderRadius: 8, background: '#DBEAFE', color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <Shield style={{ width: 20, height: 20 }} />
                </div>
                <h2 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Security & Permissions</h2>
              </div>
              <button style={{ display: 'flex', alignItems: 'center', gap: 4, background: 'none', border: 'none', color: PRIMARY, fontSize: 13, fontWeight: 600, cursor: 'pointer' }} onMouseEnter={e => e.currentTarget.style.textDecoration = 'underline'} onMouseLeave={e => e.currentTarget.style.textDecoration = 'none'}>
                Manage Roles <ChevronRight style={{ width: 16, height: 16 }} />
              </button>
            </div>
            
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 32 }}>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
                <div style={{ padding: 16, background: '#FEF2F2', border: '1px solid #FECACA', borderRadius: 8 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 8, color: '#DC2626', marginBottom: 8 }}>
                    <Shield style={{ width: 18, height: 18, fill: '#DC2626' }} />
                    <span style={{ fontSize: 12, fontWeight: 700, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Critical Security Policy</span>
                  </div>
                  <p style={{ fontSize: 13, color: TEXT_MUTED, margin: '0 0 16px' }}>Require 2FA for all administrative accounts.</p>
                  <Toggle active={twoFactor} onClick={() => setTwoFactor(!twoFactor)} />
                </div>
                <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <label style={{ fontSize: 13, fontWeight: 600, color: TEXT_MUTED }}>Session Timeout (Minutes)</label>
                  <input type="number" defaultValue="30" style={{ padding: '10px 16px', borderRadius: 8, border: `1px solid ${BORDER}`, fontSize: 14, color: TEXT_MAIN, outline: 'none' }} />
                </div>
              </div>
              
              <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
                <p style={{ fontSize: 14, fontWeight: 600, color: TEXT_MAIN, margin: 0 }}>Active Permissions Summary</p>
                <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                  {roles.map(role => (
                    <div key={role.id} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: 8, borderRadius: 8, cursor: 'pointer', transition: 'background 0.2s' }} onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 12, color: TEXT_MAIN }}>
                        <role.icon style={{ width: 18, height: 18, color: TEXT_MUTED }} />
                        <span style={{ fontSize: 14 }}>{role.name}</span>
                      </div>
                      <span style={{ padding: '4px 8px', background: role.countBg, color: role.countColor, fontSize: 11, fontWeight: 700, borderRadius: 4 }}>{role.count}</span>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </section>

          {/* Service Status */}
          <section style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, padding: 24 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 24 }}>
              <div style={{ width: 36, height: 36, borderRadius: 8, background: '#DBEAFE', color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <Server style={{ width: 20, height: 20 }} />
              </div>
              <h2 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Service Status</h2>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
              {services.map(service => (
                <div key={service.id} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: 12, borderRadius: 8, border: `1px solid ${BORDER}`, background: SURFACE }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                    <service.icon style={{ width: 20, height: 20, color: service.iconColor }} className={service.status === 'LATENCY' ? 'animate-pulse' : ''} />
                    <span style={{ fontSize: 14, fontWeight: 600, color: TEXT_MAIN }}>{service.name}</span>
                  </div>
                  <span style={{ fontSize: 11, fontWeight: 700, color: service.statusColor }}>{service.status}</span>
                </div>
              ))}
            </div>
          </section>

        </div>

        {/* ── Integration Management (12) ── */}
        <section style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, overflow: 'hidden' }}>
          <div style={{ padding: 24, borderBottom: `1px solid ${BORDER}`, background: BG, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
              <div style={{ width: 36, height: 36, borderRadius: 8, background: '#DBEAFE', color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <Code2 style={{ width: 20, height: 20 }} />
              </div>
              <h2 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>API & Webhooks</h2>
            </div>
            <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '8px 16px', borderRadius: 8, border: 'none', background: PRIMARY, color: '#fff', fontSize: 13, fontWeight: 600, cursor: 'pointer', transition: 'opacity 0.2s' }}
                    onMouseEnter={e => e.currentTarget.style.opacity = '0.9'} onMouseLeave={e => e.currentTarget.style.opacity = '1'}>
              <Plus style={{ width: 18, height: 18 }} /> New Webhook
            </button>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr' }}>
            
            {/* API Key Management */}
            <div style={{ padding: 24, borderRight: `1px solid ${BORDER}` }}>
              <h4 style={{ fontSize: 12, fontWeight: 700, color: TEXT_MAIN, textTransform: 'uppercase', marginBottom: 16 }}>API Key Management</h4>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 12, background: SURFACE, border: `1px solid ${BORDER}`, borderRadius: 8, padding: 12 }}>
                  <div style={{ flex: 1, fontFamily: 'monospace', fontSize: 13, color: TEXT_MAIN }}>bp_live_8291...Xk92</div>
                  <button style={{ padding: 4, background: 'none', border: 'none', color: TEXT_MUTED, cursor: 'pointer', borderRadius: 4 }} onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}><Copy style={{ width: 18, height: 18 }} /></button>
                  <button style={{ padding: 4, background: 'none', border: 'none', color: '#DC2626', cursor: 'pointer', borderRadius: 4 }} onMouseEnter={e => e.currentTarget.style.background = '#FEE2E2'} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}><Trash2 style={{ width: 18, height: 18 }} /></button>
                </div>
                <p style={{ fontSize: 13, color: TEXT_MUTED, fontStyle: 'italic', margin: 0 }}>Active keys provide full CRUD access to academic records.</p>
              </div>
            </div>

            {/* Webhook Endpoints */}
            <div style={{ padding: 24 }}>
              <h4 style={{ fontSize: 12, fontWeight: 700, color: TEXT_MAIN, textTransform: 'uppercase', marginBottom: 16 }}>Webhook Endpoints</h4>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
                {webhooks.map(webhook => (
                  <div key={webhook.id} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '10px 12px', borderRadius: 8, background: SURFACE, border: `1px solid ${BORDER}` }}>
                    <div>
                      <p style={{ fontSize: 14, fontWeight: 600, color: TEXT_MAIN, margin: '0 0 2px' }}>{webhook.name}</p>
                      <p style={{ fontSize: 11, color: TEXT_MUTED, margin: 0 }}>{webhook.events}</p>
                    </div>
                    <span style={{ padding: '4px 8px', background: webhook.statusBg, color: webhook.statusColor, fontSize: 10, fontWeight: 700, borderRadius: 4 }}>{webhook.status}</span>
                  </div>
                ))}
              </div>
            </div>

          </div>
        </section>

        {/* ── Audit Log Section ── */}
        <section style={{ background: SURFACE, borderRadius: 12, border: `1px solid ${BORDER}`, overflow: 'hidden' }}>
          <div style={{ padding: 24, borderBottom: `1px solid ${BORDER}`, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
              <div style={{ width: 36, height: 36, borderRadius: 8, background: '#DBEAFE', color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <History style={{ width: 20, height: 20 }} />
              </div>
              <h3 style={{ fontSize: 18, fontWeight: 700, color: TEXT_MAIN, margin: 0, fontFamily: 'Lexend, sans-serif' }}>Recent Administrative Actions</h3>
            </div>
            <button style={{ background: 'none', border: 'none', color: PRIMARY, fontSize: 13, fontWeight: 600, cursor: 'pointer' }} onMouseEnter={e => e.currentTarget.style.textDecoration = 'underline'} onMouseLeave={e => e.currentTarget.style.textDecoration = 'none'}>
              View Full Audit Log
            </button>
          </div>
          <div style={{ overflowX: 'auto' }}>
            <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left' }}>
              <thead style={{ background: BG }}>
                <tr style={{ borderBottom: `1px solid ${BORDER}` }}>
                  <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>User</th>
                  <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Action</th>
                  <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>Timestamp</th>
                  <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em' }}>IP Address</th>
                  <th style={{ padding: '12px 24px', fontSize: 11, fontWeight: 600, color: TEXT_MUTED, textTransform: 'uppercase', letterSpacing: '0.05em', textAlign: 'right' }}>Status</th>
                </tr>
              </thead>
              <tbody>
                {logs.map((log, i) => (
                  <tr key={log.id} style={{ borderTop: i === 0 ? 'none' : `1px solid ${BORDER}`, transition: 'background 0.2s', cursor: 'pointer' }}
                      onMouseEnter={e => e.currentTarget.style.background = BG} onMouseLeave={e => e.currentTarget.style.background = 'transparent'}>
                    <td style={{ padding: '16px 24px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                        <div style={{ width: 32, height: 32, borderRadius: '50%', background: log.userBg, color: PRIMARY, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 12, fontWeight: 700 }}>{log.userInitials}</div>
                        <span style={{ fontSize: 14, fontWeight: 600, color: TEXT_MAIN }}>{log.userName}</span>
                      </div>
                    </td>
                    <td style={{ padding: '16px 24px', fontSize: 14, color: TEXT_MAIN }}>{log.action}</td>
                    <td style={{ padding: '16px 24px', fontSize: 13, fontFamily: 'monospace', color: TEXT_MUTED }}>{log.time}</td>
                    <td style={{ padding: '16px 24px', fontSize: 13, fontFamily: 'monospace', color: TEXT_MUTED }}>{log.ip}</td>
                    <td style={{ padding: '16px 24px', textAlign: 'right' }}>
                      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: 6, fontSize: 11, fontWeight: 700, color: log.statusColor }}>
                        <div style={{ width: 6, height: 6, borderRadius: '50%', background: log.statusColor }}></div>
                        {log.status}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>

      </div>

      {/* ── Sticky Footer Actions ── */}
      <footer style={{ position: 'fixed', bottom: 0, left: 260, right: 0, background: SURFACE, borderTop: `1px solid ${BORDER}`, padding: '16px 32px', display: 'flex', justifyContent: 'space-between', alignItems: 'center', zIndex: 50 }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
          <CheckCircle2 style={{ width: 24, height: 24, color: '#16A34A' }} />
          <p style={{ fontSize: 13, color: TEXT_MUTED, margin: 0 }}>No unsaved changes. System state is synced.</p>
        </div>
        <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
          <button style={{ padding: '10px 24px', background: 'none', border: 'none', color: TEXT_MUTED, fontSize: 14, fontWeight: 600, cursor: 'pointer' }} onMouseEnter={e => e.currentTarget.style.color = TEXT_MAIN} onMouseLeave={e => e.currentTarget.style.color = TEXT_MUTED}>
            Discard
          </button>
          <button style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 32px', borderRadius: 8, border: 'none', background: PRIMARY, color: '#fff', fontSize: 14, fontWeight: 700, cursor: 'pointer', transition: 'all 0.2s', boxShadow: '0 4px 12px rgba(30,58,138,0.2)' }}
                  onMouseEnter={e => { e.currentTarget.style.transform = 'scale(1.02)'; }} onMouseLeave={e => { e.currentTarget.style.transform = 'scale(1)'; }}>
            <Save style={{ width: 20, height: 20 }} /> Save All Changes
          </button>
        </div>
      </footer>

      <style>{`
        @keyframes pulse {
          0%, 100% { opacity: 1; }
          50% { opacity: .5; }
        }
        .animate-pulse {
          animation: pulse 2s cubic-bezier(0.4, 0, 0.6, 1) infinite;
        }
      `}</style>
    </div>
  );
};

export default SettingsPage;
