"""
Seed sample scholarship data: providers, scholarships, applications, and documents.
Run with: python seed_scholarships.py
"""
import os, sys, django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
django.setup()

from datetime import date, timedelta
from decimal import Decimal
from django.contrib.auth import get_user_model
from apps.scholarships.models import (
    ScholarshipProvider, Scholarship, ScholarshipApplication, ScholarshipDocument
)

User = get_user_model()

print("[*] Seeding scholarship sample data...\n")

# ─── Clear old data ───────────────────────────────────────────────────────────
ScholarshipDocument.objects.all().delete()
ScholarshipApplication.objects.all().delete()
Scholarship.objects.all().delete()
ScholarshipProvider.objects.all().delete()
print("  [+] Cleared existing scholarship data")

# ─── Providers ────────────────────────────────────────────────────────────────
providers_data = [
    {
        "name": "The Heritage Foundation",
        "short_name": "THF",
        "type": "foundation",
        "description": "Supporting excellence in education through merit-based scholarships.",
        "website": "https://heritage.org",
        "email": "scholarships@heritage.org",
        "total_scholarships": 12,
        "total_disbursed": "$4.2M",
        "is_verified": True,
        "is_active": True,
    },
    {
        "name": "TechForward Initiative",
        "short_name": "TFI",
        "type": "corporate",
        "description": "Empowering the next generation of STEM innovators.",
        "website": "https://techforward.io",
        "email": "apply@techforward.io",
        "total_scholarships": 8,
        "total_disbursed": "$1.8M",
        "is_verified": True,
        "is_active": True,
    },
    {
        "name": "African Education Trust",
        "short_name": "AET",
        "type": "ngo",
        "description": "Bridging the education gap across Africa.",
        "website": "https://africaedu.org",
        "email": "info@africaedu.org",
        "total_scholarships": 6,
        "total_disbursed": "$900K",
        "is_verified": True,
        "is_active": True,
    },
    {
        "name": "Ministry of Education Ethiopia",
        "short_name": "MoE-ET",
        "type": "government",
        "description": "Government scholarships for Ethiopian students.",
        "website": "https://moe.gov.et",
        "email": "scholarship@moe.gov.et",
        "total_scholarships": 20,
        "total_disbursed": "$12M",
        "is_verified": True,
        "is_active": True,
    },
    {
        "name": "Women in STEM Global Fund",
        "short_name": "WSGF",
        "type": "foundation",
        "description": "Dedicated to empowering women in science and technology.",
        "website": "https://womeninsteam.org",
        "email": "apply@womeninsteam.org",
        "total_disbursed": "$2.1M",
        "is_verified": True,
        "is_active": True,
    },
]

providers = {}
for p in providers_data:
    obj = ScholarshipProvider.objects.create(**p)
    providers[p["short_name"]] = obj
    print(f"  [+] Provider: {obj.name}")

