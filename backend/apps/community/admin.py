from django.contrib import admin
from .models import (
    StudyGroup, GroupMembership, GroupInvitation, Discussion, Comment,
    Mentorship, MentorshipSession, MentorProfile, DiscussionLike,
    CommentLike, ResourceShare, DiscussionLike, CommentLike
)


@admin.register(StudyGroup)
class StudyGroupAdmin(admin.ModelAdmin):
    list_display = ('name', 'subject', 'creator', 'privacy', 'is_active')
    list_filter = ('privacy', 'is_active', 'subject')
    search_fields = ('name',)


@admin.register(GroupMembership)
class GroupMembershipAdmin(admin.ModelAdmin):
    list_display = ('user', 'group', 'role', 'is_active')
    list_filter = ('role', 'is_active')


@admin.register(GroupInvitation)
class GroupInvitationAdmin(admin.ModelAdmin):
    list_display = ('group', 'inviter', 'invitee', 'status')
    list_filter = ('status',)


@admin.register(Discussion)
class DiscussionAdmin(admin.ModelAdmin):
    list_display = ('title', 'group', 'author',
                    'thread_type', 'views', 'is_pinned')
    list_filter = ('thread_type', 'is_pinned', 'is_locked')


@admin.register(Comment)
class CommentAdmin(admin.ModelAdmin):
    list_display = ('discussion', 'author', 'is_pinned', 'is_deleted')


@admin.register(Mentorship)
class MentorshipAdmin(admin.ModelAdmin):
    list_display = ('mentor', 'mentee', 'subject',
                    'status', 'sessions_completed')
    list_filter = ('status',)


@admin.register(MentorshipSession)
class MentorshipSessionAdmin(admin.ModelAdmin):
    list_display = ('mentorship', 'topic', 'scheduled_at', 'status')
    list_filter = ('status',)


@admin.register(MentorProfile)
class MentorProfileAdmin(admin.ModelAdmin):
    list_display = ('user', 'is_available',
                    'current_mentees', 'average_rating')
    list_filter = ('is_available',)


@admin.register(ResourceShare)
class ResourceShareAdmin(admin.ModelAdmin):
    list_display = ('title', 'group', 'resource_type', 'downloads')
    list_filter = ('resource_type',)


@admin.register(DiscussionLike)
class DiscussionLikeAdmin(admin.ModelAdmin):
    list_display = ('id', 'created_at')
    list_filter = ('discussion', 'user', 'created_at')
    ordering = ('-created_at',)


@admin.register(CommentLike)
class CommentLikeAdmin(admin.ModelAdmin):
    list_display = ('id', 'created_at')
    list_filter = ('comment', 'user', 'created_at')
    ordering = ('-created_at',)


