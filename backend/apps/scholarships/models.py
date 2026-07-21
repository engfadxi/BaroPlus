from django.db import models
from django.conf import settings


class ScholarshipProvider(models.Model):
    """
    Organizations that provide scholarships.
    """
    PROVIDER_TYPE_CHOICES = (
        ('government', 'Government'),
        ('university', 'University'),
        ('corporate', 'Corporate'),
        ('foundation', 'Foundation'),
        ('ngo', 'NGO'),
        ('individual', 'Individual'),
    )

    name = models.CharField(max_length=255)
    short_name = models.CharField(max_length=50, blank=True, null=True)
    code = models.CharField(max_length=50, unique=True, blank=True, null=True)

    type = models.CharField(max_length=20, choices=PROVIDER_TYPE_CHOICES)

    # Contact
    description = models.TextField(blank=True, null=True)
    logo = models.ImageField(
        upload_to='providers/logos/', blank=True, null=True)

    website = models.URLField(blank=True, null=True)
    email = models.EmailField(blank=True, null=True)
    phone = models.CharField(max_length=20, blank=True, null=True)
    address = models.TextField(blank=True, null=True)

    # Social
    social_links = models.JSONField(default=dict, blank=True)

    # Stats
    total_scholarships = models.PositiveIntegerField(default=0)
    total_disbursed = models.CharField(max_length=100, blank=True, null=True)

    # Status
    is_verified = models.BooleanField(default=False)
    is_active = models.BooleanField(default=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'scholarship_providers'
        ordering = ['name']

    def __str__(self):
        return self.name


class Scholarship(models.Model):
    """
    Scholarship opportunities.
    """
    SCHOLARSHIP_TYPE_CHOICES = (
        ('merit', 'Merit-based'),
        ('need', 'Need-based'),
        ('minority', 'Minority'),
        ('disability', 'Disability'),
        ('sports', 'Sports'),
        ('arts', 'Arts'),
        ('research', 'Research'),
        ('international', 'International'),
        ('women', 'Women in STEM'),
        ('community', 'Community Service'),
    )

    RENEWAL_CHOICES = (
        ('none', 'One-time Award'),
        ('semester', 'Per Semester'),
        ('yearly', 'Per Year'),
        ('maintain', 'Maintain GPA'),
    )

    provider = models.ForeignKey(
        ScholarshipProvider,
        on_delete=models.CASCADE,
        related_name='scholarships'
    )

    title = models.CharField(max_length=255)
    slug = models.SlugField(max_length=255, unique=True, blank=True, null=True)
    code = models.CharField(max_length=50, unique=True, blank=True, null=True)

    type = models.CharField(max_length=20, choices=SCHOLARSHIP_TYPE_CHOICES)

    description = models.TextField()
    benefits = models.TextField(help_text="What the scholarship covers")
    requirements = models.TextField()

    # Funding
    amount = models.DecimalField(
        max_digits=15, decimal_places=2, blank=True, null=True)
    currency = models.CharField(max_length=10, default='USD')
    amount_type = models.CharField(
        max_length=20,
        choices=(
            ('fixed', 'Fixed Amount'),
            ('full', 'Full Coverage'),
            ('partial', 'Partial'),
            ('varies', 'Varies'),
        ),
        default='varies'
    )

    # Award details
    number_of_awards = models.PositiveIntegerField(
        default=1, blank=True, null=True)
    renewal_type = models.CharField(
        max_length=20, choices=RENEWAL_CHOICES, default='none')
    renewal_gpa = models.DecimalField(
        max_digits=3, decimal_places=2, blank=True, null=True)

    # Eligibility
    eligibility_criteria = models.JSONField(
        default=dict,
        help_text="Flexible JSON: {'min_gpa': 3.0, 'grade_levels': ['secondary', 'university']}"
    )

    # Target demographics
    target_programs = models.JSONField(default=list, blank=True)
    target_countries = models.JSONField(default=list, blank=True)
    target_gender = models.CharField(max_length=20, blank=True, null=True)

    # Academic requirements
    min_gpa = models.DecimalField(
        max_digits=3, decimal_places=2, blank=True, null=True)
    required_documents = models.JSONField(
        default=list,
        help_text="['transcript', 'essay', 'recommendation_letter']"
    )

    # Dates
    application_start = models.DateField(blank=True, null=True)
    application_deadline = models.DateField()
    announcement_date = models.DateField(blank=True, null=True)
    disbursement_date = models.DateField(blank=True, null=True)

    # Requirements
    requires_essay = models.BooleanField(default=False)
    requires_interview = models.BooleanField(default=False)
    requires_social_service = models.BooleanField(default=False)

    # Status
    is_active = models.BooleanField(default=True)
    is_featured = models.BooleanField(default=False)
    is_verified = models.BooleanField(default=False)

    # Stats
    views_count = models.PositiveIntegerField(default=0)
    applications_count = models.PositiveIntegerField(default=0)

    # University link
    linked_university = models.ForeignKey(
        'universities.University',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='scholarships'
    )

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'scholarships'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['application_deadline']),
            models.Index(fields=['type', 'is_active']),
        ]

    def __str__(self):
        return self.title

    @property
    def is_open(self):
        from datetime import date
        today = date.today()
        start_ok = self.application_start is None or self.application_start <= today
        return start_ok and self.application_deadline >= today and self.is_active

    @property
    def days_remaining(self):
        from datetime import date
        delta = self.application_deadline - date.today()
        return max(0, delta.days)


