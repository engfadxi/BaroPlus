import django
import os
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from apps.universities.models import Program, University

print('Universities count:', University.objects.count())
print('Programs count:', Program.objects.count())

if Program.objects.exists():
    p = Program.objects.first()
    print('First program ID:', p.id, '| Name:', p.name)
else:
    print('NO programs found - need to create one!')
