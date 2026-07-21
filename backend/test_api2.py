import os
import django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from django.test import Client
from apps.accounts.models import User
from rest_framework_simplejwt.tokens import RefreshToken

import urllib.request
import urllib.error
import json

user = User.objects.filter(is_superuser=True).first()
if not user:
    print('No superuser found.')
    exit(1)

refresh = RefreshToken.for_user(user)
access = str(refresh.access_token)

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
    full_url = f'http://localhost:8000{url}'
    req = urllib.request.Request(full_url)
    req.add_header('Authorization', f'Bearer {access}')
    try:
        with urllib.request.urlopen(req) as response:
            print(f"{url} -> {response.getcode()}")
    except urllib.error.HTTPError as e:
        print(f"HTTP Error {url} -> {e.code}: {e.reason}")
        print(e.read().decode())
    except urllib.error.URLError as e:
        print(f"URL Error {url} -> {e.reason}")