# ─── Scholarships ─────────────────────────────────────────────────────────────
today = date.today()
scholarships_data = [
    {
        "provider": providers["THF"],
        "title": "Heritage Merit Excellence Award",
        "type": "merit",
        "description": "Awarded to outstanding students demonstrating academic excellence and leadership.",
        "benefits": "Full tuition coverage for 4 years, housing stipend, mentorship program access.",
        "requirements": "Minimum GPA of 3.8, two recommendation letters, personal essay.",
        "amount": Decimal("15000.00"),
        "currency": "USD",
        "amount_type": "fixed",
        "number_of_awards": 5,
        "application_start": today - timedelta(days=30),
        "application_deadline": today + timedelta(days=45),
        "min_gpa": Decimal("3.80"),
        "requires_essay": True,
        "requires_interview": True,
        "is_active": True,
        "is_featured": True,
        "is_verified": True,
        "applications_count": 48,
        "eligibility_criteria": {"min_gpa": 3.8, "grade_levels": ["university"]},
        "required_documents": ["transcript", "recommendation", "essay"],
    },
    {
        "provider": providers["TFI"],
        "title": "TechForward STEM Innovation Grant",
        "type": "research",
        "description": "Supporting the next generation of technology innovators with research funding.",
        "benefits": "Research stipend of $1,200/month, equipment budget, conference travel allowance.",
        "requirements": "CS or Engineering major, SAT > 1400 or equivalent, project proposal.",
        "amount": Decimal("20000.00"),
        "currency": "USD",
        "amount_type": "fixed",
        "number_of_awards": 10,
        "application_start": today - timedelta(days=15),
        "application_deadline": today + timedelta(days=60),
        "min_gpa": Decimal("3.50"),
        "target_programs": ["Computer Science", "Engineering", "Data Science"],
        "requires_essay": True,
        "is_active": True,
        "is_featured": True,
        "is_verified": True,
        "applications_count": 132,
        "eligibility_criteria": {"min_gpa": 3.5, "majors": ["CS", "Engineering"]},
        "required_documents": ["transcript", "portfolio", "recommendation"],
    },
    {
        "provider": providers["AET"],
        "title": "African Scholars Need-Based Grant",
        "type": "need",
        "description": "Financial support for high-potential African students with demonstrated financial need.",
        "benefits": "Tuition assistance up to $8,000, laptop provided, peer network access.",
        "requirements": "African citizenship, household income below $20,000/year, GPA > 3.0.",
        "amount": Decimal("8000.00"),
        "currency": "USD",
        "amount_type": "partial",
        "number_of_awards": 25,
        "application_start": today - timedelta(days=60),
        "application_deadline": today + timedelta(days=20),
        "min_gpa": Decimal("3.00"),
        "target_countries": ["Ethiopia", "Kenya", "Nigeria", "Ghana", "Tanzania"],
        "requires_essay": True,
        "is_active": True,
        "is_featured": False,
        "is_verified": True,
        "applications_count": 87,
        "eligibility_criteria": {"financial_need": "high", "countries": ["Ethiopia", "Kenya"]},
        "required_documents": ["transcript", "income_proof", "id_proof"],
    },
    {
        "provider": providers["MoE-ET"],
        "title": "Ethiopian Government Full Scholarship",
        "type": "merit",
        "description": "Full government-funded scholarship for top-performing Ethiopian students.",
        "benefits": "Full tuition, accommodation, monthly stipend of ETB 5,000, textbook allowance.",
        "requirements": "Ethiopian citizen, top 5% nationally, age 18-25.",
        "amount": None,
        "currency": "ETB",
        "amount_type": "full",
        "number_of_awards": 100,
        "application_start": today - timedelta(days=90),
        "application_deadline": today + timedelta(days=10),
        "min_gpa": Decimal("3.90"),
        "target_countries": ["Ethiopia"],
        "requires_essay": False,
        "requires_interview": True,
        "is_active": True,
        "is_featured": True,
        "is_verified": True,
        "applications_count": 312,
        "eligibility_criteria": {"min_gpa": 3.9, "citizenship": "Ethiopian"},
        "required_documents": ["transcript", "id_proof", "recommendation"],
    },
    {
        "provider": providers["WSGF"],
        "title": "Women in STEM Leadership Scholarship",
        "type": "women",
        "description": "Empowering women to break barriers in science, technology, engineering and math.",
        "benefits": "$10,000/year renewable, leadership coaching, industry networking events.",
        "requirements": "Female student, STEM major, GPA > 3.5, leadership activities.",
        "amount": Decimal("10000.00"),
        "currency": "USD",
        "amount_type": "fixed",
        "number_of_awards": 15,
        "application_start": today - timedelta(days=20),
        "application_deadline": today + timedelta(days=75),
        "min_gpa": Decimal("3.50"),
        "target_gender": "female",
        "target_programs": ["STEM"],
        "requires_essay": True,
        "requires_interview": True,
        "is_active": True,
        "is_featured": False,
        "is_verified": True,
        "applications_count": 64,
        "eligibility_criteria": {"gender": "female", "min_gpa": 3.5},
        "required_documents": ["transcript", "recommendation", "essay"],
    },
    {
        "provider": providers["TFI"],
        "title": "International Student Tech Bursary",
        "type": "international",
        "description": "Supporting international students pursuing technology degrees abroad.",
        "benefits": "Partial tuition coverage of $5,000, visa support, community access.",
        "requirements": "Non-resident international student, technology major.",
        "amount": Decimal("5000.00"),
        "currency": "USD",
        "amount_type": "partial",
        "number_of_awards": 20,
        "application_start": today - timedelta(days=5),
        "application_deadline": today + timedelta(days=90),
        "min_gpa": Decimal("3.20"),
        "requires_essay": True,
        "is_active": True,
        "is_featured": False,
        "is_verified": False,
        "applications_count": 28,
        "eligibility_criteria": {"international": True, "min_gpa": 3.2},
        "required_documents": ["transcript", "id_proof"],
    },
    {
        "provider": providers["AET"],
        "title": "Community Leadership Micro-Grant",
        "type": "community",
        "description": "Small grants for students leading community development initiatives.",
        "benefits": "$2,000 project grant, mentorship, certificate of recognition.",
        "requirements": "Proof of community project, 500-word proposal.",
        "amount": Decimal("2000.00"),
        "currency": "USD",
        "amount_type": "fixed",
        "number_of_awards": 30,
        "application_start": today - timedelta(days=10),
        "application_deadline": today - timedelta(days=2),  # closed
        "min_gpa": Decimal("2.50"),
        "requires_essay": True,
        "is_active": False,
        "is_featured": False,
        "is_verified": True,
        "applications_count": 43,
        "eligibility_criteria": {"min_gpa": 2.5},
        "required_documents": ["essay", "recommendation"],
    },
]

