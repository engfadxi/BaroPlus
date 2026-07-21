from django.contrib import admin
from .models import (
    Ranking, Leaderboard, StudentScore, RankingHistory,
    Achievement, StudentAchievement
)


@admin.register(Ranking)
class RankingAdmin(admin.ModelAdmin):
    list_display = ('student', 'grade', 'rank_type', 'position', 'total_score')
    list_filter = ('rank_type', 'grade', 'city')


@admin.register(Leaderboard)
class LeaderboardAdmin(admin.ModelAdmin):
    list_display = ('name', 'leaderboard_type', 'period', 'total_participants')


@admin.register(StudentScore)
class StudentScoreAdmin(admin.ModelAdmin):
    list_display = ('student', 'exam', 'score', 'percentage', 'created_at')
    list_filter = ('subject',)


@admin.register(RankingHistory)
class RankingHistoryAdmin(admin.ModelAdmin):
    list_display = ('student', 'rank_type', 'position', 'recorded_at')
    list_filter = ('rank_type',)


@admin.register(Achievement)
class AchievementAdmin(admin.ModelAdmin):
    list_display = ('name', 'code', 'achievement_type', 'points', 'is_active')
    list_filter = ('achievement_type', 'is_active')


@admin.register(StudentAchievement)
class StudentAchievementAdmin(admin.ModelAdmin):
    list_display = ('student', 'achievement', 'earned_at')