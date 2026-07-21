from django.contrib import admin
from .models import (
    University, UniversityCampus, Program, AdmissionRequirement,
    UniversityApplication, ApplicationDocument, UniversityNews
)


@admin.register(University)
class UniversityAdmin(admin.ModelAdmin):
    list_display = ('name', 'type', 'city', 'country', 'national_rank', 'is_active')
    list_filter = ('type', 'country', 'is_active')
    search_fields = ('name', 'code')


@admin.register(UniversityCampus)
class UniversityCampusAdmin(admin.ModelAdmin):
    list_display = ('name', 'university', 'city', 'is_main')


@admin.register(Program)
class ProgramAdmin(admin.ModelAdmin):
    list_display = ('name', 'university', 'degree_type', 'duration_years')
    list_filter = ('degree_type', 'study_mode', 'university')


@admin.register(AdmissionRequirement)
class AdmissionRequirementAdmin(admin.ModelAdmin):
    list_display = ('program', 'requirement_type', 'subject_name', 'minimum_score')
    list_filter = ('requirement_type',)


@admin.register(UniversityApplication)
class UniversityApplicationAdmin(admin.ModelAdmin):
    list_display = ('student', 'program', 'status', 'applied_at')
    list_filter = ('status',)
    search_fields = ('student__email',)


@admin.register(ApplicationDocument)
class ApplicationDocumentAdmin(admin.ModelAdmin):
    list_display = ('application', 'document_type', 'title', 'is_verified')


@admin.register(UniversityNews)
class UniversityNewsAdmin(admin.ModelAdmin):
    list_display = ('title', 'university', 'news_type', 'is_published', 'published_at')
    list_filter = ('news_type', 'is_published')