from functools import wraps
from itertools import chain

from django import forms
from django.conf import settings
from django.contrib.auth.decorators import login_required
from django.contrib.auth.models import User
from django.core.exceptions import PermissionDenied
from django.core.paginator import Paginator
from django.db.models import Q
from django.shortcuts import get_object_or_404, redirect, render
from django.utils import timezone
from datetime import timedelta
from django.utils.crypto import constant_time_compare
from django.views.decorators.http import require_http_methods, require_POST

from .models import (
    Article, ChatRoomMessage, CommunityReport, ControlAuditLog, DirectMessage,
    Game, PlayerProfile, SiteSettings,
)


def pixel_owner_required(view):
    @wraps(view)
    @login_required(login_url='/auth/google/')
    def wrapped(request, *args, **kwargs):
        owner_email = (getattr(settings, 'PIXEL_ADMIN_EMAIL', '') or '').strip().lower()
        try:
            profile = request.user.player_profile
        except PlayerProfile.DoesNotExist:
            raise PermissionDenied
        verified_sub = request.session.get('pixel_google_verified_sub', '')
        if not owner_email or request.user.email.strip().lower() != owner_email:
            raise PermissionDenied
        # Existing browser sessions predate the Google-sub check. Re-authenticate
        # the owner once instead of showing a confusing 403 page.
        if not verified_sub:
            return redirect('/auth/google/')
        if not constant_time_compare(str(verified_sub), str(profile.google_sub)):
            raise PermissionDenied
        return view(request, *args, **kwargs)
    return wrapped


def _audit(request, action, target_type='', target_id='', details=None):
    ControlAuditLog.objects.create(
        admin_user=request.user,
        action=action,
        target_type=target_type,
        target_id=str(target_id or ''),
        details=details or {},
    )


class GameForm(forms.ModelForm):
    class Meta:
        model = Game
        fields = ('name', 'slug', 'description', 'category', 'sort_order',
                  'is_visible', 'is_enabled', 'is_new', 'game_data')


class ArticleForm(forms.ModelForm):
    class Meta:
        model = Article
        fields = ('title', 'slug', 'category', 'description', 'cover',
                  'content', 'is_published')


@pixel_owner_required
def control_dashboard(request):
    context = {
        'games_count': Game.objects.count(),
        'users_count': User.objects.count(),
        'articles_count': Article.objects.count(),
        'reports_count': CommunityReport.objects.filter(is_reviewed=False).count(),
        'direct_count': DirectMessage.objects.count(),
        'room_count': ChatRoomMessage.objects.count(),
        'owner_email': settings.PIXEL_ADMIN_EMAIL,
    }
    return render(request, 'games/control/dashboard.html', context)


@pixel_owner_required
def control_games(request):
    query = request.GET.get('q', '').strip()[:100]
    games = Game.objects.all()
    if query:
        games = games.filter(Q(name__icontains=query) | Q(slug__icontains=query))
    return render(request, 'games/control/games.html', {'games': games, 'query': query})


@pixel_owner_required
@require_http_methods(['GET', 'POST'])
def control_game_edit(request, pk=None):
    instance = get_object_or_404(Game, pk=pk) if pk else None
    form = GameForm(request.POST or None, request.FILES or None, instance=instance)
    if request.method == 'POST' and form.is_valid():
        game = form.save()
        _audit(request, 'game_saved', 'game', game.pk, {'slug': game.slug})
        return redirect('pixel_control_games')
    return render(request, 'games/control/form.html', {
        'form': form, 'heading': 'Новая игра' if instance is None else 'Редактирование игры',
        'back_url': '/control-room/games/',
    })


@pixel_owner_required
def control_users(request):
    query = request.GET.get('q', '').strip()[:100]
    players = User.objects.select_related('player_profile').all().order_by('-date_joined')
    if query:
        players = players.filter(
            Q(player_profile__nickname__icontains=query) |
            Q(email__icontains=query) | Q(username__icontains=query)
        )
    page = Paginator(players, 50).get_page(request.GET.get('page'))
    return render(request, 'games/control/users.html', {
        'players': page, 'query': query,
    })


