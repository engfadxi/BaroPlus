from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import permissions, status
from rest_framework.pagination import PageNumberPagination
from django.db.models import Avg, Count, Q
from django.contrib.auth import authenticate
from rest_framework_simplejwt.tokens import RefreshToken

from apps.accounts.models import User
from apps.exams.models import StudentSubmission, ExamResult, Exam, Question
from apps.scholarships.models import (
    Scholarship, ScholarshipApplication, ScholarshipProvider, ScholarshipDocument, ScholarshipNews, VerificationProtocol
)
from apps.universities.models import University
from apps.notifications.models import Notification
from apps.academics.models import Subject

from .serializers import (
    AdminUserSerializer,
    AdminExamSerializer,
    AdminScholarshipSerializer,
    AdminScholarshipApplicationSerializer,
    AdminScholarshipProviderSerializer,
    AdminScholarshipDocumentSerializer,
    AdminUniversitySerializer,
    AdminNotificationSerializer,
    AdminSubjectSerializer,
    AdminScholarshipNewsSerializer,
    AdminVerificationProtocolSerializer,
)


# ─── Permission ───────────────────────────────────────────────────────────────

class IsAdminUser(permissions.BasePermission):
    """Allows access only to admin or super_admin users."""
    def has_permission(self, request, view):
        return bool(
            request.user
            and request.user.is_authenticated
            and request.user.role in ['admin', 'super_admin']
        )


# ─── Pagination ───────────────────────────────────────────────────────────────

class AdminPagination(PageNumberPagination):
    page_size = 20
    page_size_query_param = 'page_size'
    max_page_size = 100


# ─── Auth ─────────────────────────────────────────────────────────────────────

class AdminLoginView(APIView):
    """POST /api/admin/auth/login/ — Admin login, returns JWT tokens."""
    permission_classes = [permissions.AllowAny]

    def post(self, request):
        email = request.data.get('email')
        password = request.data.get('password')

        if not email or not password:
            return Response({'detail': 'Email and password are required.'}, status=status.HTTP_400_BAD_REQUEST)

        user = authenticate(request, username=email, password=password)
        if not user:
            return Response({'detail': 'Invalid credentials.'}, status=status.HTTP_401_UNAUTHORIZED)

        if user.role not in ['admin', 'super_admin']:
            return Response({'detail': 'Access denied. Admin privileges required.'}, status=status.HTTP_403_FORBIDDEN)

        tokens = RefreshToken.for_user(user)
        return Response({
            'message': 'Login successful.',
            'user': AdminUserSerializer(user, context={'request': request}).data,
            'tokens': {
                'access': str(tokens.access_token),
                'refresh': str(tokens),
            },
        })


# ─── Dashboard ────────────────────────────────────────────────────────────────

class AdminDashboardView(APIView):
    """GET /api/admin/dashboard/ — Aggregate statistics."""
    permission_classes = [IsAdminUser]

    def get(self, request):
        total_students = User.objects.filter(role='student').count()
        active_students = User.objects.filter(role='student', is_active=True).count()
        exams_taken = StudentSubmission.objects.filter(is_completed=True).count()
        avg_score_data = ExamResult.objects.aggregate(avg=Avg('percentage'))
        avg_score = round(float(avg_score_data['avg'] or 0), 1)

        total_exams = Exam.objects.count()
        published_exams = Exam.objects.filter(is_published=True).count()
        total_scholarships = Scholarship.objects.count()
        total_universities = University.objects.count()
        total_questions = Question.objects.count()

        pending_scholarship_apps = ScholarshipApplication.objects.filter(
            status__in=['submitted', 'under_review']
        ).count()

        # Monthly new student registrations (last 7 months)
        from django.utils import timezone
        from datetime import timedelta
        import calendar

        area_data = []
        now = timezone.now()
        months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
        for i in range(6, -1, -1):
            month_date = now - timedelta(days=i * 30)
            month_start = month_date.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
            last_day = calendar.monthrange(month_start.year, month_start.month)[1]
            month_end = month_start.replace(day=last_day, hour=23, minute=59, second=59)
            students = User.objects.filter(
                role='student',
                created_at__gte=month_start,
                created_at__lte=month_end,
            ).count()
            exams = StudentSubmission.objects.filter(
                is_completed=True,
                created_at__gte=month_start,
                created_at__lte=month_end,
            ).count()
            area_data.append({
                'day': months[month_start.month - 1],
                'students': students,
                'exams': exams,
            })

        return Response({
            'stats': {
                'total_students': total_students,
                'active_students': active_students,
                'exams_taken': exams_taken,
                'avg_score': avg_score,
                'total_exams': total_exams,
                'published_exams': published_exams,
                'total_scholarships': total_scholarships,
                'total_universities': total_universities,
                'total_questions': total_questions,
                'pending_scholarship_apps': pending_scholarship_apps,
            },
            'area_data': area_data,
        })