class ScholarshipApplication(models.Model):
    """
    Student applications for scholarships.
    """
    STATUS_CHOICES = (
        ('draft', 'Draft'),
        ('submitted', 'Submitted'),
        ('under_review', 'Under Review'),
        ('shortlisted', 'Shortlisted'),
        ('interview', 'Interview'),
        ('accepted', 'Accepted'),
        ('rejected', 'Rejected'),
        ('withdrawn', 'Withdrawn'),
    )

    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='scholarship_applications'
    )
    scholarship = models.ForeignKey(
        Scholarship,
        on_delete=models.CASCADE,
        related_name='applications'
    )

    # Status
    status = models.CharField(
        max_length=20, choices=STATUS_CHOICES, default='draft')

    # Application data
    application_data = models.JSONField(
        default=dict,
        blank=True,
        help_text="Dynamic form data submitted by student"
    )

    # Essays
    essay_responses = models.JSONField(
        default=dict,
        blank=True,
        help_text="{'question_1': 'answer...', 'question_2': 'answer...'}"
    )

    # Documents
    submitted_documents = models.JSONField(
        default=list,
        blank=True,
        help_text="List of uploaded document URLs"
    )

    # Academic info
    current_gpa = models.DecimalField(
        max_digits=3, decimal_places=2, blank=True, null=True)
    current_grade = models.CharField(max_length=50, blank=True, null=True)

    # Financial info
    financial_need_statement = models.TextField(blank=True, null=True)
    estimated_total = models.CharField(max_length=100, blank=True, null=True)

    # Dates
    applied_at = models.DateTimeField(auto_now_add=True)
    submitted_at = models.DateTimeField(null=True, blank=True)
    review_started_at = models.DateTimeField(null=True, blank=True)
    decision_at = models.DateTimeField(null=True, blank=True)

    # Decision
    decision_letter = models.TextField(blank=True, null=True)
    awarded_amount = models.DecimalField(
        max_digits=15, decimal_places=2, blank=True, null=True)
    decision_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='scholarship_decisions'
    )

    # Feedback
    rejection_reason = models.TextField(blank=True, null=True)
    feedback = models.TextField(blank=True, null=True)

    # Priority
    is_priority = models.BooleanField(default=False)
    notes = models.TextField(blank=True, null=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'scholarship_applications'
        ordering = ['-applied_at']
        indexes = [
            models.Index(fields=['student', 'status']),
            models.Index(fields=['scholarship', 'status']),
        ]
        unique_together = ('student', 'scholarship')

    def __str__(self):
        return f"{self.student.email} - {self.scholarship.title}"

    @property
    def is_pending(self):
        return self.status in ['draft', 'submitted', 'under_review', 'shortlisted', 'interview']


class ScholarshipDocument(models.Model):
    """
    Documents submitted with scholarship applications.
    """
    DOCUMENT_TYPE_CHOICES = (
        ('transcript', 'Academic Transcript'),
        ('id_proof', 'ID Proof'),
        ('income_proof', 'Income Certificate'),
        ('essay', 'Essay'),
        ('recommendation', 'Recommendation Letter'),
        ('portfolio', 'Portfolio'),
        ('certificate', 'Achievement Certificate'),
        ('other', 'Other'),
    )

    application = models.ForeignKey(
        ScholarshipApplication,
        on_delete=models.CASCADE,
        related_name='documents'
    )

    document_type = models.CharField(
        max_length=30, choices=DOCUMENT_TYPE_CHOICES)
    title = models.CharField(max_length=255)
    file = models.FileField(upload_to='scholarships/documents/')

    is_verified = models.BooleanField(default=False)
    verified_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True
    )
    verified_at = models.DateTimeField(null=True, blank=True)
    notes = models.TextField(blank=True, null=True)

    uploaded_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'scholarship_documents'

    def __str__(self):
        return f"{self.application.student.email} - {self.title}"


