import os, django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()
from apps.scholarships.serializers import ScholarshipPublicSerializer
from apps.scholarships.models import Scholarship
import json

qs = Scholarship.objects.filter(is_active=True).select_related('provider')[:1]
if qs.exists():
    s = ScholarshipPublicSerializer(qs.first())
    print(json.dumps(s.data, indent=2, default=str))
else:
    print("No active scholarships found in DB")