# ─── Users ────────────────────────────────────────────────────────────────────

class AdminUserListView(APIView):
    """GET /api/admin/users/ — List users with filtering and pagination."""
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = User.objects.all().order_by('-created_at')

        # Filtering
        role = request.query_params.get('role')
        search = request.query_params.get('search')
        is_active = request.query_params.get('is_active')

        if role:
            qs = qs.filter(role=role)
        if search:
            qs = qs.filter(Q(email__icontains=search) | Q(first_name__icontains=search) | Q(last_name__icontains=search))
        if is_active is not None:
            qs = qs.filter(is_active=(is_active.lower() == 'true'))

        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        serializer = AdminUserSerializer(page, many=True, context={'request': request})
        return paginator.get_paginated_response(serializer.data)

    def post(self, request):
        """Create a new user."""
        serializer = AdminUserSerializer(data=request.data, context={'request': request})
        if serializer.is_valid():
            user = serializer.save()
            password = request.data.get('password')
            if password:
                user.set_password(password)
                user.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class AdminUserDetailView(APIView):
    """GET/PUT/DELETE /api/admin/users/<pk>/"""
    permission_classes = [IsAdminUser]

    def get_object(self, pk):
        try:
            return User.objects.get(pk=pk)
        except User.DoesNotExist:
            return None

    def get(self, request, pk):
        user = self.get_object(pk)
        if not user:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        return Response(AdminUserSerializer(user, context={'request': request}).data)

    def put(self, request, pk):
        user = self.get_object(pk)
        if not user:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        serializer = AdminUserSerializer(user, data=request.data, partial=True, context={'request': request})
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    def delete(self, request, pk):
        user = self.get_object(pk)
        if not user:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        user.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


# ─── Subjects ─────────────────────────────────────────────────────────────────

class AdminSubjectListView(APIView):
    """GET/POST /api/admin/subjects/"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = Subject.objects.all().order_by('name')
        search = request.query_params.get('search')
        if search:
            qs = qs.filter(Q(name__icontains=search))
        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        serializer = AdminSubjectSerializer(page, many=True)
        return paginator.get_paginated_response(serializer.data)

    def post(self, request):
        serializer = AdminSubjectSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class AdminSubjectDetailView(APIView):
    """GET/PUT/DELETE /api/admin/subjects/<pk>/"""
    permission_classes = [IsAdminUser]

    def get_object(self, pk):
        try:
            return Subject.objects.get(pk=pk)
        except Subject.DoesNotExist:
            return None

    def get(self, request, pk):
        obj = self.get_object(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        return Response(AdminSubjectSerializer(obj).data)

    def put(self, request, pk):
        obj = self.get_object(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        s = AdminSubjectSerializer(obj, data=request.data, partial=True)
        if s.is_valid():
            s.save()
            return Response(s.data)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)

    def delete(self, request, pk):
        obj = self.get_object(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        obj.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


# ─── Exams ────────────────────────────────────────────────────────────────────

class AdminExamListView(APIView):
    """GET/POST /api/admin/exams/"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = Exam.objects.select_related('subject', 'grade').order_by('-created_at')
        search = request.query_params.get('search')
        exam_type = request.query_params.get('exam_type')
        if search:
            qs = qs.filter(Q(title__icontains=search) | Q(subject__name__icontains=search))
        if exam_type:
            qs = qs.filter(exam_type=exam_type)
        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        serializer = AdminExamSerializer(page, many=True)
        return paginator.get_paginated_response(serializer.data)

    def post(self, request):
        """Create a new exam with questions and choices in one shot."""
        from .serializers import AdminExamCreateSerializer
        from apps.exams.models import Choice, ExamQuestion
        from apps.academics.models import Grade

        s = AdminExamCreateSerializer(data=request.data)
        if not s.is_valid():
            return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)

        data = s.validated_data

        # Resolve subject
        try:
            subject = Subject.objects.get(pk=data['subject'])
        except Subject.DoesNotExist:
            return Response({'subject': ['Subject not found.']}, status=status.HTTP_400_BAD_REQUEST)

        # Resolve grade (optional)
        grade = None
        if data.get('grade'):
            try:
                grade = Grade.objects.get(pk=data['grade'])
            except Grade.DoesNotExist:
                pass

        # Create Exam
        exam = Exam.objects.create(
            title=data['title'],
            description=data.get('description', ''),
            exam_type=data.get('exam_type', 'past_exam'),
            year=data.get('year'),
            subject=subject,
            grade=grade,
            duration_minutes=data['duration_minutes'],
            pass_percentage=data.get('pass_percentage', 40),
            is_published=data.get('is_published', False),
            start_date=data.get('start_date'),
            end_date=data.get('end_date'),
            created_by=request.user,
        )

        # Create Questions and Choices
        for i, q_data in enumerate(data.get('questions', [])):
            question = Question.objects.create(
                text=q_data['text'],
                subject=subject,
                explanation=q_data.get('explanation', ''),
                question_type='multiple_choice',
                created_by=request.user,
                is_approved=True,
            )
            for c_data in q_data.get('choices', []):
                Choice.objects.create(
                    question=question,
                    text=c_data['text'],
                    is_correct=c_data.get('is_correct', False),
                )
            # Link question to exam
            try:
                ExamQuestion.objects.create(exam=exam, question=question, order=i + 1)
            except Exception:
                pass  # ExamQuestion may not exist, fallback gracefully

        return Response(AdminExamSerializer(exam).data, status=status.HTTP_201_CREATED)


