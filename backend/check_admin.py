import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from django.apps import apps
from django.contrib import admin
from django.conf import settings

unregistered = []
# Find all local apps by checking if they start with 'apps.'
local_app_labels = [app.label for app in apps.get_app_configs() if app.name.startswith('apps.')]

for model in apps.get_models():
    if model._meta.app_label in local_app_labels:
        if not admin.site.is_registered(model):
            unregistered.append(f'{model._meta.app_label}.{model.__name__}')

print("UNREGISTERED MODELS:")
for u in unregistered:
    print(u)
