from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static

from django.apps import apps

# Auto-register all unregistered models across the entire project
models = apps.get_models()
for model in models:
    try:
        admin.site.register(model)
    except admin.sites.AlreadyRegistered:
        pass

urlpatterns = [
    path('admin/', admin.site.urls),

    # API v1
    path('api/auth/', include('apps.accounts.urls', namespace='accounts')),
    path('api/academics/', include('apps.academics.urls', namespace='academics')),
    path('api/exams/', include('apps.exams.urls', namespace='exams')),
    path('api/revisions/', include('apps.revisions.urls')),
    path('api/scholarships/', include('apps.scholarships.urls', namespace='scholarships')),
    path('api/universities/', include('apps.universities.urls', namespace='universities')),
    path('api/admin/', include('apps.admin_api.urls', namespace='admin_api')),
    path('api/ranking/', include('apps.ranking.urls', namespace='ranking')),
]

# Serve media files in development
if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