class ScholarshipFavorite(models.Model):
    """
    Saved/bookmarked scholarships by students.
    """
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='favorite_scholarships'
    )
    scholarship = models.ForeignKey(
        Scholarship,
        on_delete=models.CASCADE,
        related_name='favorited_by'
    )

    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'scholarship_favorites'
        unique_together = ('student', 'scholarship')


class ScholarshipEligibilityProfile(models.Model):
    """
    Pre-computed eligibility profiles for students to quickly match scholarships.
    """
    student = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='eligibility_profile'
    )

    # Pre-computed values
    current_gpa = models.DecimalField(
        max_digits=3, decimal_places=2, default=0)
    country = models.CharField(max_length=100, blank=True, null=True)
    gender = models.CharField(max_length=20, blank=True, null=True)

    # Special categories
    has_disability = models.BooleanField(default=False)
    is_minority = models.BooleanField(default=False)
    is_orphan = models.BooleanField(default=False)
    is_single_parent = models.BooleanField(default=False)

    # Skills/achievements
    achievements = models.JSONField(default=list, blank=True)
    extracurricular = models.JSONField(default=list, blank=True)

    # Financial
    household_income = models.CharField(max_length=50, blank=True, null=True)
    financial_need_level = models.CharField(
        max_length=20,
        choices=(
            ('none', 'None'),
            ('low', 'Low'),
            ('medium', 'Medium'),
            ('high', 'High'),
        ),
        default='none'
    )

    last_calculated = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'scholarship_eligibility_profiles'

    def __str__(self):
        return f"Eligibility Profile: {self.student.email}"


class ScholarshipNews(models.Model):
    """
    News and updates about scholarships.
    """
    scholarship = models.ForeignKey(
        Scholarship,
        on_delete=models.CASCADE,
        related_name='news'
    )

    title = models.CharField(max_length=255)
    content = models.TextField()
    news_type = models.CharField(
        max_length=20,
        choices=(
            ('update', 'Update'),
            ('deadline', 'Deadline Change'),
            ('announcement', 'Announcement'),
            ('result', 'Result'),
        ),
        default='update'
    )

    is_published = models.BooleanField(default=True)
    published_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'scholarship_news'
        ordering = ['-published_at']


class VerificationProtocol(models.Model):
    """
    Protocols/Guidelines for verifying scholarship documents.
    """
    file = models.FileField(upload_to='verification_protocols/')
    uploaded_at = models.DateTimeField(auto_now_add=True)
    is_active = models.BooleanField(default=True)

    class Meta:
        db_table = 'verification_protocols'
        ordering = ['-uploaded_at']

    def __str__(self):
        return f"Protocol uploaded on {self.uploaded_at.strftime('%Y-%m-%d')}"
