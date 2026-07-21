from django.contrib import admin
from .models import (
    ScholarshipProvider, Scholarship, ScholarshipApplication,
    ScholarshipDocument, ScholarshipFavorite, ScholarshipEligibilityProfile,
    ScholarshipNews, VerificationProtocol
)


@admin.register(ScholarshipProvider)
class ScholarshipProviderAdmin(admin.ModelAdmin):
    list_display = ('name', 'type', 'is_verified', 'is_active')
    list_filter = ('type', 'is_verified', 'is_active')


@admin.register(Scholarship)
class ScholarshipAdmin(admin.ModelAdmin):
    list_display = ('title', 'provider', 'type', 'application_deadline', 'is_active')
    list_filter = ('type', 'is_active', 'is_featured')
    search_fields = ('title', 'code')


@admin.register(ScholarshipApplication)
class ScholarshipApplicationAdmin(admin.ModelAdmin):
    list_display = ('student', 'scholarship', 'status', 'applied_at')
    list_filter = ('status',)


@admin.register(ScholarshipDocument)
class ScholarshipDocumentAdmin(admin.ModelAdmin):
    list_display = ('application', 'document_type', 'title', 'is_verified')


@admin.register(ScholarshipFavorite)
class ScholarshipFavoriteAdmin(admin.ModelAdmin):
    list_display = ('student', 'scholarship', 'created_at')


@admin.register(ScholarshipEligibilityProfile)
class ScholarshipEligibilityProfileAdmin(admin.ModelAdmin):
    list_display = ('student', 'current_gpa')


@admin.register(ScholarshipNews)
class ScholarshipNewsAdmin(admin.ModelAdmin):
    list_display = ('title', 'scholarship', 'news_type', 'is_published')
    list_filter = ('news_type', 'is_published')


@admin.register(VerificationProtocol)
class VerificationProtocolAdmin(admin.ModelAdmin):
    list_display = ('id', 'uploaded_at', 'is_active')
    list_filter = ('is_active',)