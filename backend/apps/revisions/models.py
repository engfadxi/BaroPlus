from django.db import models
from django.conf import settings


class Subject(models.Model):
    subject_id = models.AutoField(primary_key=True)
    subject_name = models.CharField(max_length=150)
    description = models.TextField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'revision_subjects'
        verbose_name = 'Subject'
        verbose_name_plural = 'Subjects'
        ordering = ['subject_name']

    def __str__(self):
        return self.subject_name


class Topic(models.Model):
    topic_id = models.AutoField(primary_key=True)
    subject = models.ForeignKey(Subject, on_delete=models.CASCADE, related_name='topics')
    topic_name = models.CharField(max_length=150)
    description = models.TextField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'revision_topics'
        verbose_name = 'Topic'
        verbose_name_plural = 'Topics'
        ordering = ['topic_name']

    def __str__(self):
        return f"{self.subject.subject_name} → {self.topic_name}"


class RevisionMaterial(models.Model):
    material_id = models.AutoField(primary_key=True)
    subject = models.ForeignKey(Subject, on_delete=models.CASCADE, related_name='materials')
    topic = models.ForeignKey(Topic, on_delete=models.CASCADE, related_name='materials')
    title = models.CharField(max_length=250)
    content = models.TextField(blank=True, null=True)
    pdf_file = models.FileField(upload_to='revision/pdfs/', blank=True, null=True)
    video_url = models.URLField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'revision_materials'
        verbose_name = 'Revision Material'
        verbose_name_plural = 'Revision Materials'
        ordering = ['-created_at']

    def __str__(self):
        return self.title


class RevisionQuestion(models.Model):
    DIFFICULTY_CHOICES = [
        ('easy', 'Easy'),
        ('medium', 'Medium'),
        ('hard', 'Hard'),
    ]
    ANSWER_CHOICES = [
        ('A', 'A'),
        ('B', 'B'),
        ('C', 'C'),
        ('D', 'D'),
    ]

    question_id = models.AutoField(primary_key=True)
    topic = models.ForeignKey(Topic, on_delete=models.CASCADE, related_name='revision_questions')
    question_text = models.TextField()
    option_a = models.CharField(max_length=500)
    option_b = models.CharField(max_length=500)
    option_c = models.CharField(max_length=500)
    option_d = models.CharField(max_length=500)
    correct_answer = models.CharField(max_length=1, choices=ANSWER_CHOICES)
    explanation = models.TextField(blank=True, null=True)
    difficulty = models.CharField(max_length=10, choices=DIFFICULTY_CHOICES, default='medium')
    year = models.IntegerField(blank=True, null=True, help_text='Exam year this question appeared in')
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'revision_questions'
        verbose_name = 'Revision Question'
        verbose_name_plural = 'Revision Questions'
        ordering = ['-created_at']

    def __str__(self):
        return f"[{self.difficulty.upper()}] {self.question_text[:60]}..."

    @property
    def correct_option_text(self):
        """Returns the text of the correct answer option."""
        mapping = {'A': self.option_a, 'B': self.option_b, 'C': self.option_c, 'D': self.option_d}
        return mapping.get(self.correct_answer, '')


class RevisionSession(models.Model):
    session_id = models.AutoField(primary_key=True)
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='revision_sessions'
    )
    topic = models.ForeignKey(Topic, on_delete=models.CASCADE, related_name='sessions')
    start_time = models.DateTimeField()
    end_time = models.DateTimeField(blank=True, null=True)
    score = models.IntegerField(default=0)
    total_questions = models.IntegerField(default=0)
    completed = models.BooleanField(default=False)

    class Meta:
        db_table = 'revision_sessions'
        verbose_name = 'Revision Session'
        verbose_name_plural = 'Revision Sessions'
        ordering = ['-start_time']

    def __str__(self):
        return f"{self.student.email} — {self.topic.topic_name} ({'Done' if self.completed else 'In Progress'})"

    @property
    def accuracy(self):
        return round((self.score / self.total_questions) * 100, 1) if self.total_questions > 0 else 0


