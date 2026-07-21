from django.db import models
from django.conf import settings


class University(models.Model):
    """
    University/Institution information.
    """
    UNIVERSITY_TYPE_CHOICES = (
        ('public', 'Public'),
        ('private', 'Private'),
        ('government', 'Government'),
        ('international', 'International'),
    )

    name = models.CharField(max_length=255)
    short_name = models.CharField(max_length=50, blank=True, null=True)
    code = models.CharField(max_length=20, unique=True, blank=True, null=True)

    type = models.CharField(max_length=20, choices=UNIVERSITY_TYPE_CHOICES)

    # Location
    location = models.CharField(max_length=255)
    city = models.CharField(max_length=100)
    region = models.CharField(max_length=100, blank=True, null=True)
    country = models.CharField(max_length=100, default='Default Country')

    # Contact
    website = models.URLField(blank=True, null=True)
    email = models.EmailField(blank=True, null=True)
    phone = models.CharField(max_length=20, blank=True, null=True)

    # Description
    description = models.TextField(blank=True, null=True)
    history = models.TextField(blank=True, null=True)

    # Rankings
    national_rank = models.PositiveIntegerField(null=True, blank=True)
    international_rank = models.PositiveIntegerField(null=True, blank=True)

    # Media
    logo = models.ImageField(
        upload_to='universities/logos/', blank=True, null=True)
    cover_image = models.ImageField(
        upload_to='universities/covers/', blank=True, null=True)

    # Stats
    founded_year = models.PositiveIntegerField(blank=True, null=True)
    total_students = models.PositiveIntegerField(default=0)
    acceptance_rate = models.DecimalField(
        max_digits=5,
        decimal_places=2,
        blank=True,
        null=True,
        help_text="Percentage"
    )

    # Settings
    is_active = models.BooleanField(default=True)
    is_verified = models.BooleanField(default=False)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'universities'
        ordering = ['name']
        indexes = [
            models.Index(fields=['city', 'type']),
            models.Index(fields=['national_rank']),
        ]

    def __str__(self):
        return self.name


class UniversityCampus(models.Model):
    """
    Multiple campuses for a single university.
    """
    university = models.ForeignKey(
        University,
        on_delete=models.CASCADE,
        related_name='campuses'
    )
    name = models.CharField(max_length=255)

    # Location
    city = models.CharField(max_length=100)
    address = models.TextField()
    coordinates = models.CharField(
        max_length=100,
        blank=True,
        null=True,
        help_text="latitude,longitude"
    )

    # Contact
    phone = models.CharField(max_length=20, blank=True, null=True)
    email = models.EmailField(blank=True, null=True)

    is_main = models.BooleanField(default=False)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"{self.university.name} - {self.name}"


class Program(models.Model):
    """
    Academic programs offered by universities.
    """
    DEGREE_TYPE_CHOICES = (
        ('associate', 'Associate Degree'),
        ('bachelor', "Bachelor's Degree"),
        ('master', "Master's Degree"),
        ('doctoral', 'Doctoral/PhD'),
        ('diploma', 'Diploma'),
        ('certificate', 'Certificate'),
        ('professional', 'Professional'),
    )

    university = models.ForeignKey(
        University,
        on_delete=models.CASCADE,
        related_name='programs'
    )
    campus = models.ForeignKey(
        UniversityCampus,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='programs'
    )

    name = models.CharField(max_length=255)
    short_name = models.CharField(max_length=50, blank=True, null=True)
    code = models.CharField(max_length=50, blank=True, null=True)

    degree_type = models.CharField(max_length=20, choices=DEGREE_TYPE_CHOICES)
    field_of_study = models.CharField(max_length=255)

    description = models.TextField(blank=True, null=True)
    curriculum = models.TextField(blank=True, null=True)

    # Duration and credits
    duration_years = models.DecimalField(max_digits=3, decimal_places=1)
    total_credits = models.PositiveIntegerField(blank=True, null=True)

    # Language
    language = models.CharField(max_length=50, default='English')

    # Learning mode
    study_mode = models.CharField(
        max_length=20,
        choices=(
            ('full_time', 'Full Time'),
            ('part_time', 'Part Time'),
            ('online', 'Online'),
            ('distance', 'Distance Learning'),
            ('hybrid', 'Hybrid'),
        ),
        default='full_time'
    )

    # Fees
    tuition_fee = models.CharField(max_length=100, blank=True, null=True)
    currency = models.CharField(max_length=10, default='USD')

    # Capacity
    seats_available = models.PositiveIntegerField(default=0)
    applicants_count = models.PositiveIntegerField(default=0)

    # Settings
    is_active = models.BooleanField(default=True)
    is_popular = models.BooleanField(default=False)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'programs'
        ordering = ['name']
        indexes = [
            models.Index(fields=['university', 'degree_type']),
            models.Index(fields=['field_of_study']),
        ]

    def __str__(self):
        return f"{self.name} at {self.university.name}"


