import os, django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from django.db import connection

cursor = connection.cursor()
cursor.execute("SELECT name FROM sqlite_master WHERE type='table' AND name LIKE 'revision%' ORDER BY name")
tables = cursor.fetchall()

print('=== REVISION TABLES IN DATABASE ===')
for t in tables:
    print(' -', t[0])
print(f'Total: {len(tables)} tables')
