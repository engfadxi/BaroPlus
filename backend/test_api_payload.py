import os
import django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from django.test import Client
from apps.accounts.models import User
from rest_framework_simplejwt.tokens import RefreshToken
import urllib.request
import json

user = User.objects.filter(is_superuser=True).first()
refresh = RefreshToken.for_user(user)
access = str(refresh.access_token)

full_url = f'http://localhost:8000/api/admin/scholarships/'
req = urllib.request.Request(full_url)
req.add_header('Authorization', f'Bearer {access}')
with urllib.request.urlopen(req) as response:
    data = json.loads(response.read().decode())
    print("SCHOLARSHIPS keys:", list(data.keys()) if isinstance(data, dict) else type(data))

full_url = f'http://localhost:8000/api/admin/scholarships/stats/'
req = urllib.request.Request(full_url)
req.add_header('Authorization', f'Bearer {access}')
with urllib.request.urlopen(req) as response:
    data = json.loads(response.read().decode())
    print("STATS keys:", list(data.keys()) if isinstance(data, dict) else type(data))
