from django import template
from django.db.models import Q
from django.utils import timezone

from games.models import Article, Game, PlayerProfile

register = template.Library()


@register.simple_tag
def get_pixel_admin_games():
    return Game.objects.all().order_by('sort_order', 'name')


@register.simple_tag
def pixel_admin_overview():
    now = timezone.now()
    return {
        'games': Game.objects.count(),
        'enabled_games': Game.objects.filter(is_enabled=True).count(),
        'players': PlayerProfile.objects.count(),
        'premium': PlayerProfile.objects.filter(
            is_premium=True
        ).filter(Q(premium_until__isnull=True) | Q(premium_until__gt=now)).count(),
        'published_articles': Article.objects.filter(is_published=True).count(),
    }
