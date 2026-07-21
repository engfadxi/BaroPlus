from django.db import models
from django.conf import settings
from apps.academics.models import Subject, Grade


class Question(models.Model):
    """
    Question model with support for multiple choice questions.
    """
    DIFFICULTY_CHOICES = (
        ('easy', 'Easy'),
        ('medium', 'Medium'),
        ('hard', 'Hard'),
    )
    TYPE_CHOICES = (
        ('multiple_choice', 'Multiple Choice'),
        ('true_false', 'True/False'),
        ('short_answer', 'Short Answer'),
        ('essay', 'Essay'),
    )

    text = models.TextField()
    question_type = models.CharField(
        max_length=20, choices=TYPE_CHOICES, default='multiple_choice')
    subject = models.ForeignKey(
        Subject, on_delete=models.CASCADE, related_name='questions')
    difficulty = models.CharField(
        max_length=10, choices=DIFFICULTY_CHOICES, default='medium')
    explanation = models.TextField(
        blank=True, null=True, help_text="Explanation shown after answering")

    # Question metadata
    grade = models.ForeignKey(
        Grade, on_delete=models.SET_NULL, null=True, blank=True, related_name='questions')
    tags = models.CharField(max_length=500, blank=True,
                            null=True, help_text="Comma-separated tags")
    points = models.PositiveIntegerField(default=1)

    # Usage tracking
    times_used = models.PositiveIntegerField(default=0)
    times_correct = models.PositiveIntegerField(default=0)
    
    # Source metadata
    year = models.IntegerField(null=True, blank=True, help_text="Year the question was issued")
    source_exam = models.CharField(max_length=255, null=True, blank=True, help_text="Name of the source exam")

    # Status
    is_approved = models.BooleanField(default=False)
    approved_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='approved_questions'
    )

    # Creator
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        related_name='created_questions'
    )

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'questions'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['subject', 'difficulty']),
            models.Index(fields=['grade']),
        ]

    def __str__(self):
        return f"{self.text[:50]}..."

    @property
    def correct_answer_rate(self):
        if self.times_used > 0:
            return (self.times_correct / self.times_used) * 100
        return 0


class Choice(models.Model):
    """
    Answer choices for multiple choice questions.
    """
    question = models.ForeignKey(
        Question, on_delete=models.CASCADE, related_name='choices')
    text = models.CharField(max_length=500)
    is_correct = models.BooleanField(default=False)
    order = models.PositiveIntegerField(default=0)

    # Explanation for this specific choice
    explanation = models.TextField(blank=True, null=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'choices'
        ordering = ['question', 'order']
        verbose_name_plural = 'Choices'

    def __str__(self):
        prefix = "[CORRECT] " if self.is_correct else ""
        return f"{prefix}{self.text}"


class Exam(models.Model):
    """
    Exam/Assessment model with configurable settings.
    """
    TYPE_CHOICES = (
        ('practice', 'Practice'),
        ('mock', 'Mock Exam'),
        ('assignment', 'Assignment'),
        ('quiz', 'Quiz'),
        ('final', 'Final Exam'),
        ('past_exam', 'Past Exam'),
        ('smart_exam', 'Smart Exam'),
    )

    title = models.CharField(max_length=255)
    description = models.TextField()
    exam_type = models.CharField(
        max_length=20, choices=TYPE_CHOICES, default='practice')
    year = models.IntegerField(null=True, blank=True, help_text="Specific year for past exams")

    subject = models.ForeignKey(
        Subject, on_delete=models.CASCADE, related_name='exams')
    grade = models.ForeignKey(
        Grade, on_delete=models.SET_NULL, null=True, blank=True, related_name='exams')

    # Timing
    duration_minutes = models.PositiveIntegerField(
        help_text="Duration in minutes")
    time_limit_type = models.CharField(
        max_length=20,
        choices=(('fixed', 'Fixed Time'), ('cumulative', 'Cumulative')),
        default='fixed'
    )

    # Scoring
    pass_percentage = models.DecimalField(
        max_digits=5, decimal_places=2, default=50.00)
    max_attempts = models.PositiveIntegerField(
        default=0, help_text="0 = unlimited")
    randomize_questions = models.BooleanField(default=False)
    randomize_choices = models.BooleanField(default=True)
    show_results = models.BooleanField(default=True)
    show_explanations = models.BooleanField(default=True)

    # Access control
    is_published = models.BooleanField(default=False)
    is_active = models.BooleanField(default=True)
    start_date = models.DateTimeField(blank=True, null=True)
    end_date = models.DateTimeField(blank=True, null=True)

    # Visibility settings
    is_public = models.BooleanField(default=True)
    allowed_schools = models.ManyToManyField(
        'academics.School',
        blank=True,
        related_name='allowed_exams'
    )

    # Stats
    total_attempts = models.PositiveIntegerField(default=0)
    average_score = models.DecimalField(
        max_digits=5, decimal_places=2, default=0)

    # Metadata
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        related_name='created_exams'
    )

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'exams'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['subject', 'is_published']),
            models.Index(fields=['grade']),
        ]

    def __str__(self):
        return self.title

    @property
    def question_count(self):
        return self.exam_questions.count()

    @property
    def total_marks(self):
        return sum(eq.marks for eq in self.exam_questions.all())