class RevisionAnswer(models.Model):
    answer_id = models.AutoField(primary_key=True)
    session = models.ForeignKey(RevisionSession, on_delete=models.CASCADE, related_name='answers')
    question = models.ForeignKey(RevisionQuestion, on_delete=models.CASCADE, related_name='answers')
    selected_answer = models.CharField(max_length=1, choices=RevisionQuestion.ANSWER_CHOICES)
    is_correct = models.BooleanField(default=False)
    submitted_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'revision_answers'
        verbose_name = 'Revision Answer'
        verbose_name_plural = 'Revision Answers'
        ordering = ['submitted_at']

    def __str__(self):
        return f"Q{self.question_id} → {self.selected_answer} ({'✓' if self.is_correct else '✗'})"


class RevisionSettings(models.Model):
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='revision_settings'
    )
    default_mode = models.CharField(max_length=20, default='Smart Mix')
    session_length_mins = models.IntegerField(default=15)
    default_difficulty = models.CharField(max_length=20, default='Adaptive')
    smart_reminders = models.BooleanField(default=True)
    ai_nudge_frequency = models.FloatField(default=0.7)
    daily_goal_mins = models.IntegerField(default=20)
    enable_tts = models.BooleanField(default=False)
    high_contrast_mode = models.BooleanField(default=False)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'revision_settings'
        verbose_name = 'Revision Settings'
        verbose_name_plural = 'Revision Settings'

    def __str__(self):
        return f"Settings — {self.user.email}"


class StudyPlan(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='study_plans')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    is_active = models.BooleanField(default=True)
    
    # Static info from UI that could be dynamically calculated later
    total_tasks_mock = models.IntegerField(default=18)
    base_completed_mock = models.IntegerField(default=10)

    class Meta:
        db_table = 'revision_study_plans'
        verbose_name = 'Study Plan'
        verbose_name_plural = 'Study Plans'

    def __str__(self):
        return f"Study Plan for {self.user.email}"

    @property
    def progress(self):
        # dynamic progress based on tasks
        total_milestone_tasks = StudyPlanTask.objects.filter(milestone__plan=self).count()
        completed_milestone_tasks = StudyPlanTask.objects.filter(milestone__plan=self, is_completed=True).count()
        return completed_milestone_tasks


class StudyPlanMilestone(models.Model):
    plan = models.ForeignKey(StudyPlan, on_delete=models.CASCADE, related_name='milestones')
    title = models.CharField(max_length=200)
    description = models.TextField(blank=True)
    badge_text = models.CharField(max_length=50)
    badge_bg_hex = models.CharField(max_length=10, default='#E0E7FF')
    badge_text_hex = models.CharField(max_length=10, default='#4F46E5')
    
    icon_name = models.CharField(max_length=50, default='functions')
    icon_bg_hex = models.CharField(max_length=10, default='#1E3A8A')
    icon_color_hex = models.CharField(max_length=10, default='#FFFFFF')
    
    is_faded = models.BooleanField(default=False)
    order = models.IntegerField(default=0)

    class Meta:
        db_table = 'revision_study_plan_milestones'
        ordering = ['order', 'id']
        verbose_name = 'Study Plan Milestone'
        verbose_name_plural = 'Study Plan Milestones'

    def __str__(self):
        return self.title


class StudyPlanTask(models.Model):
    milestone = models.ForeignKey(StudyPlanMilestone, on_delete=models.CASCADE, related_name='tasks')
    title = models.CharField(max_length=250)
    is_completed = models.BooleanField(default=False)
    order = models.IntegerField(default=0)

    class Meta:
        db_table = 'revision_study_plan_tasks'
        ordering = ['order', 'id']
        verbose_name = 'Study Plan Task'
        verbose_name_plural = 'Study Plan Tasks'

    def __str__(self):
        return f"{self.title} [{'✓' if self.is_completed else ' '}]"