class AdminExamDetailView(APIView):
    """GET/PUT/DELETE /api/admin/exams/<pk>/"""
    permission_classes = [IsAdminUser]

    def get_object(self, pk):
        try:
            return Exam.objects.get(pk=pk)
        except Exam.DoesNotExist:
            return None

    def get(self, request, pk):
        obj = self.get_object(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        return Response(AdminExamSerializer(obj).data)

    def put(self, request, pk):
        obj = self.get_object(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        from .serializers import AdminExamCreateSerializer
        from apps.exams.models import Choice, ExamQuestion, Question

        s = AdminExamCreateSerializer(data=request.data)
        if not s.is_valid():
            return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)

        data = s.validated_data
        
        # Update Exam
        obj.title = data['title']
        obj.description = data.get('description', '')
        obj.exam_type = data.get('exam_type', 'past_exam')
        obj.year = data.get('year')
        obj.subject_id = data['subject']
        if data.get('grade'):
            obj.grade_id = data['grade']
        obj.duration_minutes = data['duration_minutes']
        obj.pass_percentage = data.get('pass_percentage', 40)
        obj.is_published = data.get('is_published', False)
        obj.start_date = data.get('start_date')
        obj.end_date = data.get('end_date')
        obj.save()

        # Update Questions - Crude approach: Delete all existing and recreate
        if 'questions' in data:
            for eq in obj.exam_questions.all():
                eq.question.delete() # This deletes the Choice as well
            obj.exam_questions.all().delete()

            for i, q_data in enumerate(data.get('questions', [])):
                question = Question.objects.create(
                    text=q_data['text'],
                    subject_id=data['subject'],
                    explanation=q_data.get('explanation', ''),
                    question_type='multiple_choice',
                    created_by=request.user,
                    is_approved=True,
                )
                for c_data in q_data.get('choices', []):
                    Choice.objects.create(
                        question=question,
                        text=c_data['text'],
                        is_correct=c_data.get('is_correct', False),
                    )
                try:
                    ExamQuestion.objects.create(exam=obj, question=question, order=i + 1)
                except Exception:
                    pass

        return Response(AdminExamSerializer(obj).data)

    def delete(self, request, pk):
        obj = self.get_object(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        obj.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


# ─── Scholarships ─────────────────────────────────────────────────────────────

class AdminScholarshipListView(APIView):
    """GET/POST /api/admin/scholarships/"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = Scholarship.objects.select_related('provider').order_by('-created_at')
        search = request.query_params.get('search')
        scholarship_type = request.query_params.get('type')
        is_active = request.query_params.get('is_active')
        if search:
            qs = qs.filter(Q(title__icontains=search) | Q(provider__name__icontains=search))
        if scholarship_type:
            qs = qs.filter(type=scholarship_type)
        if is_active is not None:
            qs = qs.filter(is_active=(is_active.lower() == 'true'))
        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        serializer = AdminScholarshipSerializer(page, many=True)
        return paginator.get_paginated_response(serializer.data)

    def post(self, request):
        s = AdminScholarshipSerializer(data=request.data)
        if s.is_valid():
            s.save()
            return Response(s.data, status=status.HTTP_201_CREATED)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)


class AdminScholarshipDetailView(APIView):
    """GET/PUT/DELETE /api/admin/scholarships/<pk>/"""
    permission_classes = [IsAdminUser]

    def get_object(self, pk):
        try:
            return Scholarship.objects.get(pk=pk)
        except Scholarship.DoesNotExist:
            return None

    def get(self, request, pk):
        obj = self.get_object(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        return Response(AdminScholarshipSerializer(obj).data)

    def put(self, request, pk):
        obj = self.get_object(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        s = AdminScholarshipSerializer(obj, data=request.data, partial=True)
        if s.is_valid():
            s.save()
            return Response(s.data)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)

    def delete(self, request, pk):
        obj = self.get_object(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        obj.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


class AdminScholarshipApplicationsView(APIView):
    """GET /api/admin/scholarships/applications/ — student applications only"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        # Only show applications from actual students (exclude admin/super_admin roles)
        qs = ScholarshipApplication.objects.select_related(
            'student', 'scholarship'
        ).filter(
            student__role='student'
        ).order_by('-applied_at')

        status_filter = request.query_params.get('status')
        if status_filter:
            qs = qs.filter(status=status_filter)

        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        serializer = AdminScholarshipApplicationSerializer(page, many=True)
        return paginator.get_paginated_response(serializer.data)



class AdminScholarshipApplicationDetailView(APIView):
    """GET/PUT /api/admin/scholarships/applications/<pk>/ — Update application status"""
    permission_classes = [IsAdminUser]

    def get(self, request, pk):
        try:
            app = ScholarshipApplication.objects.select_related(
                'student', 'scholarship'
            ).prefetch_related('documents').get(pk=pk)
        except ScholarshipApplication.DoesNotExist:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        serializer = AdminScholarshipApplicationSerializer(app)
        return Response(serializer.data)

    def put(self, request, pk):
        try:
            app = ScholarshipApplication.objects.get(pk=pk)
        except ScholarshipApplication.DoesNotExist:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        new_status = request.data.get('status')
        awarded_amount = request.data.get('awarded_amount')
        if new_status:
            app.status = new_status
        if awarded_amount is not None:
            app.awarded_amount = awarded_amount
        app.save()
        serializer = AdminScholarshipApplicationSerializer(app)
        return Response(serializer.data)


class AdminScholarshipProviderListView(APIView):
    """GET/POST /api/admin/scholarships/providers/"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = ScholarshipProvider.objects.all().order_by('name')
        search = request.query_params.get('search')
        if search:
            qs = qs.filter(name__icontains=search)
        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        serializer = AdminScholarshipProviderSerializer(page, many=True)
        return paginator.get_paginated_response(serializer.data)

    def post(self, request):
        s = AdminScholarshipProviderSerializer(data=request.data)
        if s.is_valid():
            s.save()
            return Response(s.data, status=status.HTTP_201_CREATED)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)


class AdminScholarshipDocumentsView(APIView):
    """GET /api/admin/scholarships/documents/ — pending verification queue"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = ScholarshipDocument.objects.select_related(
            'application__student', 'application__scholarship'
        ).order_by('-uploaded_at')
        is_verified = request.query_params.get('is_verified')
        if is_verified is not None:
            qs = qs.filter(is_verified=(is_verified.lower() == 'true'))
        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        serializer = AdminScholarshipDocumentSerializer(page, many=True, context={'request': request})
        return paginator.get_paginated_response(serializer.data)


class AdminScholarshipDocumentVerifyView(APIView):
    """PUT /api/admin/scholarships/documents/<pk>/verify/"""
    permission_classes = [IsAdminUser]

    def put(self, request, pk):
        try:
            doc = ScholarshipDocument.objects.get(pk=pk)
        except ScholarshipDocument.DoesNotExist:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        from django.utils import timezone
        doc.is_verified = True
        doc.verified_by = request.user
        doc.verified_at = timezone.now()
        doc.notes = request.data.get('notes', doc.notes)
        doc.save()
        return Response(AdminScholarshipDocumentSerializer(doc, context={'request': request}).data)


class AdminScholarshipStatsView(APIView):
    """GET /api/admin/scholarships/stats/ — dashboard stats"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        total_applications = ScholarshipApplication.objects.filter(student__role='student').count()
        active_programs = Scholarship.objects.filter(is_active=True).count()
        pending_verification = ScholarshipDocument.objects.filter(is_verified=False).count()
        total_providers = ScholarshipProvider.objects.filter(is_active=True).count()
        pending_apps = ScholarshipApplication.objects.filter(
            student__role='student',
            status__in=['submitted', 'under_review']
        ).count()
        return Response({
            'total_applications': total_applications,
            'active_programs': active_programs,
            'pending_verification': pending_verification,
            'total_providers': total_providers,
            'pending_apps': pending_apps,
        })


# ─── Universities ─────────────────────────────────────────────────────────────

class AdminUniversityListView(APIView):
    """GET/POST /api/admin/universities/"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = University.objects.all().order_by('national_rank', 'name')
        search = request.query_params.get('search')
        uni_type = request.query_params.get('type')
        if search:
            qs = qs.filter(Q(name__icontains=search) | Q(city__icontains=search))
        if uni_type:
            qs = qs.filter(type=uni_type)
        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        serializer = AdminUniversitySerializer(page, many=True)
        return paginator.get_paginated_response(serializer.data)

    def post(self, request):
        s = AdminUniversitySerializer(data=request.data)
        if s.is_valid():
            s.save()
            return Response(s.data, status=status.HTTP_201_CREATED)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)


