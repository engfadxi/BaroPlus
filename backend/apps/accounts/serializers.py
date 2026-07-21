from rest_framework import serializers
from django.contrib.auth import authenticate
from .models import User, UserProfile


class RegisterSerializer(serializers.ModelSerializer):
    """Handles student registration."""
    password = serializers.CharField(write_only=True, min_length=8)
    password_confirm = serializers.CharField(write_only=True)
    first_name = serializers.CharField(required=True)
    last_name = serializers.CharField(required=True)

    class Meta:
        model = User
        fields = [
            'email', 'password', 'password_confirm',
            'first_name', 'last_name', 'phone_number',
        ]

    def validate(self, attrs):
        if attrs['password'] != attrs['password_confirm']:
            raise serializers.ValidationError(
                {'password_confirm': 'Passwords do not match.'})
        return attrs

    def create(self, validated_data):
        validated_data.pop('password_confirm')
        password = validated_data.pop('password')
        user = User.objects.create_user(
            password=password,
            role='student',
            **validated_data,
        )
        # Create the user profile automatically
        UserProfile.objects.create(
            user=user,
            first_name=validated_data.get('first_name', ''),
            last_name=validated_data.get('last_name', ''),
        )
        return user


class LoginSerializer(serializers.Serializer):
    """Handles email + password login."""
    email = serializers.EmailField()
    password = serializers.CharField(write_only=True)

    def validate(self, attrs):
        user = authenticate(
            username=attrs['email'],
            password=attrs['password'],
        )
        if not user:
            raise serializers.ValidationError(
                'Invalid email or password.')
        if not user.is_active:
            raise serializers.ValidationError(
                'This account has been deactivated.')
        attrs['user'] = user
        return attrs


class UserSerializer(serializers.ModelSerializer):
    """Returns user data for authenticated responses."""
    full_name = serializers.SerializerMethodField()

    class Meta:
        model = User
        fields = [
            'id', 'email', 'first_name', 'last_name', 'full_name',
            'role', 'phone_number',
            'is_verified', 'created_at',
        ]
        read_only_fields = ['id', 'email', 'role', 'is_verified', 'created_at']

    def get_full_name(self, obj):
        if obj.first_name and obj.last_name:
            return f"{obj.first_name} {obj.last_name}"
        return obj.email


class UserProfileSerializer(serializers.ModelSerializer):
    """Extended profile data."""
    user = UserSerializer(read_only=True)

    class Meta:
        model = UserProfile
        fields = [
            'user', 'first_name', 'last_name', 'bio',
            'date_of_birth', 'gender', 'city', 'region', 'country',
            'student_id', 'total_exams_taken', 'total_study_hours',
            'notifications_enabled', 'created_at',
        ]
        read_only_fields = ['total_exams_taken', 'total_study_hours', 'created_at']


class ChangePasswordSerializer(serializers.Serializer):
    """Handles password change for authenticated users."""
    old_password = serializers.CharField(write_only=True)
    new_password = serializers.CharField(write_only=True, min_length=8)

    def validate_old_password(self, value):
        user = self.context['request'].user
        if not user.check_password(value):
            raise serializers.ValidationError('Current password is incorrect.')
        return value
