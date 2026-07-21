from django.db import models
from django.conf import settings
from django.utils.text import slugify


class StudyGroup(models.Model):
    """
    Study groups for collaborative learning.
    """
    PRIVACY_CHOICES = (
        ('public', 'Public'),
        ('private', 'Private'),
        ('invite_only', 'Invite Only'),
    )

    name = models.CharField(max_length=255)
    slug = models.SlugField(max_length=255, unique=True, blank=True)
    description = models.TextField()

    # Subject focus
    subject = models.ForeignKey(
        'academics.Subject',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='study_groups'
    )
    grade = models.ForeignKey(
        'academics.Grade',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='study_groups'
    )

    # Creator
    creator = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='created_groups'
    )

    # Members
    members = models.ManyToManyField(
        settings.AUTH_USER_MODEL,
        through='GroupMembership',
        through_fields=('group', 'user'),
        related_name='study_groups'
    )

    # Settings
    privacy = models.CharField(
        max_length=20, choices=PRIVACY_CHOICES, default='public')
    max_members = models.PositiveIntegerField(default=20)
    is_active = models.BooleanField(default=True)

    # Stats
    total_posts = models.PositiveIntegerField(default=0)
    total_discussions = models.PositiveIntegerField(default=0)

    # Settings
    allow_file_sharing = models.BooleanField(default=True)
    allow_mentor_posts = models.BooleanField(default=True)

    # Invite code
    invite_code = models.CharField(
        max_length=20, blank=True, null=True, unique=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'study_groups'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['subject']),
            models.Index(fields=['privacy', 'is_active']),
        ]

    def __str__(self):
        return self.name

    def save(self, *args, **kwargs):
        if not self.slug:
            self.slug = slugify(self.name)
        super().save(*args, **kwargs)

    @property
    def member_count(self):
        return self.memberships.filter(is_active=True).count()

    @property
    def is_full(self):
        return self.member_count >= self.max_members


class GroupMembership(models.Model):
    """
    Member relationship with study groups.
    """
    ROLE_CHOICES = (
        ('admin', 'Admin'),
        ('moderator', 'Moderator'),
        ('member', 'Member'),
    )

    group = models.ForeignKey(
        StudyGroup,
        on_delete=models.CASCADE,
        related_name='memberships'
    )
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='group_memberships'
    )

    role = models.CharField(
        max_length=20, choices=ROLE_CHOICES, default='member')
    is_active = models.BooleanField(default=True)

    joined_at = models.DateTimeField(auto_now_add=True)
    invited_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='group_invitations_sent'
    )

    class Meta:
        db_table = 'group_memberships'
        unique_together = ('group', 'user')

    def __str__(self):
        return f"{self.user.email} - {self.group.name} ({self.role})"


class GroupInvitation(models.Model):
    """
    Invitations to join study groups.
    """
    STATUS_CHOICES = (
        ('pending', 'Pending'),
        ('accepted', 'Accepted'),
        ('rejected', 'Rejected'),
        ('expired', 'Expired'),
    )

    group = models.ForeignKey(
        StudyGroup,
        on_delete=models.CASCADE,
        related_name='invitations'
    )
    inviter = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='group_invitations'
    )
    invitee = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='received_invitations'
    )

    status = models.CharField(
        max_length=20, choices=STATUS_CHOICES, default='pending')
    message = models.TextField(blank=True, null=True)

    created_at = models.DateTimeField(auto_now_add=True)
    responded_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = 'group_invitations'
        unique_together = ('group', 'invitee')


class Discussion(models.Model):
    """
    Discussion threads within study groups.
    """
    THREAD_TYPE_CHOICES = (
        ('general', 'General'),
        ('question', 'Question'),
        ('resource', 'Resource'),
        ('announcement', 'Announcement'),
    )

    group = models.ForeignKey(
        StudyGroup,
        on_delete=models.CASCADE,
        related_name='discussions'
    )
    author = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='discussions'
    )

    title = models.CharField(max_length=255)
    content = models.TextField()

    thread_type = models.CharField(
        max_length=20,
        choices=THREAD_TYPE_CHOICES,
        default='general'
    )

    # Attachments
    attachments = models.JSONField(
        default=list,
        blank=True,
        help_text="List of file URLs"
    )

    # Status
    is_pinned = models.BooleanField(default=False)
    is_locked = models.BooleanField(default=False)
    is_deleted = models.BooleanField(default=False)

    # Engagement
    views = models.PositiveIntegerField(default=0)
    likes = models.PositiveIntegerField(default=0)
    reply_count = models.PositiveIntegerField(default=0)

    # Tags
    tags = models.JSONField(default=list, blank=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'discussions'
        ordering = ['-is_pinned', '-created_at']
        indexes = [
            models.Index(fields=['group', 'thread_type']),
            models.Index(fields=['author']),
        ]

    def __str__(self):
        return self.title


class Comment(models.Model):
    """
    Comments/replies on discussions.
    """
    discussion = models.ForeignKey(
        Discussion,
        on_delete=models.CASCADE,
        related_name='comments'
    )
    parent = models.ForeignKey(
        'self',
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name='replies'
    )
    author = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE
    )

    content = models.TextField()

    # Attachments
    attachments = models.JSONField(default=list, blank=True)

    # Status
    is_deleted = models.BooleanField(default=False)
    is_pinned = models.BooleanField(default=False)

    # Engagement
    likes = models.PositiveIntegerField(default=0)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'comments'
        ordering = ['is_pinned', 'created_at']
        indexes = [
            models.Index(fields=['discussion']),
        ]

    def __str__(self):
        return f"Comment by {self.author.email} on {self.discussion.title[:30]}..."

    @property
    def is_reply(self):
        return self.parent is not None


