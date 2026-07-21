import api from './api';

export const revisionService = {
  getSubjects: async (params?: { search?: string; page?: number }) => {
    const res = await api.get('/api/revisions/subjects/', { params });
    return res.data;
  },
  getSubject: async (id: number) => {
    const res = await api.get(`/api/revisions/subjects/${id}/`);
    return res.data;
  },
  createSubject: async (data: { subject_name: string; description?: string }) => {
    const res = await api.post('/api/revisions/subjects/', data);
    return res.data;
  },
  updateSubject: async (id: number, data: Partial<{ subject_name: string; description: string }>) => {
    const res = await api.patch(`/api/revisions/subjects/${id}/`, data);
    return res.data;
  },
  deleteSubject: async (id: number) => {
    await api.delete(`/api/revisions/subjects/${id}/`);
  },

  getTopics: async (params?: { subject_id?: number; search?: string; page?: number }) => {
    const res = await api.get('/api/revisions/topics/', { params });
    return res.data;
  },
  createTopic: async (data: { subject: number; topic_name: string; description?: string }) => {
    const res = await api.post('/api/revisions/topics/', data);
    return res.data;
  },
  updateTopic: async (id: number, data: any) => {
    const res = await api.patch(`/api/revisions/topics/${id}/`, data);
    return res.data;
  },
  deleteTopic: async (id: number) => {
    await api.delete(`/api/revisions/topics/${id}/`);
  },

  getQuestions: async (params?: { topic_id?: number; difficulty?: string; page?: number }) => {
    const res = await api.get('/api/revisions/questions/', { params });
    return res.data;
  },
  createQuestion: async (data: any) => {
    const res = await api.post('/api/revisions/questions/', data);
    return res.data;
  },
  updateQuestion: async (id: number, data: any) => {
    const res = await api.patch(`/api/revisions/questions/${id}/`, data);
    return res.data;
  },
  deleteQuestion: async (id: number) => {
    await api.delete(`/api/revisions/questions/${id}/`);
  },

  downloadTopicPdf: (topicId: number) => {
    return `${import.meta.env.VITE_API_BASE_URL || 'http://localhost:8000'}/api/revisions/topics/${topicId}/download-pdf/`;
  },

  getSessions: async (params?: any) => {
    const res = await api.get('/api/revisions/sessions/', { params });
    return res.data;
  },
};

export const academicsService = {
  getSchools: async (params?: any) => {
    const res = await api.get('/api/academics/schools/', { params });
    return res.data;
  },
  getGrades: async (params?: any) => {
    const res = await api.get('/api/academics/grades/', { params });
    return res.data;
  },
  getSubjects: async (params?: any) => {
    const res = await api.get('/api/academics/subjects/', { params });
    return res.data;
  },
};

export const accountsService = {
  getUsers: async (params?: any) => {
    const res = await api.get('/api/auth/users/', { params });
    return res.data;
  },
};

export const examsService = {
  getPastExams: async (params?: any) => {
    const res = await api.get('/api/exams/past-exams/', { params });
    return res.data;
  },
  getSmartExams: async (params?: any) => {
    const res = await api.get('/api/exams/smart-exams/', { params });
    return res.data;
  },
  getQuestions: async (params?: any) => {
    const res = await api.get('/api/exams/questions/', { params });
    return res.data;
  },
};

export const universitiesService = {
  getUniversities: async (params?: any) => {
    const res = await api.get('/api/universities/', { params });
    return res.data;
  },
};

export const scholarshipsService = {
  getScholarships: async (params?: any) => {
    const res = await api.get('/api/scholarships/', { params });
    return res.data;
  },
};

export const notificationsService = {
  getNotifications: async (params?: any) => {
    const res = await api.get('/api/notifications/', { params });
    return res.data;
  },
};
