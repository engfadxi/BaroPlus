from django.db import models
from django.conf import settings


class Notification(models.Model):
    """
    User notifications system.
    """
    TYPE_CHOICES = (
        ('exam', 'Exam Reminder'),
        ('ranking', 'Ranking Update'),
        ('scholarship', 'Scholarship Alert'),
        ('university', 'University Update'),
        ('achievement', 'Achievement'),
        ('system', 'System Notification'),
        ('community', 'Community'),
        ('reminder', 'Reminder'),
    )

    PRIORITY_CHOICES = (
        ('low', 'Low'),
        ('normal', 'Normal'),
        ('high', 'High'),
        ('urgent', 'Urgent'),
    )

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='notifications'
    )

    # Content
    title = models.CharField(max_length=255)
    message = models.TextField()
    notification_type = models.CharField(max_length=20, choices=TYPE_CHOICES)
    priority = models.CharField(
        max_length=10, choices=PRIORITY_CHOICES, default='normal')

    # Status
    is_read = models.BooleanField(default=False)
    read_at = models.DateTimeField(null=True, blank=True)

    # Action
    action_url = models.CharField(max_length=500, blank=True, null=True)
    action_text = models.CharField(max_length=50, blank=True, null=True)

    # Related objects (flexible)
    related_exam = models.ForeignKey(
        'exams.Exam',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='notifications'
    )
    related_scholarship = models.ForeignKey(
        'scholarships.Scholarship',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='notifications'
    )
    related_ranking = models.ForeignKey(
        'ranking.Ranking',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='notifications'
    )

    # Scheduling
    scheduled_for = models.DateTimeField(null=True, blank=True)
    sent_at = models.DateTimeField(null=True, blank=True)

    # Channel
    push_enabled = models.BooleanField(default=True)
    email_enabled = models.BooleanField(default=True)
    sms_enabled = models.BooleanField(default=False)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'notifications'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['user', 'is_read']),
            models.Index(fields=['notification_type']),
            models.Index(fields=['scheduled_for']),
        ]

    def __str__(self):
        return f"{self.notification_type}: {self.title}"


class NotificationPreference(models.Model):
    """
    User notification preferences.
    """
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='notification_preferences'
    )

    # Global settings
    all_notifications = models.BooleanField(default=True)
    email_notifications = models.BooleanField(default=True)
    push_notifications = models.BooleanField(default=True)
    sms_notifications = models.BooleanField(default=False)

    # Type-specific toggles
    exam_reminders = models.BooleanField(default=True)
    ranking_updates = models.BooleanField(default=True)
    scholarship_alerts = models.BooleanField(default=True)
    university_updates = models.BooleanField(default=True)
    achievement_notifications = models.BooleanField(default=True)
    community_notifications = models.BooleanField(default=True)
    system_notifications = models.BooleanField(default=True)

    # Quiet hours
    quiet_hours_enabled = models.BooleanField(default=False)
    quiet_hours_start = models.TimeField(null=True, blank=True)
    quiet_hours_end = models.TimeField(null=True, blank=True)

    # Digest settings
    email_digest = models.CharField(
        max_length=20,
        choices=(
            ('none', 'No Digest'),
            ('daily', 'Daily'),
            ('weekly', 'Weekly'),
        ),
        default='weekly'
    )

    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"Preferences for {self.user.email}"


class NotificationBatch(models.Model):
    """
    Batch notifications for efficiency.
    """
    title = models.CharField(max_length=255)
    message = models.TextField()
    notification_type = models.CharField(
        max_length=20, choices=Notification.TYPE_CHOICES)

    # Target
    target_all_users = models.BooleanField(default=False)
    target_user_ids = models.JSONField(default=list, blank=True)

    # Status
    total_recipients = models.PositiveIntegerField(default=0)
    sent_count = models.PositiveIntegerField(default=0)
    failed_count = models.PositiveIntegerField(default=0)

    is_completed = models.BooleanField(default=False)
    scheduled_for = models.DateTimeField(null=True, blank=True)
    started_at = models.DateTimeField(null=True, blank=True)
    completed_at = models.DateTimeField(null=True, blank=True)

    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'notification_batches'

    def __str__(self):
        return self.title