class Mentorship(models.Model):
    """
    Mentorship relationships between users.
    """
    STATUS_CHOICES = (
        ('pending', 'Pending'),
        ('accepted', 'Accepted'),
        ('rejected', 'Rejected'),
        ('completed', 'Completed'),
        ('cancelled', 'Cancelled'),
    )

    mentor = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='mentoring_sessions'
    )
    mentee = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='mentor_sessions'
    )

    subject = models.ForeignKey(
        'academics.Subject',
        on_delete=models.CASCADE,
        related_name='mentorships'
    )

    # Details
    status = models.CharField(
        max_length=20, choices=STATUS_CHOICES, default='pending')
    goals = models.TextField(blank=True, null=True)
    notes = models.TextField(blank=True, null=True)

    # Meeting
    meeting_schedule = models.JSONField(
        default=dict,
        blank=True,
        help_text="{'day': 'Monday', 'time': '14:00', 'duration': 60}"
    )
    meeting_link = models.URLField(blank=True, null=True)

    # Progress
    sessions_completed = models.PositiveIntegerField(default=0)
    total_hours = models.DecimalField(
        max_digits=5, decimal_places=2, default=0)

    # Feedback
    mentor_rating = models.PositiveIntegerField(null=True, blank=True)
    mentee_rating = models.PositiveIntegerField(null=True, blank=True)

    # Dates
    started_at = models.DateTimeField(null=True, blank=True)
    completed_at = models.DateTimeField(null=True, blank=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'mentorships'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['mentor', 'status']),
            models.Index(fields=['mentee', 'status']),
        ]

    def __str__(self):
        return f"Mentor: {self.mentor.email} - Mentee: {self.mentee.email}"


class MentorshipSession(models.Model):
    """
    Individual mentorship sessions.
    """
    mentorship = models.ForeignKey(
        Mentorship,
        on_delete=models.CASCADE,
        related_name='sessions'
    )

    scheduled_at = models.DateTimeField()
    duration_minutes = models.PositiveIntegerField(default=60)
    topic = models.CharField(max_length=255)
    notes = models.TextField(blank=True, null=True)

    # Status
    status = models.CharField(
        max_length=20,
        choices=(
            ('scheduled', 'Scheduled'),
            ('completed', 'Completed'),
            ('cancelled', 'Cancelled'),
            ('rescheduled', 'Rescheduled'),
        ),
        default='scheduled'
    )

    # Meeting details
    meeting_link = models.URLField(blank=True, null=True)

    # Feedback
    mentor_notes = models.TextField(blank=True, null=True)
    mentee_feedback = models.TextField(blank=True, null=True)
    mentee_rating = models.PositiveIntegerField(null=True, blank=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'mentorship_sessions'
        ordering = ['-scheduled_at']


class MentorProfile(models.Model):
    """
    Extended profile for mentors.
    """
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='mentor_profile'
    )

    # Expertise
    expertise_areas = models.JSONField(
        default=list,
        help_text="List of subjects/topics"
    )
    bio = models.TextField(blank=True, null=True)
    years_experience = models.PositiveIntegerField(default=0)

    # Qualifications
    qualifications = models.JSONField(
        default=list,
        blank=True
    )
    certifications = models.JSONField(default=list, blank=True)

    # Availability
    is_available = models.BooleanField(default=True)
    max_mentees = models.PositiveIntegerField(default=5)
    current_mentees = models.PositiveIntegerField(default=0)

    # Stats
    total_sessions = models.PositiveIntegerField(default=0)
    total_hours = models.DecimalField(
        max_digits=8, decimal_places=2, default=0)
    average_rating = models.DecimalField(
        max_digits=3, decimal_places=2, default=0)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'mentor_profiles'

    def __str__(self):
        return f"Mentor Profile: {self.user.email}"

    @property
    def can_accept_mentees(self):
        return self.is_available and self.current_mentees < self.max_mentees


class DiscussionLike(models.Model):
    """
    Likes on discussions.
    """
    discussion = models.ForeignKey(
        Discussion,
        on_delete=models.CASCADE,
        related_name='liked_by'
    )
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'discussion_likes'
        unique_together = ('discussion', 'user')


class CommentLike(models.Model):
    """
    Likes on comments.
    """
    comment = models.ForeignKey(
        Comment,
        on_delete=models.CASCADE,
        related_name='liked_by'
    )
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'comment_likes'
        unique_together = ('comment', 'user')


class ResourceShare(models.Model):
    """
    Shared study resources within groups.
    """
    RESOURCE_TYPE_CHOICES = (
        ('pdf', 'PDF'),
        ('video', 'Video'),
        ('link', 'Link'),
        ('document', 'Document'),
        ('image', 'Image'),
        ('other', 'Other'),
    )

    group = models.ForeignKey(
        StudyGroup,
        on_delete=models.CASCADE,
        related_name='resources'
    )
    uploader = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE
    )

    title = models.CharField(max_length=255)
    resource_type = models.CharField(
        max_length=20, choices=RESOURCE_TYPE_CHOICES)
    file = models.FileField(
        upload_to='community/resources/', blank=True, null=True)
    url = models.URLField(blank=True, null=True)
    description = models.TextField(blank=True, null=True)

    downloads = models.PositiveIntegerField(default=0)
    views = models.PositiveIntegerField(default=0)

    is_verified = models.BooleanField(default=False)

    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'resource_shares'
        ordering = ['-created_at']

    def __str__(self):
        return self.title
