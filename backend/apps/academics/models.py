from django.db import models
from django.utils.translation import gettext_lazy as _


class School(models.Model):
    """
    Represents educational institutions (Primary, Secondary, University campuses).
    """
    SCHOOL_TYPE_CHOICES = (
        ('primary', 'Primary School'),
        ('secondary', 'Secondary School'),
        ('high_school', 'High School'),
        ('university', 'University'),
        ('college', 'College'),
        ('mixed', 'Mixed'),
    )

    name = models.CharField(max_length=255)
    type = models.CharField(max_length=20, choices=SCHOOL_TYPE_CHOICES)
    code = models.CharField(max_length=50, unique=True, blank=True, null=True)

    # Location
    city = models.CharField(max_length=100)
    region = models.CharField(max_length=100, blank=True, null=True)
    country = models.CharField(max_length=100, default='Default Country')
    address = models.TextField()
    postal_code = models.CharField(max_length=20, blank=True, null=True)

    # Contact
    phone = models.CharField(max_length=20, blank=True, null=True)
    email = models.EmailField(blank=True, null=True)
    website = models.URLField(blank=True, null=True)

    # Metadata
    is_active = models.BooleanField(default=True)
    is_verified = models.BooleanField(default=False)

    # Admin
    admin = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='managed_schools'
    )

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'schools'
        ordering = ['name']
        indexes = [
            models.Index(fields=['city']),
            models.Index(fields=['type']),
        ]

    def __str__(self):
        return f"{self.name} ({self.city})"


class Grade(models.Model):
    """
    Represents grade levels within the academic structure.
    Supports Primary, Secondary, and University levels.
    """
    LEVEL_CHOICES = (
        ('primary', 'Primary School'),
        ('secondary', 'Secondary School'),
        ('university', 'University'),
    )

    # e.g., "Grade 8", "Year 1", "First Year"
    name = models.CharField(max_length=50)
    level = models.CharField(max_length=20, choices=LEVEL_CHOICES)
    order = models.PositiveIntegerField(default=0)  # For sorting within level

    # Academic year info
    academic_year = models.CharField(max_length=20, blank=True, null=True)

    # School association
    school = models.ForeignKey(
        School,
        on_delete=models.CASCADE,
        related_name='grades',
        null=True,
        blank=True
    )

    description = models.TextField(blank=True, null=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'grades'
        ordering = ['level', 'order', 'name']
        indexes = [
            models.Index(fields=['level']),
        ]
        verbose_name_plural = 'Grades'

    def __str__(self):
        return f"{self.name} ({self.level})"


class Subject(models.Model):
    """
    Represents academic subjects tied to specific grades.
    """
    name = models.CharField(max_length=100)
    code = models.CharField(max_length=50, blank=True, null=True)
    description = models.TextField(blank=True, null=True)

    # Relationships
    grade = models.ForeignKey(
        Grade, on_delete=models.CASCADE, related_name='subjects')

    # Optional: Parent subject for hierarchical structure
    parent_subject = models.ForeignKey(
        'self',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='sub_topics'
    )

    # Metadata
    is_core = models.BooleanField(default=False)
    is_active = models.BooleanField(default=True)
    credits = models.PositiveIntegerField(default=1)

    # Color for UI
    color = models.CharField(max_length=7, default='#3B82F6')  # Hex color

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'subjects'
        ordering = ['name']
        verbose_name_plural = 'Subjects'
        indexes = [
            models.Index(fields=['grade']),
        ]

    def __str__(self):
        return f"{self.name} - {self.grade.name}"

    @property
    def question_count(self):
        return self.questions.count()

    @property
    def exam_count(self):
        return self.exams.filter(is_published=True).count()


class SubjectPrerequisite(models.Model):
    """
    Defines prerequisite relationships between subjects.
    A student must complete prerequisites before enrolling in a subject.
    """
    subject = models.ForeignKey(
        Subject, on_delete=models.CASCADE, related_name='prerequisites')
    prerequisite = models.ForeignKey(
        Subject, on_delete=models.CASCADE, related_name='required_for')
    minimum_grade = models.CharField(
        max_length=10, blank=True, null=True)  # e.g., "C" or "60%"

    class Meta:
        db_table = 'subject_prerequisites'
        unique_together = ('subject', 'prerequisite')

    def __str__(self):
        return f"{self.prerequisite.name} is prerequisite for {self.subject.name}"


class ClassSection(models.Model):
    """
    Represents sections within a grade (e.g., Section A, Section B).
    """
    name = models.CharField(max_length=50)
    grade = models.ForeignKey(
        Grade, on_delete=models.CASCADE, related_name='sections')
    school = models.ForeignKey(
        School, on_delete=models.CASCADE, related_name='sections')

    # Class teacher
    teacher = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='teaching_sections'
    )

    capacity = models.PositiveIntegerField(default=40)
    room_number = models.CharField(max_length=20, blank=True, null=True)
    schedule = models.TextField(blank=True, null=True)

    is_active = models.BooleanField(default=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'class_sections'
        unique_together = ('name', 'grade', 'school')

    def __str__(self):
        return f"{self.name} - {self.grade.name}"

    @property
    def current_enrollment(self):
        return self.enrollments.filter(is_active=True).count()


class StudentEnrollment(models.Model):
    """
    Tracks student enrollment in specific sections and grades.
    """
    student = models.ForeignKey(
        'accounts.User', on_delete=models.CASCADE, related_name='enrollments')
    section = models.ForeignKey(
        ClassSection, on_delete=models.CASCADE, related_name='enrollments')
    grade = models.ForeignKey(
        Grade, on_delete=models.CASCADE, related_name='enrollments')
    school = models.ForeignKey(
        School, on_delete=models.CASCADE, related_name='enrollments')

    # Status
    is_active = models.BooleanField(default=True)
    enrolled_at = models.DateTimeField(auto_now_add=True)
    dropped_at = models.DateTimeField(blank=True, null=True)

    # Academic year
    academic_year = models.CharField(max_length=20)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'student_enrollments'
        unique_together = ('student', 'section', 'academic_year')
        indexes = [
            models.Index(fields=['student', 'academic_year']),
            models.Index(fields=['section', 'is_active']),
        ]

    def __str__(self):
        return f"{self.student.email} - {self.section.name}"


class AcademicYear(models.Model):
    """
    Defines academic years for institutional tracking.
    """
    name = models.CharField(max_length=20)  # e.g., "2025-2026"
    start_date = models.DateField()
    end_date = models.DateField()
    is_current = models.BooleanField(default=False)
    is_active = models.BooleanField(default=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'academic_years'
        ordering = ['-start_date']

    def __str__(self):
        return self.name
