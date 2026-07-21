from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    SubjectViewSet, TopicViewSet, RevisionMaterialViewSet,
    RevisionQuestionViewSet, RevisionSessionViewSet, RevisionAnswerViewSet,
    RevisionSettingsView, StudyPlanViewSet
)

router = DefaultRouter()
router.register(r'subjects', SubjectViewSet, basename='revision-subjects')
router.register(r'topics', TopicViewSet, basename='revision-topics')
router.register(r'materials', RevisionMaterialViewSet, basename='revision-materials')
router.register(r'questions', RevisionQuestionViewSet, basename='revision-questions')
router.register(r'sessions', RevisionSessionViewSet, basename='revision-sessions')
router.register(r'answers', RevisionAnswerViewSet, basename='revision-answers')
router.register(r'study-plan', StudyPlanViewSet, basename='revision-study-plan')

urlpatterns = [
    path('settings/', RevisionSettingsView.as_view(), name='revision-settings'),
    path('', include(router.urls)),
]