class ExamReminder(models.Model):
    """
    Scheduled exam reminders.
    """
    REMINDER_TYPE_CHOICES = (
        ('24h', '24 Hours Before'),
        ('1h', '1 Hour Before'),
        ('30m', '30 Minutes Before'),
        ('custom', 'Custom Time'),
    )

    exam = models.ForeignKey(
        'exams.Exam',
        on_delete=models.CASCADE,
        related_name='reminders'
    )
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='exam_reminders'
    )

    reminder_type = models.CharField(
        max_length=20, choices=REMINDER_TYPE_CHOICES)
    custom_time = models.DateTimeField(null=True, blank=True)

    # Status
    is_sent = models.BooleanField(default=False)
    sent_at = models.DateTimeField(null=True, blank=True)

    # Notification
    notification = models.ForeignKey(
        Notification,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='exam_reminder'
    )

    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'exam_reminders'
        unique_together = ('exam', 'student', 'reminder_type')

    def __str__(self):
        return f"Reminder: {self.student.email} - {self.exam.title}"


class RankingUpdateNotification(models.Model):
    """
    Notifications for ranking changes.
    """
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='ranking_notifications'
    )

    ranking_type = models.CharField(max_length=20)

    # Position changes
    previous_position = models.PositiveIntegerField()
    new_position = models.PositiveIntegerField()
    position_change = models.IntegerField()

    # Context
    grade = models.ForeignKey(
        'academics.Grade',
        on_delete=models.CASCADE,
        null=True
    )
    city = models.CharField(max_length=100, blank=True, null=True)
    school = models.ForeignKey(
        'academics.School',
        on_delete=models.SET_NULL,
        null=True,
        blank=True
    )

    # Score info
    total_score = models.DecimalField(max_digits=10, decimal_places=2)

    # Notification link
    notification = models.ForeignKey(
        Notification,
        on_delete=models.SET_NULL,
        null=True,
        blank=True
    )

    is_sent = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'ranking_update_notifications'

    def __str__(self):
        return f"Rank update: {self.student.email} #{self.new_position}"


class ScholarshipAlert(models.Model):
    """
    Automatic alerts for new matching scholarships.
    """
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='scholarship_alerts'
    )
    scholarship = models.ForeignKey(
        'scholarships.Scholarship',
        on_delete=models.CASCADE,
        related_name='alerts'
    )

    # Match reasons
    match_reasons = models.JSONField(
        default=list,
        help_text="['matches_gpa', 'matches_grade_level', 'matches_country']"
    )
    match_score = models.DecimalField(max_digits=5, decimal_places=2)

    # Status
    is_sent = models.BooleanField(default=False)
    sent_at = models.DateTimeField(null=True, blank=True)
    viewed = models.BooleanField(default=False)
    viewed_at = models.DateTimeField(null=True, blank=True)

    # Notification
    notification = models.ForeignKey(
        Notification,
        on_delete=models.SET_NULL,
        null=True,
        blank=True
    )

    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'scholarship_alerts'
        ordering = ['-match_score']

    def __str__(self):
        return f"Alert: {self.student.email} - {self.scholarship.title}"


class NotificationLog(models.Model):
    """
    Log of all sent notifications for audit.
    """
    notification = models.ForeignKey(
        Notification,
        on_delete=models.CASCADE,
        related_name='logs'
    )

    channel = models.CharField(
        max_length=20,
        choices=(
            ('push', 'Push'),
            ('email', 'Email'),
            ('sms', 'SMS'),
            ('in_app', 'In-App'),
        )
    )

    status = models.CharField(
        max_length=20,
        choices=(
            ('sent', 'Sent'),
            ('delivered', 'Delivered'),
            ('failed', 'Failed'),
            ('bounced', 'Bounced'),
        )
    )

    error_message = models.TextField(blank=True, null=True)
    sent_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'notification_logs'