class ExamQuestion(models.Model):
    """
    Links questions to exams with order and marks.
    """
    exam = models.ForeignKey(
        Exam, on_delete=models.CASCADE, related_name='exam_questions')
    question = models.ForeignKey(Question, on_delete=models.CASCADE)
    order = models.PositiveIntegerField(default=0)
    marks = models.PositiveIntegerField(default=1)

    class Meta:
        db_table = 'exam_questions'
        ordering = ['order']
        unique_together = ('exam', 'question')

    def __str__(self):
        return f"{self.exam.title} - Q{self.order}"


class TimedExam(models.Model):
    """
    Timed mock exam with countdown and auto-submit features.
    """
    exam = models.OneToOneField(
        Exam, on_delete=models.CASCADE, related_name='timed_config')

    # Timer settings
    countdown_enabled = models.BooleanField(default=True)
    warning_at_minutes = models.PositiveIntegerField(default=5)

    # Auto-submit settings
    auto_submit = models.BooleanField(default=True)
    grace_period_seconds = models.PositiveIntegerField(default=30)

    # Anti-cheat
    block_copy_paste = models.BooleanField(default=False)
    block_right_click = models.BooleanField(default=False)
    full_screen_required = models.BooleanField(default=False)

    # Proctoring
    requires_proctor = models.BooleanField(default=False)
    record_answers = models.BooleanField(default=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"Timed: {self.exam.title}"


class StudentSubmission(models.Model):
    """
    Tracks individual exam attempts by students.
    """
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='submissions'
    )
    exam = models.ForeignKey(
        Exam, on_delete=models.CASCADE, related_name='submissions')

    # Timing
    start_time = models.DateTimeField(auto_now_add=True)
    end_time = models.DateTimeField(null=True, blank=True)
    time_spent_seconds = models.PositiveIntegerField(default=0)

    # Status
    is_completed = models.BooleanField(default=False)
    is_auto_submitted = models.BooleanField(default=False)
    ip_address = models.GenericIPAddressField(null=True, blank=True)

    # Attempt tracking
    attempt_number = models.PositiveIntegerField(default=1)

    # Status
    is_flagged = models.BooleanField(default=False)
    flag_reason = models.TextField(blank=True, null=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'student_submissions'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['student', 'exam']),
            models.Index(fields=['is_completed']),
        ]

    def __str__(self):
        return f"{self.student.email} - {self.exam.title} (Attempt {self.attempt_number})"

    @property
    def answered_questions_count(self):
        return self.answers.count()


class StudentAnswer(models.Model):
    """
    Individual question answers within a submission.
    """
    submission = models.ForeignKey(
        StudentSubmission,
        on_delete=models.CASCADE,
        related_name='answers'
    )
    question = models.ForeignKey(Question, on_delete=models.CASCADE)
    selected_choice = models.ForeignKey(
        Choice,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='student_selections'
    )

    # For non-multiple choice
    text_answer = models.TextField(blank=True, null=True)

    # Timing
    answered_at = models.DateTimeField(null=True, blank=True)
    time_spent_seconds = models.PositiveIntegerField(default=0)

    # Flagging
    is_flagged = models.BooleanField(default=False)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'student_answers'
        unique_together = ('submission', 'question')

    @property
    def is_correct(self):
        if self.selected_choice:
            return self.selected_choice.is_correct
        return False


class ExamResult(models.Model):
    """
    Calculated results for completed submissions.
    """
    submission = models.OneToOneField(
        StudentSubmission,
        on_delete=models.CASCADE,
        related_name='result'
    )

    # Scores
    score = models.DecimalField(max_digits=10, decimal_places=2)
    total_marks = models.PositiveIntegerField()
    percentage = models.DecimalField(max_digits=5, decimal_places=2)

    # Breakdown
    correct_answers = models.PositiveIntegerField(default=0)
    wrong_answers = models.PositiveIntegerField(default=0)
    unattempted = models.PositiveIntegerField(default=0)

    # Status
    passed = models.BooleanField(default=False)
    rank_in_exam = models.PositiveIntegerField(null=True, blank=True)

    # Time analysis
    average_time_per_question = models.DecimalField(
        max_digits=5,
        decimal_places=2,
        default=0,
        help_text="Average seconds per question"
    )

    # Analytics
    difficulty_breakdown = models.JSONField(
        default=dict,
        blank=True,
        help_text="JSON with counts: {'easy': {'correct': 5, 'total': 7}, ...}"
    )

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'exam_results'
        verbose_name_plural = 'Exam Results'

    def __str__(self):
        return f"Result: {self.submission.student.email} - {self.percentage}%"

    def save(self, *args, **kwargs):
        self.percentage = (self.score / self.total_marks *
                           100) if self.total_marks > 0 else 0
        self.passed = self.percentage >= float(
            self.submission.exam.pass_percentage)
        super().save(*args, **kwargs)


