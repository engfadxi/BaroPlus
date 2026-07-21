"""
Seed scholarship news sample data.
Run: python seed_scholarship_news.py
"""
import os, sys, django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
django.setup()

from apps.scholarships.models import Scholarship, ScholarshipNews

ScholarshipNews.objects.all().delete()

news_data = [
    ("New 2025 Residency Grant Announced",
     "The application window for the 2025 Clinical Residency Grant is now open. Students in healthcare and medical programs can apply before the end of this quarter.",
     "announcement"),
    ("Alumni Spotlight: Dr. Aris Thorne",
     "How the 2018 BaroPulse Excellence Scholar changed the trajectory of global public health policy through groundbreaking research.",
     "update"),
    ("Heritage Merit Award Deadline Extended",
     "The deadline for the Heritage Merit Excellence Award has been extended by two weeks due to high application volume. Apply before the new deadline.",
     "deadline"),
    ("TechForward STEM Grant Recipients Announced",
     "Congratulations to the 10 recipients of the TechForward STEM Innovation Grant. Award letters will be sent within 5 business days.",
     "result"),
    ("Women in STEM Scholarship Opens Applications",
     "The Women in STEM Leadership Scholarship is now accepting applications. Eligible female students in STEM fields are encouraged to apply.",
     "announcement"),
    ("African Scholars Grant Funding Doubled",
     "Thanks to a generous donation from partner organizations, the African Scholars Need-Based Grant fund has been doubled for the 2025 cohort.",
     "update"),
]

scholarships = list(Scholarship.objects.all())
created = 0
for i, (title, content, news_type) in enumerate(news_data):
    s = scholarships[i % len(scholarships)] if scholarships else None
    if s:
        ScholarshipNews.objects.create(
            scholarship=s,
            title=title,
            content=content,
            news_type=news_type,
            is_published=True,
        )
        created += 1

print(f"[OK] Created {created} scholarship news articles")
print(f"     Total: {ScholarshipNews.objects.count()}")
