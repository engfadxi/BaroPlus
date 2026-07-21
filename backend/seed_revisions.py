import os, django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from apps.revisions.models import Subject, Topic, RevisionMaterial, RevisionQuestion

def seed_data():
    # 1. Create a Subject
    math, created = Subject.objects.get_or_create(
        subject_name="Mathematics",
        defaults={"description": "Advanced mathematics covering Algebra and Calculus."}
    )
    print(f"Subject {'created' if created else 'found'}: {math.subject_name}")

    biology, created = Subject.objects.get_or_create(
        subject_name="Biology",
        defaults={"description": "Study of living organisms and their vital processes."}
    )
    print(f"Subject {'created' if created else 'found'}: {biology.subject_name}")

    # 2. Create Topics for Mathematics
    algebra, created = Topic.objects.get_or_create(
        subject=math,
        topic_name="Algebra basics",
        defaults={"description": "Introduction to algebraic expressions and equations."}
    )
    print(f"Topic {'created' if created else 'found'}: {algebra.topic_name}")

    calculus, created = Topic.objects.get_or_create(
        subject=math,
        topic_name="Calculus Introduction",
        defaults={"description": "Limits, derivatives, and integrals."}
    )
    print(f"Topic {'created' if created else 'found'}: {calculus.topic_name}")

    # 3. Create Topics for Biology
    genetics, created = Topic.objects.get_or_create(
        subject=biology,
        topic_name="Genetics",
        defaults={"description": "The study of heredity and the variation of inherited characteristics."}
    )
    print(f"Topic {'created' if created else 'found'}: {genetics.topic_name}")


    # 4. Create Questions for Algebra
    questions_algebra = [
        {
            "question_text": "What is the value of x in 2x + 5 = 15?",
            "option_a": "5",
            "option_b": "10",
            "option_c": "15",
            "option_d": "2",
            "correct_answer": "A",
            "explanation": "Subtract 5 from both sides to get 2x = 10, then divide by 2 to get x = 5.",
            "difficulty": "Easy",
            "year": 2023,
        },
        {
            "question_text": "If y = 3x - 4 and x = 3, what is y?",
            "option_a": "3",
            "option_b": "5",
            "option_c": "9",
            "option_d": "13",
            "correct_answer": "B",
            "explanation": "Substitute x=3 into the equation: y = 3(3) - 4 = 9 - 4 = 5.",
            "difficulty": "Easy",
            "year": 2022,
        },
        {
            "question_text": "Expand the expression (x + 2)(x + 3).",
            "option_a": "x^2 + 5x + 6",
            "option_b": "x^2 + 6x + 5",
            "option_c": "x^2 + 5x + 5",
            "option_d": "x^2 + 6x + 6",
            "correct_answer": "A",
            "explanation": "Using FOIL: x*x + 3x + 2x + 6 = x^2 + 5x + 6.",
            "difficulty": "Medium",
            "year": 2021,
        }
    ]

    for q_data in questions_algebra:
        q, q_created = RevisionQuestion.objects.get_or_create(
            topic=algebra,
            question_text=q_data["question_text"],
            defaults=q_data
        )
        if q_created:
            print(f"Created Question: {q.question_text}")

    # 5. Create Questions for Genetics
    questions_genetics = [
        {
            "question_text": "What is the basic unit of heredity?",
            "option_a": "Protein",
            "option_b": "Gene",
            "option_c": "Cell",
            "option_d": "Tissue",
            "correct_answer": "B",
            "explanation": "A gene is the basic physical and functional unit of heredity.",
            "difficulty": "Easy",
            "year": 2023,
        },
        {
            "question_text": "Which nitrogenous base is NOT found in DNA?",
            "option_a": "Adenine",
            "option_b": "Thymine",
            "option_c": "Uracil",
            "option_d": "Cytosine",
            "correct_answer": "C",
            "explanation": "Uracil is found in RNA, while Thymine is found in DNA.",
            "difficulty": "Medium",
            "year": 2022,
        }
    ]

    for q_data in questions_genetics:
        q, q_created = RevisionQuestion.objects.get_or_create(
            topic=genetics,
            question_text=q_data["question_text"],
            defaults=q_data
        )
        if q_created:
            print(f"Created Question: {q.question_text}")

    print("Seed data successfully added!")

if __name__ == '__main__':
    seed_data()
