from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from apps.exams.models import StudentSubmission, PerformanceAnalytics

CAREER_MAPPINGS = {
    "Math": {
        "careers": [
            {"title": "Software Engineer", "icon": "code", "desc": "Logical reasoning and math scores suggest aptitude for algorithm design.", "avatars": ["MI", "STN"]},
            {"title": "Data Scientist", "icon": "storage", "desc": "High math proficiency aligns perfectly with data modeling and analytics.", "avatars": ["UC", "CAL"]}
        ]
    },
    "Physics": {
        "careers": [
            {"title": "Mechanical Engineer", "icon": "engineering", "desc": "Strong physics foundation indicates readiness for applied mechanics.", "avatars": ["MI", "GT"]},
            {"title": "Astrophysicist", "icon": "rocket_launch", "desc": "Exceptional physics scores match the rigor needed for space sciences.", "avatars": ["CAL", "UC"]}
        ]
    },
    "Biology": {
        "careers": [
            {"title": "Medical Doctor", "icon": "medical_services", "desc": "Excellent biology scores show readiness for pre-med tracks.", "avatars": ["JH", "HU"]},
            {"title": "Biotechnologist", "icon": "biotech", "desc": "Deep understanding of biological systems matches biotech innovation.", "avatars": ["STN", "UC"]}
        ]
    },
    "Chemistry": {
        "careers": [
            {"title": "Chemical Engineer", "icon": "science", "desc": "Top chemistry scores suggest aptitude for industrial chemical design.", "avatars": ["MI", "CAL"]},
            {"title": "Pharmacist", "icon": "medication", "desc": "Strong grasp of chemistry aligns with pharmaceutical sciences.", "avatars": ["NC", "PU"]}
        ]
    },
    "English": {
        "careers": [
            {"title": "Journalist", "icon": "edit_document", "desc": "High language proficiency indicates strong communication skills.", "avatars": ["CU", "NU"]},
            {"title": "Corporate Lawyer", "icon": "gavel", "desc": "Strong analytical reading and writing scores match pre-law tracks.", "avatars": ["HU", "YU"]}
        ]
    },
    "History": {
        "careers": [
            {"title": "Historian", "icon": "history_edu", "desc": "Deep historical understanding aligns with archival and research roles.", "avatars": ["YU", "PU"]},
            {"title": "Policy Analyst", "icon": "public", "desc": "Strong grasp of historical context prepares for public policy.", "avatars": ["GU", "GW"]}
        ]
    },
    "Arts": {
        "careers": [
            {"title": "Graphic Designer", "icon": "palette", "desc": "High creative aptitude suggests success in visual communications.", "avatars": ["RI", "PA"]},
            {"title": "UX/UI Designer", "icon": "web", "desc": "Creative skills mixed with logic perfectly fits user experience design.", "avatars": ["CM", "STN"]}
        ]
    }
}

class CareerGuidanceView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        user = request.user
        
        # 1. Check Unlock Criteria: At least 1 completed Smart Exam in 5 different subjects.
        completed_smart_exams = StudentSubmission.objects.filter(
            student=user,
            exam__exam_type='smart_exam',
            is_completed=True
        ).values('exam__subject').distinct()
        
        unique_subject_count = completed_smart_exams.count()
        required_subjects = 5
        
        if unique_subject_count < required_subjects:
            return Response({
                "is_unlocked": False,
                "completed_subjects": unique_subject_count,
                "required_subjects": required_subjects,
                "message": f"Complete {required_subjects - unique_subject_count} more Smart Exams in different subjects to unlock AI Career Guidance."
            })
            
        # 2. Unlocked Logic: Fetch Performance Analytics for the user across all subjects
        analytics = PerformanceAnalytics.objects.filter(student=user).select_related('subject')
        
        if not analytics.exists():
            # Edge case fallback if analytics haven't generated yet
            return Response({
                "is_unlocked": False,
                "completed_subjects": unique_subject_count,
                "required_subjects": required_subjects,
                "message": "We are still analyzing your performance data. Check back soon."
            })
            
        # Sort analytics by average score to find strong and weak subjects
        sorted_analytics = list(analytics)
        sorted_analytics.sort(key=lambda x: x.average_score, reverse=True)
        
        strongest = sorted_analytics[0]
        weakest = sorted_analytics[-1] if len(sorted_analytics) > 1 else sorted_analytics[0]
        
        # Calculate overall potential score (average of top 4 subjects if available)
        top_4 = sorted_analytics[:4]
        avg_score = sum([a.average_score for a in top_4]) / len(top_4)
        potential_score = int(avg_score)
        
        # Generate algorithmic recommendations based on top 2 strongest subjects
        recommended_paths = []
        for a in sorted_analytics[:2]:
            # Look up mapping. Fallback to a generic tech/admin mapping if subject not in list
            subject_name = a.subject.name
            
            # Sub-string match in case subject is "Mathematics" instead of "Math"
            mapping = None
            for key in CAREER_MAPPINGS.keys():
                if key.lower() in subject_name.lower() or subject_name.lower() in key.lower():
                    mapping = CAREER_MAPPINGS[key]
                    break
                    
            if not mapping:
                # Generic fallback if no specific map is found
                mapping = {
                    "careers": [
                        {"title": f"{subject_name} Specialist", "icon": "school", "desc": f"Your scores in {subject_name} indicate a strong capability for specialized roles.", "avatars": ["UN", "IV"]},
                    ]
                }
            
            for idx, career in enumerate(mapping["careers"]):
                # Create match percentage dynamically based on average_score but slightly varied
                match_pct = min(99, int(a.average_score) + (5 - idx*3)) 
                
                recommended_paths.append({
                    "title": career["title"],
                    "match_text": f"{match_pct}% Match",
                    "description": career["desc"],
                    "icon": career["icon"],
                    "avatar_labels": career["avatars"]
                })
                
                # Limit to 3 paths total
                if len(recommended_paths) >= 3:
                    break
            
            if len(recommended_paths) >= 3:
                break
        
        # Format response
        return Response({
            "is_unlocked": True,
            "potential_score": potential_score,
            "strong_subject": {
                "title": strongest.subject.name,
                "label": "STRONG",
                "percent": float(strongest.average_score) / 100.0,
                "percent_text": f"{int(strongest.average_score)}nd Percentile",
                "bg_hex": "#ECFDF5",
                "primary_hex": "#10B981",
                "icon": "trending_up"
            },
            "focus_area": {
                "title": weakest.subject.name,
                "label": "FOCUS AREA",
                "percent": float(weakest.average_score) / 100.0,
                "percent_text": f"{int(weakest.average_score)}th Percentile",
                "bg_hex": "#FFFBEB",
                "primary_hex": "#F59E0B",
                "icon": "trending_flat"
            },
            "recommended_paths": recommended_paths
        })