class PerformanceAnalytics(models.Model):
    """
    Aggregated performance data per student per subject.
    """
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='performance_analytics'
    )
    subject = models.ForeignKey(
        Subject, on_delete=models.CASCADE, related_name='analytics')
    grade = models.ForeignKey(
        Grade, on_delete=models.SET_NULL, null=True, related_name='performance_analytics')

    # Statistics
    average_score = models.DecimalField(
        max_digits=5, decimal_places=2, default=0)
    highest_score = models.DecimalField(
        max_digits=5, decimal_places=2, default=0)
    lowest_score = models.DecimalField(
        max_digits=5, decimal_places=2, default=0)

    exams_taken = models.PositiveIntegerField(default=0)
    exams_passed = models.PositiveIntegerField(default=0)

    total_time_spent = models.PositiveIntegerField(
        default=0, help_text="Total seconds spent")
    average_time_per_exam = models.PositiveIntegerField(default=0)

    # Difficulty performance (JSON)
    difficulty_performance = models.JSONField(
        default=dict,
        blank=True,
        help_text="{'easy': 85.5, 'medium': 72.3, 'hard': 60.0}"
    )

    # Trend
    recent_trend = models.CharField(
        max_length=20,
        choices=(
            ('improving', 'Improving'),
            ('declining', 'Declining'),
            ('stable', 'Stable'),
        ),
        default='stable'
    )
    trend_percentage = models.DecimalField(
        max_digits=5, decimal_places=2, default=0)

    # Rankings
    subject_rank = models.PositiveIntegerField(null=True, blank=True)
    class_rank = models.PositiveIntegerField(null=True, blank=True)

    last_updated = models.DateTimeField(auto_now=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'performance_analytics'
        unique_together = ('student', 'subject')
        indexes = [
            models.Index(fields=['student', 'subject']),
        ]

    def __str__(self):
        return f"{self.student.email} - {self.subject.name}: {self.average_score}%"


class ExamReview(models.Model):
    """
    Allows students to review completed exams.
    """
    exam = models.ForeignKey(
        Exam, on_delete=models.CASCADE, related_name='reviews')
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='exam_reviews'
    )

    can_view_questions = models.BooleanField(default=True)
    can_view_correct_answers = models.BooleanField(default=True)
    can_view_explanations = models.BooleanField(default=True)

    review_available_from = models.DateTimeField(null=True, blank=True)
    review_expires_at = models.DateTimeField(null=True, blank=True)

    is_accessed = models.BooleanField(default=False)
    accessed_at = models.DateTimeField(null=True, blank=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'exam_reviews'
        unique_together = ('exam', 'student')

    def __str__(self):
        return f"Review access: {self.student.email} - {self.exam.title}"


class ExamAttempt(models.Model):
    """
    Tracks specific instances of an exam attempt.
    """
    STATUS_CHOICES = (
        ('in_progress', 'In Progress'),
        ('completed', 'Completed'),
        ('abandoned', 'Abandoned'),
    )

    student = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='exam_attempts')
    exam = models.ForeignKey(
        Exam, on_delete=models.CASCADE, related_name='attempts')
    attempt_number = models.PositiveIntegerField(default=1)
    
    start_time = models.DateTimeField(auto_now_add=True)
    end_time = models.DateTimeField(null=True, blank=True)
    
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='in_progress')
    score = models.DecimalField(max_digits=5, decimal_places=2, null=True, blank=True)

    class Meta:
        db_table = 'exam_attempts'
        ordering = ['-start_time']
        unique_together = ('student', 'exam', 'attempt_number')

    def __str__(self):
        return f"{self.student.email} - {self.exam.title} (Attempt {self.attempt_number})"


class Leaderboard(models.Model):
    """
    Tracks high scores and rankings per exam or subject.
    """
    exam = models.ForeignKey(
        Exam, on_delete=models.CASCADE, related_name='leaderboard_entries', null=True, blank=True)
    subject = models.ForeignKey(
        Subject, on_delete=models.CASCADE, related_name='leaderboard_entries', null=True, blank=True)
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='leaderboard_entries')
    
    score = models.DecimalField(max_digits=5, decimal_places=2)
    completion_time_seconds = models.PositiveIntegerField(help_text="Used for tie-breaking")
    rank = models.PositiveIntegerField(null=True, blank=True)
    
    achieved_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'exam_leaderboards'
        ordering = ['-score', 'completion_time_seconds']
        indexes = [
            models.Index(fields=['exam', '-score', 'completion_time_seconds']),
            models.Index(fields=['subject', '-score', 'completion_time_seconds']),
        ]

    def __str__(self):
        context = self.exam.title if self.exam else (self.subject.name if self.subject else "Global")
        return f"Rank {self.rank}: {self.student.email} - {context} ({self.score}%)"
