import os
import django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from django.test import Client
from apps.accounts.models import User
from rest_framework_simplejwt.tokens import RefreshToken

user, created = User.objects.get_or_create(email='test@example.com')
if created:
    user.set_password('password123')
    user.save()

refresh = RefreshToken.for_user(user)
access_token = str(refresh.access_token)

client = Client()
response = client.get('/api/auth/dashboard/', HTTP_AUTHORIZATION=f'Bearer {access_token}')
print(response.status_code)
if response.status_code == 200:
    print(response.json())
else:
    print(response.content)
