from collections import defaultdict
from django.apps import apps
from django.contrib import admin
import django
import os
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

# Check admin site registry

print('=== Admin Site Registry ===')
print(f'Total models in admin: {len(admin.site._registry)}')
print()

# Group by app
by_app = defaultdict(list)
for model in admin.site._registry.keys():
    by_app[model._meta.app_label].append(model.__name__)

for app, models in sorted(by_app.items()):
    print(f'{app.upper()}: {len(models)} models')
    for m in models:
        print(f'  - {m}')
    print()
