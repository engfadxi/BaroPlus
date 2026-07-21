import React from 'react';
import { Routes, Route, Navigate } from 'react-router-dom';
import { ProtectedRoute } from './ProtectedRoute';
import LoginPage from '../pages/auth/LoginPage';
import Dashboard from '../pages/Dashboard';
import { RevisionPage } from '../pages/revision/RevisionPage';
import { AddSubjectPage } from '../pages/revision/AddSubjectPage';
import { AddTopicPage } from '../pages/revision/AddTopicPage';
import { RevisionQuestionsPage } from '../pages/revision/RevisionQuestionsPage';
import AcademicsPage from '../pages/AcademicsPage';
import AccountsPage from '../pages/AccountsPage';
import MockExamsPage from '../pages/MockExamsPage';
import UniversitiesPage from '../pages/UniversitiesPage';
import ScholarshipsPage from '../pages/ScholarshipsPage';
import CommunityPage from '../pages/CommunityPage';
import RankingPage from '../pages/RankingPage';
import AnalyticsPage from '../pages/AnalyticsPage';
import NotificationsPage from '../pages/NotificationsPage';
import SettingsPage from '../pages/SettingsPage';
import AddStudentPage from '../pages/AddStudentPage';
import CreateMockExamPage from '../pages/CreateMockExamPage';
import AddInstitutionPage from '../pages/AddInstitutionPage';

export const AppRoutes = () => (
  <Routes>
    <Route path="/login" element={<LoginPage />} />
    <Route element={<ProtectedRoute />}>
      <Route index element={<Dashboard />} />
      <Route path="academics"     element={<AcademicsPage />} />
      <Route path="accounts"      element={<AccountsPage />} />
      <Route path="revision"      element={<RevisionPage />} />
      <Route path="revision/subjects/new" element={<AddSubjectPage />} />
      <Route path="revision/topics/new" element={<AddTopicPage />} />
      <Route path="revision/questions" element={<RevisionQuestionsPage />} />
      <Route path="mock-exams"    element={<MockExamsPage />} />
      <Route path="universities"  element={<UniversitiesPage />} />
      <Route path="scholarships"  element={<ScholarshipsPage />} />
      <Route path="community"     element={<CommunityPage />} />
      <Route path="ranking"       element={<RankingPage />} />
      <Route path="notifications" element={<NotificationsPage />} />
      <Route path="analytics"     element={<AnalyticsPage />} />
      <Route path="settings"      element={<SettingsPage />} />
      <Route path="add-student"       element={<AddStudentPage />} />
      <Route path="create-mock-exam"   element={<CreateMockExamPage />} />
      <Route path="edit-past-exam/:id" element={<CreateMockExamPage />} />
      <Route path="add-institution" element={<AddInstitutionPage />} />
    </Route>
    <Route path="*" element={<Navigate to="/" replace />} />
  </Routes>
);