class AdminUniversityDetailView(APIView):
    """GET/PUT/DELETE /api/admin/universities/<pk>/"""
    permission_classes = [IsAdminUser]

    def get_object(self, pk):
        try:
            return University.objects.get(pk=pk)
        except University.DoesNotExist:
            return None

    def get(self, request, pk):
        obj = self.get_object(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        return Response(AdminUniversitySerializer(obj).data)

    def put(self, request, pk):
        obj = self.get_object(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        s = AdminUniversitySerializer(obj, data=request.data, partial=True)
        if s.is_valid():
            s.save()
            return Response(s.data)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)

    def delete(self, request, pk):
        obj = self.get_object(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        obj.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


# ─── Notifications ────────────────────────────────────────────────────────────

class AdminNotificationListView(APIView):
    """GET/POST /api/admin/notifications/"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = Notification.objects.all().order_by('-created_at')
        n_type = request.query_params.get('type')
        priority = request.query_params.get('priority')
        if n_type:
            qs = qs.filter(notification_type=n_type)
        if priority:
            qs = qs.filter(priority=priority)
        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        s = AdminNotificationSerializer(page, many=True)
        return paginator.get_paginated_response(s.data)

    def post(self, request):
        """Broadcast a notification to a user or all users."""
        s = AdminNotificationSerializer(data=request.data)
        if s.is_valid():
            s.save()
            return Response(s.data, status=status.HTTP_201_CREATED)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)

# ─── Revisions ──────────────────────────────────────────────────────────────────

from django.db.models import Count
from apps.revisions.models import Subject as RevisionSubject, Topic as RevisionTopic, RevisionQuestion
from .serializers import AdminRevisionSubjectSerializer, AdminRevisionTopicSerializer, AdminRevisionQuestionSerializer

class AdminRevisionSubjectListView(APIView):
    """GET/POST /api/admin/revisions/subjects/"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = RevisionSubject.objects.annotate(
            topic_count=Count('topics')
        ).order_by('subject_name')
        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        s = AdminRevisionSubjectSerializer(page, many=True)
        return paginator.get_paginated_response(s.data)

    def post(self, request):
        s = AdminRevisionSubjectSerializer(data=request.data)
        if s.is_valid():
            s.save()
            return Response(s.data, status=status.HTTP_201_CREATED)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)

