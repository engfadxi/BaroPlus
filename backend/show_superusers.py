import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from django.contrib.auth import get_user_model
User = get_user_model()

print('| ID | Email | First Name | Last Name | Is Active | Is Staff | Is Superuser |')
print('|---|---|---|---|---|---|---|')
for u in User.objects.filter(is_superuser=True):
    print(f'| {u.id} | {u.email} | {u.first_name} | {u.last_name} | {u.is_active} | {u.is_staff} | {u.is_superuser} |')
