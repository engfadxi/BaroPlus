from django.contrib import admin
from .models import (
    Notification, NotificationPreference, NotificationBatch,
    ExamReminder, RankingUpdateNotification, ScholarshipAlert, NotificationLog
)


@admin.register(Notification)
class NotificationAdmin(admin.ModelAdmin):
    list_display = ('title', 'user', 'notification_type', 'priority', 'is_read')
    list_filter = ('notification_type', 'priority', 'is_read')
    search_fields = ('title', 'message')


@admin.register(NotificationPreference)
class NotificationPreferenceAdmin(admin.ModelAdmin):
    list_display = ('user', 'all_notifications', 'email_notifications', 'push_notifications')


@admin.register(NotificationBatch)
class NotificationBatchAdmin(admin.ModelAdmin):
    list_display = ('title', 'notification_type', 'total_recipients', 'sent_count')


@admin.register(ExamReminder)
class ExamReminderAdmin(admin.ModelAdmin):
    list_display = ('exam', 'student', 'reminder_type', 'is_sent')


@admin.register(RankingUpdateNotification)
class RankingUpdateNotificationAdmin(admin.ModelAdmin):
    list_display = ('student', 'ranking_type', 'previous_position', 'new_position')


@admin.register(ScholarshipAlert)
class ScholarshipAlertAdmin(admin.ModelAdmin):
    list_display = ('student', 'scholarship', 'match_score', 'is_sent')


@admin.register(NotificationLog)
class NotificationLogAdmin(admin.ModelAdmin):
    list_display = ('notification', 'channel', 'status', 'sent_at')
    list_filter = ('channel', 'status')