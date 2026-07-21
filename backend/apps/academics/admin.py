from django.contrib import admin
from .models import (
    School, Grade, Subject, SubjectPrerequisite,
    ClassSection, StudentEnrollment, AcademicYear
)


@admin.register(School)
class SchoolAdmin(admin.ModelAdmin):
    list_display = ('name', 'type', 'city', 'country', 'is_active')
    list_filter = ('type', 'city', 'country', 'is_active')
    search_fields = ('name', 'city', 'code')


@admin.register(Grade)
class GradeAdmin(admin.ModelAdmin):
    list_display = ('name', 'level', 'school', 'order')
    list_filter = ('level', 'school')
    search_fields = ('name',)


@admin.register(Subject)
class SubjectAdmin(admin.ModelAdmin):
    list_display = ('name', 'grade', 'is_core', 'is_active')
    list_filter = ('grade', 'is_core', 'is_active')
    search_fields = ('name', 'code')


@admin.register(SubjectPrerequisite)
class SubjectPrerequisiteAdmin(admin.ModelAdmin):
    list_display = ('subject', 'prerequisite', 'minimum_grade')


@admin.register(ClassSection)
class ClassSectionAdmin(admin.ModelAdmin):
    list_display = ('name', 'grade', 'school', 'teacher', 'capacity')
    list_filter = ('grade', 'school')


@admin.register(StudentEnrollment)
class StudentEnrollmentAdmin(admin.ModelAdmin):
    list_display = ('student', 'section', 'grade', 'academic_year', 'is_active')
    list_filter = ('academic_year', 'is_active', 'grade')


@admin.register(AcademicYear)
class AcademicYearAdmin(admin.ModelAdmin):
    list_display = ('name', 'start_date', 'end_date', 'is_current', 'is_active')
    list_filter = ('is_current', 'is_active')