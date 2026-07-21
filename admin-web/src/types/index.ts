// Base API types
export interface ApiResponse<T> {
  data: T;
  count?: number;
  next?: string | null;
  previous?: string | null;
}

export interface PaginatedResponse<T> {
  count: number;
  next: string | null;
  previous: string | null;
  results: T[];
}

// Auth
export interface LoginCredentials {
  email: string;
  password: string;
}

export interface AuthTokens {
  access: string;
  refresh: string;
}

export interface User {
  id: number;
  email: string;
  first_name: string;
  last_name: string;
  is_staff: boolean;
  is_superuser: boolean;
  role?: string;
  avatar?: string;
}

// Dashboard Stats
export interface DashboardStats {
  total_students: number;
  active_users: number;
  total_applications: number;
  avg_exam_score: number;
  student_growth: number;
  active_users_growth: number;
  applications_growth: number;
  score_growth: number;
}

export interface ActivityItem {
  id: number;
  action: string;
  staff: string;
  timestamp: string;
  status: 'success' | 'pending' | 'in_progress' | 'high_priority';
}

// Revision
export interface RevisionSubject {
  subject_id: number;
  subject_name: string;
  description?: string;
  created_at: string;
  topics?: RevisionTopic[];
}

export interface RevisionTopic {
  topic_id: number;
  subject: number;
  topic_name: string;
  description?: string;
  created_at: string;
  revision_questions?: RevisionQuestion[];
}

export interface RevisionQuestion {
  question_id: number;
  topic: number;
  question_text: string;
  option_a: string;
  option_b: string;
  option_c: string;
  option_d: string;
  correct_answer: 'A' | 'B' | 'C' | 'D';
  explanation?: string;
  difficulty: 'easy' | 'medium' | 'hard';
  year?: number;
  created_at: string;
}

export interface RevisionSession {
  session_id: number;
  student: number;
  topic: number;
  start_time: string;
  end_time?: string;
  score: number;
  total_questions: number;
  completed: boolean;
  accuracy?: number;
}

// Academics
export interface School {
  id: number;
  name: string;
  type: string;
  city: string;
  country: string;
  is_active: boolean;
}

export interface Grade {
  id: number;
  name: string;
  level: string;
  school?: number;
}

export interface Subject {
  id: number;
  name: string;
  code?: string;
  grade: number;
  is_active: boolean;
  color: string;
}

// Accounts
export interface StudentUser {
  id: number;
  email: string;
  first_name: string;
  last_name: string;
  is_active: boolean;
  date_joined: string;
  last_login?: string;
}

// Exams
export interface Exam {
  id: number;
  title: string;
  subject?: string;
  duration_minutes: number;
  is_published: boolean;
  created_at: string;
  question_count?: number;
}

// Universities
export interface University {
  id: number;
  name: string;
  country: string;
  ranking?: number;
  website?: string;
  is_active: boolean;
}

// Scholarships
export interface Scholarship {
  id: number;
  title: string;
  provider: string;
  deadline?: string;
  amount?: string;
  is_active: boolean;
}

// Notifications
export interface Notification {
  id: number;
  title: string;
  message: string;
  created_at: string;
  is_read: boolean;
  notification_type: string;
}

// Table state
export interface TableState {
  page: number;
  pageSize: number;
  search: string;
  ordering?: string;
}
