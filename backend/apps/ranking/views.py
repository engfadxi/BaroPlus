from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status, permissions
from django.conf import settings
import redis
import json
from apps.accounts.models import User
from .models import Ranking

# Initialize Redis client
redis_url = getattr(settings, 'REDIS_URL', 'redis://localhost:6379/1')
redis_client = redis.from_url(redis_url)

class LeaderboardView(APIView):
    """
    Returns a global leaderboard ranking students by their total_xp gained from exams.
    """
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        # Query top 50 students sorted by total_xp descending
        top_students = User.objects.filter(role='student', total_xp__gt=0).order_by('-total_xp')[:50]
        
        leaderboard_data = []
        for rank, user in enumerate(top_students, 1):
            leaderboard_data.append({
                'rank': rank,
                'user_id': user.id,
                'name': f"{user.first_name} {user.last_name}",
                'score': float(user.total_xp),
                'profile_pic': user.profile_picture.url if user.profile_picture else None
            })
                
        return Response({
            'scope': 'global',
            'leaderboard': leaderboard_data,
            'cached': False
        })

class UpdateScoreView(APIView):
    """
    Updates student score after exam submission.
    """
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        user = request.user
        new_xp = request.data.get('xp_gain', 0)
        
        # Update DB only
        user.total_xp += new_xp
        user.save()
            
        return Response({'status': 'success', 'total_xp': user.total_xp})

from .models import StudentAchievement, Certificate
from .serializers import StudentAchievementSerializer, CertificateSerializer
from rest_framework.parsers import MultiPartParser, FormParser

class CertificatesAndAchievementsView(APIView):
    """
    GET: List all achievements and certificates for the current user.
    POST: Upload a new external certificate.
    """
    permission_classes = [permissions.IsAuthenticated]
    parser_classes = [MultiPartParser, FormParser]

    def get(self, request):
        user = request.user
        
        achievements = StudentAchievement.objects.filter(student=user).order_by('display_order', '-earned_at')
        certificates = Certificate.objects.filter(student=user).order_by('-date_issued')
        
        achievements_data = StudentAchievementSerializer(achievements, many=True).data
        certificates_data = CertificateSerializer(certificates, many=True).data
        
        return Response({
            'achievements': achievements_data,
            'certificates': certificates_data
        }, status=status.HTTP_200_OK)

    def post(self, request):
        serializer = CertificateSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save(student=request.user, is_internal=False)
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)
