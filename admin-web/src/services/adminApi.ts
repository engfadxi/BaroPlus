import api from './api';

// ─── Dashboard ────────────────────────────────────────────────────────────────
export const getDashboardStats = () => api.get('/api/admin/dashboard/');

// ─── Users ────────────────────────────────────────────────────────────────────
export const getUsers = (params?: object) => api.get('/api/admin/users/', { params });
export const getUser = (id: number) => api.get(`/api/admin/users/${id}/`);
export const createUser = (data: object) => api.post('/api/admin/users/', data);
export const updateUser = (id: number, data: object) => api.put(`/api/admin/users/${id}/`, data);
export const deleteUser = (id: number) => api.delete(`/api/admin/users/${id}/`);

// ─── Settings ─────────────────────────────────────────────────────────────────
export const getSettings = () => api.get('/api/admin/settings/');
export const updateSettings = (data: object) => api.post('/api/admin/settings/', data);

// ─── Revisions ────────────────────────────────────────────────────────────────
export const getRevisionSubjects = (params?: object) => api.get('/api/admin/revisions/subjects/', { params });
export const createRevisionSubject = (data: object) => api.post('/api/admin/revisions/subjects/', data);
export const getRevisionTopics = (params?: object) => api.get('/api/admin/revisions/topics/', { params });
export const createRevisionTopic = (data: object) => api.post('/api/admin/revisions/topics/', data);
export const deleteRevisionTopic = (id: number) => api.delete(`/api/admin/revisions/topics/${id}/`);
export const getRevisionQuestions = (params?: object) => api.get('/api/admin/revisions/questions/', { params });
export const createRevisionQuestion = (data: object) => api.post('/api/admin/revisions/questions/', data);
export const updateRevisionQuestion = (id: number, data: object) => api.patch(`/api/admin/revisions/questions/${id}/`, data);
export const deleteRevisionQuestion = (id: number) => api.delete(`/api/admin/revisions/questions/${id}/`);

// ─── Subjects / Academics ─────────────────────────────────────────────────────
export const getSubjects = (params?: object) => api.get('/api/admin/subjects/', { params });
export const createSubject = (data: object) => api.post('/api/admin/subjects/', data);
export const updateSubject = (id: number, data: object) => api.put(`/api/admin/subjects/${id}/`, data);
export const deleteSubject = (id: number) => api.delete(`/api/admin/subjects/${id}/`);

// ─── Exams ────────────────────────────────────────────────────────────────────
export const getExams = (params?: object) => api.get('/api/admin/exams/', { params });
export const getExam = (id: number) => api.get(`/api/admin/exams/${id}/`);
export const createExam = (data: object) => api.post('/api/admin/exams/', data);
export const updateExam = (id: number, data: object) => api.put(`/api/admin/exams/${id}/`, data);
export const deleteExam = (id: number) => api.delete(`/api/admin/exams/${id}/`);

// ─── Scholarships ─────────────────────────────────────────────────────────────
export const getScholarshipStats = () => api.get('/api/admin/scholarships/stats/');
export const getScholarships = (params?: object) => api.get('/api/admin/scholarships/', { params });
export const getScholarship = (id: number) => api.get(`/api/admin/scholarships/${id}/`);
export const createScholarship = (data: object) => api.post('/api/admin/scholarships/', data);
export const updateScholarship = (id: number, data: object) => api.put(`/api/admin/scholarships/${id}/`, data);
export const deleteScholarship = (id: number) => api.delete(`/api/admin/scholarships/${id}/`);

// Applications
export const getScholarshipApplications = (params?: object) => api.get('/api/admin/scholarships/applications/', { params });
export const getScholarshipApplication = (id: number) => api.get(`/api/admin/scholarships/applications/${id}/`);
export const updateScholarshipApplication = (id: number, data: object) => api.put(`/api/admin/scholarships/applications/${id}/`, data);

// Providers & Funders
export const getScholarshipProviders = (params?: object) => api.get('/api/admin/scholarships/providers/', { params });
export const createScholarshipProvider = (data: object) => api.post('/api/admin/scholarships/providers/', data);

// Document Verification
export const getScholarshipDocuments = (params?: object) => api.get('/api/admin/scholarships/documents/', { params });
export const verifyScholarshipDocument = (id: number, data?: object) => api.put(`/api/admin/scholarships/documents/${id}/verify/`, data || {});
export const uploadVerificationProtocol = (data: FormData) => api.post('/api/admin/scholarships/documents/protocols/', data, {
  headers: { 'Content-Type': 'multipart/form-data' }
});

// News & Trending
export const getScholarshipNews = (params?: object) => api.get('/api/admin/scholarships/news/', { params });
export const createScholarshipNews = (data: object) => api.post('/api/admin/scholarships/news/', data);
export const getTrendingScholarships = () => api.get('/api/admin/scholarships/trending/');

// ─── Universities ─────────────────────────────────────────────────────────────
export const getUniversities = (params?: object) => api.get('/api/admin/universities/', { params });
export const createUniversity = (data: object) => api.post('/api/admin/universities/', data);
export const updateUniversity = (id: number, data: object) => api.put(`/api/admin/universities/${id}/`, data);
export const deleteUniversity = (id: number) => api.delete(`/api/admin/universities/${id}/`);

// ─── Notifications ────────────────────────────────────────────────────────────
export const getNotifications = (params?: object) => api.get('/api/admin/notifications/', { params });
export const createNotification = (data: object) => api.post('/api/admin/notifications/', data);
