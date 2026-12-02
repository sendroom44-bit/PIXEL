from django.conf import settings

from .models import PlayerProfile


def has_premium_access(request):
    if not request.user.is_authenticated:
        return False
    owner_email = (getattr(settings, 'PIXEL_ADMIN_EMAIL', '') or '').strip().lower()
    if (request.session.get('pixel_premium_preview') and owner_email
            and request.user.email.strip().lower() == owner_email):
        return True
    try:
        profile = request.user.player_profile
    except PlayerProfile.DoesNotExist:
        return False
    return profile.is_premium_active
