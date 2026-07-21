import django
import os
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from apps.universities.models import University, Program

# Create sample universities
unis = [
    {'name': 'Somali National University', 'short_name': 'SNU', 'code': 'SNU-001', 'type': 'public', 'location': 'Mogadishu', 'city': 'Mogadishu', 'country': 'Somalia'},
    {'name': 'Amoud University', 'short_name': 'AU', 'code': 'AU-001', 'type': 'private', 'location': 'Borama', 'city': 'Borama', 'country': 'Somalia'},
    {'name': 'University of Hargeisa', 'short_name': 'UOH', 'code': 'UOH-001', 'type': 'public', 'location': 'Hargeisa', 'city': 'Hargeisa', 'country': 'Somalia'},
    {'name': 'Puntland State University', 'short_name': 'PSU', 'code': 'PSU-001', 'type': 'public', 'location': 'Garowe', 'city': 'Garowe', 'country': 'Somalia'},
    {'name': 'East Africa University', 'short_name': 'EAU', 'code': 'EAU-001', 'type': 'private', 'location': 'Bosaso', 'city': 'Bosaso', 'country': 'Somalia'},
]

created_unis = []
for u in unis:
    obj, created = University.objects.get_or_create(code=u['code'], defaults=u)
    created_unis.append(obj)
    print(f"{'Created' if created else 'Exists'}: {obj.name} (ID: {obj.id})")

# Create programs for each university
program_templates = [
    {'name': 'Bachelor of Computer Science', 'degree_type': 'bachelor', 'field_of_study': 'Computer Science & Engineering', 'duration_years': 4, 'language': 'English', 'study_mode': 'full_time'},
    {'name': 'Bachelor of Business Administration', 'degree_type': 'bachelor', 'field_of_study': 'Business Administration', 'duration_years': 4, 'language': 'English', 'study_mode': 'full_time'},
    {'name': 'Bachelor of Medicine', 'degree_type': 'bachelor', 'field_of_study': 'Biological Sciences', 'duration_years': 6, 'language': 'English', 'study_mode': 'full_time'},
    {'name': 'Bachelor of Arts & Humanities', 'degree_type': 'bachelor', 'field_of_study': 'Arts & Humanities', 'duration_years': 3, 'language': 'English', 'study_mode': 'full_time'},
    {'name': 'Bachelor of Social Sciences', 'degree_type': 'bachelor', 'field_of_study': 'Social Sciences', 'duration_years': 3, 'language': 'English', 'study_mode': 'full_time'},
]

for uni in created_unis:
    for prog in program_templates:
        obj, created = Program.objects.get_or_create(
            university=uni,
            name=prog['name'],
            defaults={**prog}
        )
        if created:
            print(f"  Created program: {obj.name} (ID: {obj.id}) at {uni.name}")

print("\nDone! Programs count:", Program.objects.count())
print("First program ID:", Program.objects.first().id)