class AdminRevisionTopicListView(APIView):
    """GET /api/admin/revisions/topics/"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = RevisionTopic.objects.select_related('subject').annotate(
            material_count=Count('materials', distinct=True),
            question_count=Count('revision_questions', distinct=True)
        ).order_by('topic_name')
        
        subject_id = request.query_params.get('subject_id')
        if subject_id:
            qs = qs.filter(subject_id=subject_id)
            
        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        s = AdminRevisionTopicSerializer(page, many=True)
        return paginator.get_paginated_response(s.data)

    def post(self, request):
        s = AdminRevisionTopicSerializer(data=request.data)
        if s.is_valid():
            s.save()
            return Response(s.data, status=status.HTTP_201_CREATED)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)

class AdminRevisionTopicDetailView(APIView):
    """GET / PUT / DELETE /api/admin/revisions/topics/<id>/"""
    permission_classes = [IsAdminUser]

    def get_object(self, pk):
        from django.shortcuts import get_object_or_404
        return get_object_or_404(RevisionTopic, pk=pk)

    def get(self, request, pk):
        obj = self.get_object(pk)
        return Response(AdminRevisionTopicSerializer(obj).data)

    def delete(self, request, pk):
        obj = self.get_object(pk)
        obj.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)

class AdminRevisionQuestionListView(APIView):
    """GET /api/admin/revisions/questions/  — list with optional ?topic_id=
       POST /api/admin/revisions/questions/ — create a new question
    """
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = RevisionQuestion.objects.select_related('topic__subject').order_by('-created_at')
        topic_id = request.query_params.get('topic_id')
        subject_id = request.query_params.get('subject_id')
        difficulty = request.query_params.get('difficulty')
        is_active = request.query_params.get('is_active')

        if topic_id:
            qs = qs.filter(topic_id=topic_id)
        if subject_id:
            qs = qs.filter(topic__subject_id=subject_id)
        if difficulty:
            qs = qs.filter(difficulty=difficulty)
        if is_active is not None:
            qs = qs.filter(is_active=is_active.lower() == 'true')

        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        s = AdminRevisionQuestionSerializer(page, many=True)
        return paginator.get_paginated_response(s.data)

    def post(self, request):
        s = AdminRevisionQuestionSerializer(data=request.data)
        if s.is_valid():
            s.save()
            return Response(s.data, status=status.HTTP_201_CREATED)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)


class AdminRevisionQuestionDetailView(APIView):
    """GET/PATCH/DELETE /api/admin/revisions/questions/<pk>/"""
    permission_classes = [IsAdminUser]

    def _get_obj(self, pk):
        try:
            return RevisionQuestion.objects.select_related('topic__subject').get(pk=pk)
        except RevisionQuestion.DoesNotExist:
            return None

    def get(self, request, pk):
        obj = self._get_obj(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        return Response(AdminRevisionQuestionSerializer(obj).data)

    def patch(self, request, pk):
        obj = self._get_obj(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        s = AdminRevisionQuestionSerializer(obj, data=request.data, partial=True)
        if s.is_valid():
            s.save()
            return Response(s.data)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)

    def delete(self, request, pk):
        obj = self._get_obj(pk)
        if not obj:
            return Response({'detail': 'Not found.'}, status=status.HTTP_404_NOT_FOUND)
        obj.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


# ─── Scholarship News ─────────────────────────────────────────────────────────

class AdminScholarshipNewsListView(APIView):
    """GET /api/admin/scholarships/news/  POST to create"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = ScholarshipNews.objects.select_related('scholarship').filter(
            is_published=True
        ).order_by('-published_at')
        paginator = AdminPagination()
        page = paginator.paginate_queryset(qs, request)
        serializer = AdminScholarshipNewsSerializer(page, many=True)
        return paginator.get_paginated_response(serializer.data)

    def post(self, request):
        s = AdminScholarshipNewsSerializer(data=request.data)
        if s.is_valid():
            s.save()
            return Response(s.data, status=status.HTTP_201_CREATED)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)


class AdminTrendingScholarshipsView(APIView):
    """GET /api/admin/scholarships/trending/  — top scholarships by saves/views"""
    permission_classes = [IsAdminUser]

    def get(self, request):
        qs = Scholarship.objects.filter(is_active=True).order_by(
            '-views_count', '-applications_count'
        )[:6]
        data = [
            {
                'id': s.id,
                'title': s.title,
                'type': s.type,
                'provider_name': s.provider.name if s.provider_id else '',
                'saves': s.views_count,
                'applications_count': s.applications_count,
                'days_remaining': s.days_remaining,
                'amount': str(s.amount) if s.amount else None,
                'currency': s.currency,
                'amount_type': s.amount_type,
            }
            for s in qs
        ]
        return Response({'results': data, 'count': len(data)})

class AdminVerificationProtocolView(APIView):
    """POST /api/admin/scholarships/documents/protocols/"""
    permission_classes = [IsAdminUser]

    def post(self, request):
        s = AdminVerificationProtocolSerializer(data=request.data)
        if s.is_valid():
            s.save()
            return Response(s.data, status=status.HTTP_201_CREATED)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)

