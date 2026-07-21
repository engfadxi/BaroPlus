from django.db import models
from django.conf import settings
from apps.academics.models import Grade, School


class Ranking(models.Model):
    """
    Student ranking at various levels (national, city, school).
    """
    RANK_TYPE_CHOICES = (
        ('national', 'National'),
        ('city', 'City'),
        ('school', 'School'),
        ('grade', 'Grade'),
        ('subject', 'Subject'),
    )

    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='rankings'
    )
    grade = models.ForeignKey(
        Grade, on_delete=models.CASCADE, related_name='rankings')

    rank_type = models.CharField(max_length=20, choices=RANK_TYPE_CHOICES)
    position = models.PositiveIntegerField()
    previous_position = models.PositiveIntegerField(null=True, blank=True)

    # Score data
    total_score = models.DecimalField(max_digits=10, decimal_places=2)
    exams_taken = models.PositiveIntegerField(default=0)
    average_score = models.DecimalField(
        max_digits=5, decimal_places=2, default=0)

    # Context fields
    city = models.CharField(max_length=100, blank=True, null=True)
    school = models.ForeignKey(
        School,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='student_rankings'
    )
    subject = models.ForeignKey(
        'academics.Subject',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='rankings'
    )

    # Ranking period
    period_start = models.DateField()
    period_end = models.DateField()

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'rankings'
        ordering = ['position']
        indexes = [
            models.Index(fields=['student', 'rank_type', 'period_end']),
            models.Index(fields=['grade', 'rank_type', 'position']),
            models.Index(fields=['school', 'rank_type']),
            models.Index(fields=['city', 'rank_type']),
        ]

    def __str__(self):
        return f"{self.student.email} - Rank {self.position} ({self.rank_type})"

    @property
    def position_change(self):
        if self.previous_position:
            return self.previous_position - self.position
        return 0


class Leaderboard(models.Model):
    """
    Cached leaderboards for quick retrieval.
    """
    LEADERBOARD_TYPE_CHOICES = (
        ('national', 'National'),
        ('city', 'City'),
        ('school', 'School'),
        ('grade', 'Grade'),
        ('subject', 'Subject'),
    )

    name = models.CharField(max_length=100)
    leaderboard_type = models.CharField(
        max_length=20, choices=LEADERBOARD_TYPE_CHOICES)

    grade = models.ForeignKey(
        Grade, on_delete=models.CASCADE, null=True, blank=True)
    school = models.ForeignKey(
        School, on_delete=models.SET_NULL, null=True, blank=True)
    city = models.CharField(max_length=100, blank=True, null=True)
    subject = models.ForeignKey(
        'academics.Subject',
        on_delete=models.SET_NULL,
        null=True,
        blank=True
    )

    # Period
    period = models.CharField(
        max_length=20, help_text="daily, weekly, monthly, all_time")
    period_start = models.DateField()
    period_end = models.DateField()

    # Top entries (cached)
    top_10 = models.JSONField(default=list, blank=True)
    total_participants = models.PositiveIntegerField(default=0)

    last_updated = models.DateTimeField(auto_now=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'leaderboards'
        unique_together = (
            ('leaderboard_type', 'grade', 'school',
             'city', 'subject', 'period', 'period_start')
        )
        indexes = [
            models.Index(fields=['leaderboard_type', 'period']),
        ]

    def __str__(self):
        return f"{self.name} - {self.period}"


class StudentScore(models.Model):
    """
    Individual score records for tracking and ranking.
    """
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='scores'
    )
    exam = models.ForeignKey(
        'exams.Exam',
        on_delete=models.CASCADE,
        related_name='student_scores'
    )
    submission = models.ForeignKey(
        'exams.StudentSubmission',
        on_delete=models.CASCADE,
        related_name='scores'
    )

    # Score data
    score = models.DecimalField(max_digits=10, decimal_places=2)
    percentage = models.DecimalField(max_digits=5, decimal_places=2)

    # Ranking at time of exam
    rank_at_time = models.PositiveIntegerField(null=True, blank=True)

    # Time taken
    time_taken_seconds = models.PositiveIntegerField(default=0)

    # Subject and grade for quick access
    subject = models.ForeignKey(
        'academics.Subject',
        on_delete=models.SET_NULL,
        null=True,
        related_name='student_scores'
    )
    grade = models.ForeignKey(Grade, on_delete=models.SET_NULL, null=True)

    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'student_scores'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['student', 'created_at']),
            models.Index(fields=['exam', 'score']),
        ]

    def __str__(self):
        return f"{self.student.email}: {self.score} ({self.percentage}%)"