scholarships = []
for s_data in scholarships_data:
    s = Scholarship.objects.create(**s_data)
    scholarships.append(s)
    print(f"  [+] Scholarship: {s.title}")

# ─── Applications (use real students if they exist) ───────────────────────────
students = list(User.objects.filter(role='student')[:10])
if not students:
    students = list(User.objects.exclude(role__in=['admin', 'super_admin'])[:10])
if not students:
    print("\n  [!] No student users found. Skipping applications.\n  -> Create students first via the admin panel.")
else:
    app_statuses = [
        'submitted', 'under_review', 'shortlisted', 'interview',
        'accepted', 'rejected', 'submitted', 'under_review', 'submitted', 'accepted',
    ]
    gpas = ['3.92', '3.75', '3.81', '3.60', '4.00', '3.45', '3.88', '3.70', '3.55', '3.95']

    created_apps = 0
    for i, student in enumerate(students):
        scholarship = scholarships[i % len(scholarships)]
        status = app_statuses[i % len(app_statuses)]
        try:
            app = ScholarshipApplication.objects.create(
                student=student,
                scholarship=scholarship,
                status=status,
                current_gpa=Decimal(gpas[i % len(gpas)]),
                is_priority=(status in ['under_review', 'shortlisted']),
                application_data={
                    "motivation": f"I am passionate about {scholarship.type} studies.",
                    "future_goals": "To contribute meaningfully to my community."
                },
                essay_responses={
                    "question_1": "This scholarship aligns with my academic journey and career aspirations."
                }
            )
            created_apps += 1
        except Exception:
            pass  # skip duplicates

    print(f"  [+] Created {created_apps} scholarship applications")

print("\n[OK] Scholarship sample data seeded successfully!")
print("\n[Summary]")
print(f"   Providers:     {ScholarshipProvider.objects.count()}")
print(f"   Scholarships:  {Scholarship.objects.count()}")
print(f"   Applications:  {ScholarshipApplication.objects.count()}")
