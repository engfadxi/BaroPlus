import os
import django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from apps.revisions.models import RevisionSettings, RevisionSession, RevisionAnswer

print('### Revision Settings')
if not RevisionSettings.objects.exists():
    print("No revision settings found.")
else:
    print('| ID | User | Default Mode | Session Length | Daily Goal |')
    print('|---|---|---|---|---|')
    for s in RevisionSettings.objects.all():
        print(f'| {s.id} | {s.user.email} | {s.default_mode} | {s.session_length_mins}m | {s.daily_goal_mins}m |')

print('\n### Revision Sessions')
if not RevisionSession.objects.exists():
    print("No revision sessions found.")
else:
    print('| ID | Student | Subject | Topic | Accuracy | Time Spent | Date |')
    print('|---|---|---|---|---|---|---|')
    for s in RevisionSession.objects.all():
        print(f'| {s.id} | {s.student.email} | {s.subject} | {s.topic} | {s.accuracy}% | {s.time_spent_seconds}s | {s.completed_at.strftime("%Y-%m-%d %H:%M")} |')

print('\n### Revision Answers')
if not RevisionAnswer.objects.exists():
    print("No revision answers found.")
else:
    print('| ID | Session ID | Question | Selected | Correct | Is Correct |')
    print('|---|---|---|---|---|---|')
    for a in RevisionAnswer.objects.all()[:10]:
        q_text = (a.question_text[:30] + '...') if len(a.question_text) > 30 else a.question_text
        print(f'| {a.id} | {a.session_id} | {q_text} | {a.selected_answer} | {a.correct_answer} | {a.is_correct} |')
