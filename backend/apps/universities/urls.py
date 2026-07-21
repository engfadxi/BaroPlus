from django.urls import path, include
from rest_framework.routers import DefaultRouter
from . import views

app_name = 'universities'

router = DefaultRouter()
router.register(r'universities', views.UniversityViewSet, basename='university')
router.register(r'programs', views.ProgramViewSet, basename='program')
router.register(r'applications', views.UniversityApplicationViewSet, basename='application')

urlpatterns = [
    path('', include(router.urls)),
]
