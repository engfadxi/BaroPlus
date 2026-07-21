from rest_framework import status, permissions
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework_simplejwt.tokens import RefreshToken
from django.db.models import Sum, Count, Avg

from .serializers import (
    RegisterSerializer,
    LoginSerializer,
    UserSerializer,
    UserProfileSerializer,
    ChangePasswordSerializer,
)
from .models import User, UserProfile


class RegisterView(APIView):
    """POST /api/auth/register/ — Create a new student account."""
    permission_classes = [permissions.AllowAny]

    def post(self, request):
        serializer = RegisterSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.save()

        tokens = RefreshToken.for_user(user)
        return Response({
            'message': 'Account created successfully.',
            'user': UserSerializer(user).data,
            'tokens': {
                'access': str(tokens.access_token),
                'refresh': str(tokens),
            },
        }, status=status.HTTP_201_CREATED)


class LoginView(APIView):
    """POST /api/auth/login/ — Authenticate and return JWT tokens."""
    permission_classes = [permissions.AllowAny]

    def post(self, request):
        serializer = LoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.validated_data['user']

        tokens = RefreshToken.for_user(user)
        return Response({
            'message': 'Login successful.',
            'user': UserSerializer(user).data,
            'tokens': {
                'access': str(tokens.access_token),
                'refresh': str(tokens),
            },
        })


class LogoutView(APIView):
    """POST /api/auth/logout/ — Blacklist the refresh token."""
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        try:
            refresh_token = request.data.get('refresh')
            if refresh_token:
                token = RefreshToken(refresh_token)
                token.blacklist()
            return Response({'message': 'Logged out successfully.'})
        except Exception:
            return Response(
                {'message': 'Logged out successfully.'},
                status=status.HTTP_200_OK,
            )


class ProfileView(APIView):
    """GET/PUT /api/auth/profile/ — View or update the authenticated user's profile."""
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        profile, _ = UserProfile.objects.get_or_create(user=request.user)
        serializer = UserProfileSerializer(profile)
        return Response(serializer.data)

    def put(self, request):
        profile, _ = UserProfile.objects.get_or_create(user=request.user)
        serializer = UserProfileSerializer(
            profile, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        serializer.save()

        # Also update User model fields if provided
        user = request.user
        if 'first_name' in request.data:
            user.first_name = request.data['first_name']
        if 'last_name' in request.data:
            user.last_name = request.data['last_name']
        if 'phone_number' in request.data:
            user.phone_number = request.data['phone_number']
        user.save()

        return Response(UserProfileSerializer(profile).data)


class ChangePasswordView(APIView):
    """POST /api/auth/change-password/ — Change the user's password."""
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        serializer = ChangePasswordSerializer(
            data=request.data, context={'request': request})
        serializer.is_valid(raise_exception=True)
        request.user.set_password(
            serializer.validated_data['new_password'])
        request.user.save()
        return Response({'message': 'Password changed successfully.'})


class DashboardView(APIView):
    """
    GET /api/auth/dashboard/ — Return aggregated dashboard data
    for the authenticated student.
    """
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        user = request.user
        profile, _ = UserProfile.objects.get_or_create(user=user)

        # Compute stats from exam submissions
        from apps.exams.models import StudentSubmission, ExamResult

        submissions = StudentSubmission.objects.filter(
            student=user, is_completed=True)
        total_exams = submissions.count()

        results = ExamResult.objects.filter(submission__student=user)
        avg_score = results.aggregate(avg=Avg('percentage'))['avg'] or 0
        exams_passed = results.filter(passed=True).count()

        # Ranking info
        from apps.ranking.models import Ranking
        latest_ranking = Ranking.objects.filter(
            student=user).order_by('-created_at').first()

        # Achievements
        from apps.ranking.models import StudentAchievement
        achievements_count = StudentAchievement.objects.filter(
            student=user).count()

        # XP calculation (sum of all exam scores)
        total_xp = results.aggregate(
            total=Sum('score'))['total'] or 0

        # Determine rank tier from XP
        rank_tier = 'Bronze I'
        if total_xp >= 5000:
            rank_tier = 'Diamond'
        elif total_xp >= 3000:
            rank_tier = 'Platinum'
        elif total_xp >= 2000:
            rank_tier = 'Gold II'
        elif total_xp >= 1000:
            rank_tier = 'Gold I'
        elif total_xp >= 500:
            rank_tier = 'Silver II'
        elif total_xp >= 200:
            rank_tier = 'Silver I'
        elif total_xp >= 100:
            rank_tier = 'Bronze II'

        return Response({
            'user': UserSerializer(user).data,
            'profile': UserProfileSerializer(profile).data,
            'stats': {
                'total_xp': float(total_xp),
                'rank_tier': rank_tier,
                'total_exams_taken': total_exams,
                'exams_passed': exams_passed,
                'average_score': round(float(avg_score), 1),
                'achievements_count': achievements_count,
                'total_study_hours': float(profile.total_study_hours),
                'daily_streak': 0,  # Placeholder — implement streak logic
            },
            'ranking': {
                'position': latest_ranking.position if latest_ranking else None,
                'rank_type': latest_ranking.rank_type if latest_ranking else None,
                'position_change': latest_ranking.position_change if latest_ranking else 0,
            } if latest_ranking else None,
        })