@pixel_owner_required
@require_http_methods(['POST'])
def control_user_premium(request, user_id):
    target = get_object_or_404(User, pk=user_id)
    if target.pk == request.user.pk:
        return redirect('/control-room/users/')
    profile = PlayerProfile.objects.filter(user=target).first()
    if profile is None:
        base = (target.first_name or target.username or 'Игрок').strip()[:32]
        nickname = base
        suffix = 1
        while PlayerProfile.objects.filter(nickname__iexact=nickname).exists():
            ending = ' (' + str(suffix) + ')'
            nickname = base[:32 - len(ending)] + ending
            suffix += 1
        profile = PlayerProfile.objects.create(
            user=target, google_sub='legacy_' + str(target.pk), nickname=nickname,
        )
    action = request.POST.get('action', 'enable')
    if action == 'disable':
        profile.is_premium = False
        profile.premium_until = None
        profile.save(update_fields=['is_premium', 'premium_until'])
        _audit(request, 'premium_revoked', 'user', target.pk, {'nickname': profile.nickname})
    else:
        try:
            days = int(request.POST.get('days', '30'))
        except (TypeError, ValueError):
            days = 30
        if days not in (30, 90, 365, 0):
            days = 30
        profile.is_premium = True
        profile.premium_until = timezone.now() + timedelta(days=days) if days else None
        profile.save(update_fields=['is_premium', 'premium_until'])
        _audit(request, 'premium_granted', 'user', target.pk, {
            'nickname': profile.nickname, 'days': days,
        })
    return redirect('/control-room/users/')


@pixel_owner_required
def control_messages(request):
    direct_page = Paginator(
        DirectMessage.objects.select_related('sender', 'recipient').order_by('-created_at'), 100
    ).get_page(request.GET.get('direct_page'))
    group_page = Paginator(
        ChatRoomMessage.objects.select_related('sender', 'room').order_by('-created_at'), 100
    ).get_page(request.GET.get('group_page'))
    _audit(request, 'messages_viewed', 'messages', '', {
        'direct_page': direct_page.number,
        'group_page': group_page.number,
    })
    return render(request, 'games/control/messages.html', {
        'direct_page': direct_page,
        'group_page': group_page,
    })

@pixel_owner_required
def control_articles(request):
    return render(request, 'games/control/articles.html', {
        'articles': Article.objects.all(),
    })


@pixel_owner_required
@require_http_methods(['GET', 'POST'])
def control_article_edit(request, pk=None):
    instance = get_object_or_404(Article, pk=pk) if pk else None
    form = ArticleForm(request.POST or None, request.FILES or None, instance=instance)
    if request.method == 'POST' and form.is_valid():
        article = form.save()
        _audit(request, 'article_saved', 'article', article.pk, {'slug': article.slug})
        return redirect('pixel_control_articles')
    return render(request, 'games/control/form.html', {
        'form': form, 'heading': 'Новая статья' if instance is None else 'Редактирование статьи',
        'back_url': '/control-room/articles/',
    })


@pixel_owner_required
@require_http_methods(['GET', 'POST'])
def control_settings(request):
    site_settings, _ = SiteSettings.objects.get_or_create(pk=1)
    if request.method == 'POST':
        site_settings.christmas_mode = request.POST.get('christmas_mode') == 'on'
        site_settings.save()
        _audit(request, 'site_settings_saved', 'site_settings', 1,
               {'christmas_mode': site_settings.christmas_mode})
        return redirect('pixel_control_settings')
    return render(request, 'games/control/settings.html', {'site_settings': site_settings})


@pixel_owner_required
def control_reports(request):
    reports = CommunityReport.objects.select_related('reporter', 'reported_user').all()[:250]
    return render(request, 'games/control/reports.html', {'reports': reports})


@pixel_owner_required
@require_POST
def control_premium_preview(request):
    request.session['pixel_premium_preview'] = True
    _audit(request, 'premium_preview_enabled', 'session')
    return redirect('/')


@pixel_owner_required
@require_POST
def control_premium_preview_off(request):
    request.session.pop('pixel_premium_preview', None)
    _audit(request, 'premium_preview_disabled', 'session')
    return redirect('/control-room/')


@pixel_owner_required
def control_logs(request):
    logs = ControlAuditLog.objects.select_related('admin_user').all()[:250]
    return render(request, 'games/control/logs.html', {'logs': logs})
