import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from rest_framework.test import APIClient
from apps.accounts.models import User

client = APIClient()
user = User.objects.filter(role='super_admin').first() or User.objects.first()
client.force_authenticate(user=user)

# 1. Test missing fields
res1 = client.post('/api/admin/users/', {
    'email': 'bad',
})
print("Test 1 (Bad):", res1.status_code, res1.data)

# 2. Test good
res2 = client.post('/api/admin/users/', {
    'email': 'good_new_student@test.com',
    'first_name': 'Good',
    'last_name': 'Student',
    'role': 'student',
    'password': 'mypassword'
})
print("Test 2 (Good):", res2.status_code, res2.data)
