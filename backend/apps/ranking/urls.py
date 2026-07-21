from django.urls import path
from . import views

app_name = 'ranking'

urlpatterns = [
    path('leaderboard/', views.LeaderboardView.as_view(), name='leaderboard'),
    path('update-score/', views.UpdateScoreView.as_view(), name='update_score'),
    path('certificates-achievements/', views.CertificatesAndAchievementsView.as_view(), name='certificates_achievements'),
]
