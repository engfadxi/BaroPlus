import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from apps.accounts.models import User
from apps.admin_api.serializers import AdminUserSerializer

try:
    qs = User.objects.all()
    data = AdminUserSerializer(qs, many=True).data
    print("SUCCESS, count:", len(data))
except Exception as e:
    print("ERROR:", e)
