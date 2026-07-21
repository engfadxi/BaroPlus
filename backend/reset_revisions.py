import os, django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from django.db import connection

cursor = connection.cursor()

# Drop old revision tables if they exist
tables = [
    'revision_answers',
    'revision_sessions',
    'revision_settings',
    'revision_questions',
    'revision_materials',
    'revision_topics',
    'revision_subjects',
]

for table in tables:
    try:
        cursor.execute(f'DROP TABLE IF EXISTS "{table}"')
        print(f'Dropped: {table}')
    except Exception as e:
        print(f'Could not drop {table}: {e}')

# Remove old migration record from django_migrations
cursor.execute("DELETE FROM django_migrations WHERE app = 'revisions'")
print('Cleared revisions migration history')
connection.commit()
print('Done!')
