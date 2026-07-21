import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from django.test import Client
from apps.accounts.models import User

# Get or create superuser
user = User.objects.filter(is_superuser=True).first()
if not user:
    print("No superuser found.")
    exit(1)

client = Client()
client.force_login(user)

endpoints = [
    '/api/admin/scholarships/stats/',
    '/api/admin/scholarships/',
    '/api/admin/scholarships/applications/',
    '/api/admin/scholarships/providers/',
    '/api/admin/scholarships/documents/',
    '/api/admin/scholarships/news/',
    '/api/admin/scholarships/trending/',
]

for url in endpoints:
    response = client.get(url)
    print(f"{url} -> {response.status_code}")
    if response.status_code == 500:
        print("ERROR:", response.content)
