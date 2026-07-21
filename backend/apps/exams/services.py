import random
from datetime import datetime
from django.db import transaction
from .models import Exam, Question, ExamQuestion

class SmartExamService:
    @staticmethod
    @transaction.atomic
    def generate_smart_exam(user, subject, num_questions=50, duration_minutes=60, difficulty=None):
        """
        Generates a Smart Exam using questions from the last 5 years.
        """
        current_year = datetime.now().year
        min_year = current_year - 5
        
        # Filter questions for the given subject from the last 5 years
        questions_qs = Question.objects.filter(
            subject=subject,
            year__gte=min_year,
            is_approved=True
        )
        
        if difficulty:
            questions_qs = questions_qs.filter(difficulty=difficulty)
            
        questions_list = list(questions_qs)
        
        if not questions_list:
            raise ValueError(f"No questions found for {subject.subject_name} in the last 5 years.")
            
        # Select random questions
        selected_questions = random.sample(
            questions_list, 
            min(num_questions, len(questions_list))
        )
        
        # Create the Exam
        exam = Exam.objects.create(
            title=f"Smart Exam: {subject.subject_name} ({current_year})",
            description=f"Auto-generated smart exam covering topics from {min_year} to {current_year}.",
            exam_type='smart_exam',
            subject=subject,
            duration_minutes=duration_minutes,
            randomize_questions=True,
            randomize_choices=True,
            created_by=user,
            is_published=True,
            is_public=False  # Typically smart exams are personal
        )
        
        # Add questions to the exam
        exam_questions = []
        for index, question in enumerate(selected_questions):
            exam_questions.append(
                ExamQuestion(
                    exam=exam,
                    question=question,
                    order=index + 1,
                    marks=question.points
                )
            )
            
        ExamQuestion.objects.bulk_create(exam_questions)
        
        return exam
