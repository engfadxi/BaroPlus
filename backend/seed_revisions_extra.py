import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from apps.revisions.models import Subject, Topic

data = {
    "Physics": [
        "Kinematics and Dynamics",
        "Electromagnetism",
        "Thermodynamics"
    ],
    "Chemistry": [
        "Organic Chemistry",
        "Chemical Bonding",
        "Acids and Bases"
    ],
    "Agriculture": [
        "Crop Production",
        "Soil Science",
        "Animal Husbandry"
    ],
    "History": [
        "Ancient Civilizations",
        "World War II",
        "The Cold War"
    ],
    "Economics": [
        "Microeconomics Principles",
        "Macroeconomics",
        "International Trade"
    ]
}

print("Seeding subjects and topics...")
for subj_name, topics in data.items():
    subject, created = Subject.objects.get_or_create(
        subject_name=subj_name,
        defaults={'description': f'A study of {subj_name}.'}
    )
    if created:
        print(f"Created Subject: {subj_name}")
    else:
        print(f"Subject already exists: {subj_name}")
        
    for topic_name in topics:
        topic, t_created = Topic.objects.get_or_create(
            subject=subject,
            topic_name=topic_name,
            defaults={'description': f'Details about {topic_name}.'}
        )
        if t_created:
            print(f"  -> Created Topic: {topic_name}")
        else:
            print(f"  -> Topic already exists: {topic_name}")
            
print("Seeding complete.")