class RankingHistory(models.Model):
    """
    Historical ranking data for trend analysis.
    """
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='ranking_history'
    )

    rank_type = models.CharField(max_length=20)
    position = models.PositiveIntegerField()
    total_score = models.DecimalField(max_digits=10, decimal_places=2)

    # Context
    grade = models.ForeignKey(Grade, on_delete=models.CASCADE)
    city = models.CharField(max_length=100, blank=True, null=True)
    school = models.ForeignKey(
        School, on_delete=models.SET_NULL, null=True, blank=True)
    subject = models.ForeignKey(
        'academics.Subject',
        on_delete=models.SET_NULL,
        null=True,
        blank=True
    )

    recorded_at = models.DateTimeField(auto_now_add=True)
    period = models.CharField(max_length=20)  # weekly, monthly

    class Meta:
        db_table = 'ranking_history'
        ordering = ['-recorded_at']
        indexes = [
            models.Index(fields=['student', 'rank_type', 'recorded_at']),
        ]


class Achievement(models.Model):
    """
    Badges and achievements earned by students.
    """
    ACHIEVEMENT_TYPE_CHOICES = (
        ('rank', 'Ranking'),
        ('score', 'Score'),
        ('streak', 'Streak'),
        ('completion', 'Completion'),
        ('special', 'Special'),
    )

    name = models.CharField(max_length=100)
    code = models.CharField(max_length=50, unique=True)
    description = models.TextField()

    achievement_type = models.CharField(
        max_length=20, choices=ACHIEVEMENT_TYPE_CHOICES)

    # Criteria (flexible JSON for different achievement types)
    criteria = models.JSONField(
        default=dict,
        help_text="{'type': 'rank', 'value': 10} or {'type': 'exams_taken', 'value': 100}"
    )

    # Display
    icon = models.CharField(max_length=100, blank=True, null=True)
    color = models.CharField(max_length=7, default='#FFD700')  # Gold
    points = models.PositiveIntegerField(default=0)

    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'achievements'
        ordering = ['-points']

    def __str__(self):
        return self.name


class StudentAchievement(models.Model):
    """
    Tracks achievements earned by students.
    """
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='achievements'
    )
    achievement = models.ForeignKey(Achievement, on_delete=models.CASCADE)

    # Context
    exam = models.ForeignKey(
        'exams.Exam',
        on_delete=models.SET_NULL,
        null=True,
        blank=True
    )

    earned_at = models.DateTimeField(auto_now_add=True)

    # Display order
    display_order = models.PositiveIntegerField(default=0)

    class Meta:
        db_table = 'student_achievements'
        unique_together = ('student', 'achievement')

    def __str__(self):
        return f"{self.student.email} earned {self.achievement.name}"


class Certificate(models.Model):
    """
    Certificates earned by students or externally uploaded.
    """
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='certificates'
    )
    title = models.CharField(max_length=255)
    issuer = models.CharField(max_length=255)
    date_issued = models.DateField()
    description = models.TextField(blank=True, null=True)
    
    # Can be a direct URL to a credential or an uploaded file path
    credential_url = models.URLField(blank=True, null=True)
    file = models.FileField(upload_to='certificates/', blank=True, null=True)
    
    # Is it officially issued by the platform, or external
    is_internal = models.BooleanField(default=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'student_certificates'
        ordering = ['-date_issued']

    def __str__(self):
        return f"{self.title} - {self.student.email}"
