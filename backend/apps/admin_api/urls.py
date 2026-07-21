from django.urls import path
from . import views

app_name = 'admin_api'

urlpatterns = [
    # Auth
    path('auth/login/',  views.AdminLoginView.as_view(), name='login'),

    # Dashboard
    path('dashboard/', views.AdminDashboardView.as_view(), name='dashboard'),

    # Users
    path('users/',       views.AdminUserListView.as_view(),   name='user-list'),
    path('users/<int:pk>/', views.AdminUserDetailView.as_view(), name='user-detail'),

    # Subjects / Academics
    path('subjects/',       views.AdminSubjectListView.as_view(),   name='subject-list'),
    path('subjects/<int:pk>/', views.AdminSubjectDetailView.as_view(), name='subject-detail'),

    # Exams
    path('exams/',       views.AdminExamListView.as_view(),   name='exam-list'),
    path('exams/<int:pk>/', views.AdminExamDetailView.as_view(), name='exam-detail'),

    # Scholarships — order matters: specific paths before parameterized ones
    path('scholarships/stats/',                     views.AdminScholarshipStatsView.as_view(),            name='scholarship-stats'),
    path('scholarships/trending/',                  views.AdminTrendingScholarshipsView.as_view(),        name='scholarship-trending'),
    path('scholarships/news/',                      views.AdminScholarshipNewsListView.as_view(),         name='scholarship-news'),
    path('scholarships/providers/',                 views.AdminScholarshipProviderListView.as_view(),     name='scholarship-providers'),
    path('scholarships/documents/protocols/',       views.AdminVerificationProtocolView.as_view(),        name='scholarship-document-protocol'),
    path('scholarships/documents/',                 views.AdminScholarshipDocumentsView.as_view(),        name='scholarship-documents'),
    path('scholarships/documents/<int:pk>/verify/', views.AdminScholarshipDocumentVerifyView.as_view(),   name='scholarship-document-verify'),
    path('scholarships/applications/',              views.AdminScholarshipApplicationsView.as_view(),     name='scholarship-applications'),
    path('scholarships/applications/<int:pk>/',     views.AdminScholarshipApplicationDetailView.as_view(),name='scholarship-application-detail'),
    path('scholarships/',                           views.AdminScholarshipListView.as_view(),             name='scholarship-list'),
    path('scholarships/<int:pk>/',                  views.AdminScholarshipDetailView.as_view(),           name='scholarship-detail'),

    # Universities
    path('universities/',       views.AdminUniversityListView.as_view(),   name='university-list'),
    path('universities/<int:pk>/', views.AdminUniversityDetailView.as_view(), name='university-detail'),

    # Notifications
    path('notifications/',      views.AdminNotificationListView.as_view(), name='notification-list'),

    # Revisions
    path('revisions/subjects/', views.AdminRevisionSubjectListView.as_view(), name='revision-subject-list'),
    path('revisions/topics/',   views.AdminRevisionTopicListView.as_view(),   name='revision-topic-list'),
    path('revisions/topics/<int:pk>/', views.AdminRevisionTopicDetailView.as_view(), name='revision-topic-detail'),
    path('revisions/questions/',        views.AdminRevisionQuestionListView.as_view(),  name='revision-question-list'),
    path('revisions/questions/<int:pk>/', views.AdminRevisionQuestionDetailView.as_view(), name='revision-question-detail'),
]