class AdmissionRequirement(models.Model):
    """
    Requirements for program admission.
    """
    TYPE_CHOICES = (
        ('subject_score', 'Subject Score Requirement'),
        ('overall_score', 'Overall Score Requirement'),
        ('document', 'Document Required'),
        ('test_score', 'Standardized Test Score'),
        ('other', 'Other Requirement'),
    )

    program = models.ForeignKey(
        Program,
        on_delete=models.CASCADE,
        related_name='requirements'
    )

    requirement_type = models.CharField(max_length=20, choices=TYPE_CHOICES)

    # For score requirements
    subject_name = models.CharField(max_length=100, blank=True, null=True)
    subject_code = models.CharField(max_length=50, blank=True, null=True)
    minimum_score = models.DecimalField(
        max_digits=5,
        decimal_places=2,
        blank=True,
        null=True,
        help_text="Minimum required percentage"
    )

    # For test scores
    test_name = models.CharField(
        max_length=50,
        blank=True,
        null=True,
        help_text="e.g., SAT, ACT, GRE, IELTS"
    )
    test_minimum = models.DecimalField(
        max_digits=5, decimal_places=2, blank=True, null=True)

    # For documents/other
    requirement_text = models.TextField(blank=True, null=True)
    is_mandatory = models.BooleanField(default=True)

    order = models.PositiveIntegerField(default=0)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'admission_requirements'
        ordering = ['order']

    def __str__(self):
        return f"{self.program.name} - {self.requirement_type}"


class UniversityApplication(models.Model):
    """
    Student applications to universities/programs.
    """
    STATUS_CHOICES = (
        ('draft', 'Draft'),
        ('submitted', 'Submitted'),
        ('under_review', 'Under Review'),
        ('interview', 'Interview Scheduled'),
        ('accepted', 'Accepted'),
        ('rejected', 'Rejected'),
        ('waitlisted', 'Waitlisted'),
        ('withdrawn', 'Withdrawn'),
    )

    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='university_applications'
    )
    program = models.ForeignKey(
        Program,
        on_delete=models.CASCADE,
        related_name='applications'
    )

    # Status
    status = models.CharField(
        max_length=20, choices=STATUS_CHOICES, default='draft')

    # Academic info at time of application
    current_grade = models.CharField(max_length=50, blank=True, null=True)
    gpa = models.DecimalField(
        max_digits=4, decimal_places=2, blank=True, null=True)
    exam_score = models.CharField(max_length=50, blank=True, null=True)

    # Application data
    personal_statement = models.TextField(blank=True, null=True)
    supporting_documents = models.JSONField(
        default=list,
        blank=True,
        help_text="List of uploaded document URLs"
    )

    # Key dates
    applied_at = models.DateTimeField(auto_now_add=True)
    submitted_at = models.DateTimeField(null=True, blank=True)
    decision_date = models.DateField(null=True, blank=True)

    # Decision
    decision_letter = models.TextField(blank=True, null=True)
    decision_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='application_decisions'
    )

    # Notes
    internal_notes = models.TextField(blank=True, null=True)
    is_priority = models.BooleanField(default=False)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'university_applications'
        ordering = ['-applied_at']
        indexes = [
            models.Index(fields=['student', 'status']),
            models.Index(fields=['program', 'status']),
        ]

    def __str__(self):
        return f"{self.student.email} - {self.program.name}"

    @property
    def is_pending(self):
        return self.status in ['draft', 'submitted', 'under_review', 'interview']


class ApplicationDocument(models.Model):
    """
    Individual documents for university applications.
    """
    DOCUMENT_TYPE_CHOICES = (
        ('transcript', 'Academic Transcript'),
        ('certificate', 'Certificate'),
        ('id_proof', 'ID Proof'),
        ('photo', 'Passport Photo'),
        ('recommendation', 'Recommendation Letter'),
        ('personal_statement', 'Personal Statement'),
        ('test_score', 'Test Score Report'),
        ('other', 'Other'),
    )

    application = models.ForeignKey(
        UniversityApplication,
        on_delete=models.CASCADE,
        related_name='documents'
    )

    document_type = models.CharField(
        max_length=30, choices=DOCUMENT_TYPE_CHOICES)
    title = models.CharField(max_length=255)
    file = models.FileField(upload_to='applications/documents/')

    is_verified = models.BooleanField(default=False)
    verified_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True
    )
    verified_at = models.DateTimeField(null=True, blank=True)

    uploaded_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'application_documents'

    def __str__(self):
        return f"{self.application.student.email} - {self.title}"


class UniversityNews(models.Model):
    """
    News and announcements from universities.
    """
    university = models.ForeignKey(
        University,
        on_delete=models.CASCADE,
        related_name='news'
    )

    title = models.CharField(max_length=255)
    content = models.TextField()

    news_type = models.CharField(
        max_length=20,
        choices=(
            ('announcement', 'Announcement'),
            ('event', 'Event'),
            ('admission', 'Admission'),
            ('scholarship', 'Scholarship'),
            ('general', 'General'),
        ),
        default='general'
    )

    image = models.ImageField(
        upload_to='university/news/', blank=True, null=True)

    is_published = models.BooleanField(default=True)
    is_featured = models.BooleanField(default=False)

    published_at = models.DateTimeField(null=True, blank=True)
    expires_at = models.DateTimeField(null=True, blank=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'university_news'
        ordering = ['-published_at']

    def __str__(self):
        return self.title
