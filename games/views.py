import hmac
import json
import logging
import secrets
import time
from datetime import timedelta
from decimal import Decimal
from urllib.parse import urlencode
from urllib.request import Request, urlopen
from urllib.error import URLError, HTTPError

from django.conf import settings
from django.core import signing
from django.contrib import messages
from django.contrib.auth import login, logout
from django.contrib.auth.decorators import login_required, user_passes_test
from django.contrib.auth.models import User
from django.http import HttpResponseBadRequest, JsonResponse
from django.shortcuts import render, get_object_or_404, redirect
from django.utils import timezone
from django.views.decorators.http import require_POST, require_http_methods
from django.db import transaction, DatabaseError
from django.db.models import Case, When, IntegerField, Q, F
from django.utils.crypto import get_random_string
from django.contrib.auth.decorators import login_required

from .models import Game, Article, PlayerProfile, TankRoom, TankGarage, SitePresence, ChernobylFishingSave, PlayerGameSave, FriendRequest, UserBlock, PlayerInventory, PlayerAchievement, WalletTransaction
from .premium_access import has_premium_access

logger = logging.getLogger(__name__)


def site_presence(request):
    if not request.session.session_key:
        request.session.create()
    SitePresence.objects.update_or_create(
            session_key=request.session.session_key,
            defaults={'user': request.user if request.user.is_authenticated else None, 'last_seen': timezone.now()},
        )
    cutoff = timezone.now() - timedelta(minutes=2)
    SitePresence.objects.filter(last_seen__lt=cutoff).delete()
    return JsonResponse({'online': SitePresence.objects.filter(last_seen__gte=cutoff).count()})


def car_chase(request):
    return render(request, 'games/car_chase.html')


def premium(request):
    profile = PlayerProfile.objects.filter(user=request.user).first() if request.user.is_authenticated else None
    return render(request, 'games/premium.html', {
        'profile': profile, 'has_premium': has_premium_access(request),
    })


def home(request):
    Game.objects.get_or_create(slug='car-factory', defaults={'name': 'АВТОЗАВОД — Сборка машин', 'description': 'Собирай легендарные автомобили и автобусы по деталям в виртуальном гараже.', 'category': 'other', 'sort_order': 52, 'is_visible': True, 'is_enabled': True, 'is_new': True})
    Game.objects.get_or_create(
        slug='neon_runner',
        defaults={
            'name': 'NEON RUNNER',
            'description': 'Платформер о курьере Кае: три мира, ловушки, дроны и энергетические сферы.',
            'category': 'arcade',
            'sort_order': 45,
            'is_visible': True,
            'is_enabled': True,
            'is_new': True,
        },
    )
    Game.objects.get_or_create(slug='deep-expedition', defaults={'name': 'ГЛУБИНА — Подводная экспедиция', 'description': 'Исследуй морское дно, изучай затонувшие объекты и модернизируй батискаф.', 'category': 'other', 'sort_order': 53, 'is_visible': True, 'is_enabled': True, 'is_new': True})
    Game.objects.get_or_create(slug='postal-service', defaults={'name': 'ПОЧТОВАЯ СЛУЖБА', 'description': 'Управляй сортировочным центром, распределяй отправления и развивай отделение.', 'category': 'other', 'sort_order': 54, 'is_visible': True, 'is_enabled': True, 'is_new': True})
    Game.objects.get_or_create(slug='connect-dots', defaults={'name': 'СОЕДИНИ ТОЧКИ', 'description': 'Большая коллекция рисунков: соединяй точки по порядку, не трать лишние ходы и открывай новые уровни.', 'category': 'logic', 'sort_order': 56, 'is_visible': True, 'is_enabled': True, 'is_new': True})
    Game.objects.get_or_create(slug='car-chase', defaults={'name': 'ПОГОНЯ — Ночной город', 'description': 'Бесплатная аркада: садись в разные машины, собирай жетоны и продержись в ночной городской погоне.', 'category': 'arcade', 'sort_order': 58, 'is_visible': True, 'is_enabled': True, 'is_new': True})
    Game.objects.get_or_create(slug='authority-3d', defaults={'name': 'КРИМИНАЛЬНЫЙ АВТОРИТЕТ — 3D', 'description': 'Сюжетное 3D-приключение в атмосфере 1996 года. Ранний доступ: проект активно разрабатывается.', 'category': 'other', 'sort_order': 57, 'is_visible': True, 'is_enabled': True, 'is_new': True})
    authority_two, _ = Game.objects.get_or_create(slug='authority-2', defaults={'name': 'КРИМИНАЛЬНЫЙ АВТОРИТЕТ 2', 'description': 'Вторая часть сюжетной игры: городские задания, расследование и тайна Андрея Жукова. Обе части доступны бесплатно.', 'category': 'other', 'sort_order': 59, 'is_visible': True, 'is_enabled': True, 'is_new': True})
    if 'PIXEL PREMIUM' in (authority_two.description or ''):
        authority_two.description = 'Вторая часть сюжетной игры: городские задания, расследование и тайна Андрея Жукова. Обе части доступны бесплатно.'
        authority_two.save(update_fields=['description'])
    Game.objects.get_or_create(slug='mechanism-lab', defaults={'name': 'МЕХАНИЧЕСКАЯ ЛАБОРАТОРИЯ', 'description': 'Собирай механизмы из компонентов, соединяй приводы и проходи инженерные чертежи.', 'category': 'logic', 'sort_order': 55, 'is_visible': True, 'is_enabled': True, 'is_new': True})
    Game.objects.get_or_create(slug='garden-defense', defaults={'name': 'САДОВАЯ ОБОРОНА', 'description': 'Стратегия в реальном времени: выращивай защитные растения, собирай солнечную энергию и отражай волны садовых захватчиков.', 'category': 'other', 'sort_order': 60, 'is_visible': True, 'is_enabled': True, 'is_new': True})
    home_order = ['football', 'basketball', 'tictactoe', 'simpsons', 'chess', 'breakout', 'prison-pacman-2', 'paint', 'mahjong']
    games = Game.objects.filter(
        is_visible=True, is_enabled=True
    ).exclude(slug='authority-3d').order_by(
        Case(
            *[When(slug=slug, then=pos) for pos, slug in enumerate(home_order)],
            default=len(home_order),
            output_field=IntegerField(),
        ),
        'sort_order',
        'name',
    )
    profile = PlayerProfile.objects.filter(user=request.user).first() if request.user.is_authenticated else None
    homepage_theme = profile.homepage_theme if profile and has_premium_access(request) else 'classic'
    return render(request, 'games/home.html', {
        'games': games, 'homepage_theme': homepage_theme,
        'has_premium': has_premium_access(request),
        'premium_preview': bool(request.session.get('pixel_premium_preview')),
    })


def login_page(request):
    if request.user.is_authenticated:
        return redirect('account')
    return render(request, 'games/login.html')


def google_login(request):
    if not settings.GOOGLE_CLIENT_ID or not settings.GOOGLE_CLIENT_SECRET:
        messages.error(request, 'Вход через Google пока не настроен. Администратору нужно добавить OAuth-ключи в Render.')
        return redirect('login')
    # Sign the OAuth state itself instead of storing it only in the session.
    # Google may return the callback to a fresh Render worker/session, so the
    # callback must be verifiable without relying on the pre-redirect cookie.
    state = signing.dumps(secrets.token_urlsafe(32), salt='pixel-google-oauth-state')
    params = {
        'client_id': settings.GOOGLE_CLIENT_ID,
        'redirect_uri': settings.GOOGLE_REDIRECT_URI,
        'response_type': 'code',
        'scope': 'openid email profile',
        'state': state,
        'prompt': 'select_account',
    }
    return redirect('https://accounts.google.com/o/oauth2/v2/auth?' + urlencode(params))


def google_callback(request):
    error = request.GET.get('error')
    if error:
        messages.error(request, 'Вход через Google отменён или не выполнен.')
        return redirect('login')

    returned_state = request.GET.get('state', '')
    try:
        # The signature prevents state tampering; the short lifetime prevents
        # stale authorization attempts. OAuth authorization codes are one-use.
        signing.loads(returned_state, salt='pixel-google-oauth-state', max_age=600)
    except signing.BadSignature:
        logger.warning('Google OAuth callback rejected: invalid or expired state')
        return HttpResponseBadRequest('Проверка безопасности не пройдена. Вернитесь на страницу входа и попробуйте снова.')
    request.session.pop('google_oauth_state', None)

    code = request.GET.get('code')
    if not code:
        messages.error(request, 'Google не вернул код авторизации. Попробуйте ещё раз.')
        return redirect('login')

    token_payload = urlencode({
        'code': code,
        'client_id': settings.GOOGLE_CLIENT_ID,
        'client_secret': settings.GOOGLE_CLIENT_SECRET,
        'redirect_uri': settings.GOOGLE_REDIRECT_URI,
        'grant_type': 'authorization_code',
    }).encode('utf-8')
    oauth_stage = 'token_exchange'
    try:
        token_request = Request(
            'https://oauth2.googleapis.com/token',
            data=token_payload,
            headers={'Content-Type': 'application/x-www-form-urlencoded'},
            method='POST',
        )
        with urlopen(token_request, timeout=12) as response:
            token_data = json.loads(response.read().decode('utf-8'))
        access_token = token_data.get('access_token')
        if not access_token:
            raise ValueError('Google не выдал access token')

        oauth_stage = 'userinfo'
        userinfo_request = Request(
            'https://www.googleapis.com/oauth2/v3/userinfo',
            headers={'Authorization': 'Bearer ' + access_token},
        )
        with urlopen(userinfo_request, timeout=12) as response:
            google_data = json.loads(response.read().decode('utf-8'))
    except HTTPError as exc:
        # Log only Google's error code/description and HTTP status.
        # Never log tokens, client secrets, authorization codes or request headers.
        try:
            error_body = json.loads(exc.read().decode('utf-8'))
        except (ValueError, UnicodeDecodeError):
            error_body = {}
        logger.error(
            'Google OAuth failed at %s: HTTP %s; error=%s; description=%s',
            oauth_stage,
            exc.code,
            str(error_body.get('error', 'unknown'))[:100],
            str(error_body.get('error_description', ''))[:300],
        )
        messages.error(request, 'Не удалось подтвердить аккаунт Google. Попробуйте войти ещё раз.')
        return redirect('login')
    except URLError as exc:
        logger.error('Google OAuth connection failed at %s: %s', oauth_stage, str(exc.reason)[:300])
        messages.error(request, 'Не удалось связаться с Google. Попробуйте войти ещё раз.')
        return redirect('login')
    except (TimeoutError, ValueError, KeyError) as exc:
        logger.error('Google OAuth response failed at %s: %s', oauth_stage, str(exc)[:300])
        messages.error(request, 'Google вернул неожиданный ответ. Попробуйте войти ещё раз.')
        return redirect('login')

    google_sub = str(google_data.get('sub', '')).strip()
    email = str(google_data.get('email', '')).strip().lower()
    verified = google_data.get('email_verified') is True or str(google_data.get('email_verified', '')).lower() == 'true'
    if not google_sub or not email or not verified:
        messages.error(request, 'Google не подтвердил адрес почты. Используйте подтверждённый Google-аккаунт.')
        return redirect('login')

    profile = PlayerProfile.objects.select_related('user').filter(google_sub=google_sub).first()
    if profile:
        user = profile.user
        profile.avatar_url = google_data.get('picture', '')[:500]
        profile.save(update_fields=['avatar_url'])
        if user.email != email:
            user.email = email
            user.save(update_fields=['email'])
    else:
        base_username = 'google_' + google_sub
        username = base_username[:150]
        user = User.objects.filter(username=username).first()
        if user is None:
            user = User(username=username, email=email, first_name=str(google_data.get('given_name', ''))[:150])
            user.set_unusable_password()
            user.save()
        display_name = str(google_data.get('name') or google_data.get('given_name') or 'Игрок PIXEL').strip()
        nickname = _unique_nickname(display_name)
        profile = PlayerProfile.objects.create(
            user=user,
            google_sub=google_sub,
            nickname=nickname,
            avatar_url=str(google_data.get('picture', ''))[:500],
        )

    login(request, user, backend='django.contrib.auth.backends.ModelBackend')
    # Explicitly issue a persistent player session (not a browser-session cookie).
    request.session.set_expiry(settings.SESSION_COOKIE_AGE)
    request.session.pop('google_oauth_state', None)
    request.session['pixel_google_verified_sub'] = google_sub
    if email == (getattr(settings, 'PIXEL_ADMIN_EMAIL', 'sendroom44@gmail.com') or '').strip().lower():
        # The verified owner account also receives Django's staff flag so the
        # existing PIXEL world editor remains available. No other account can
        # reach this branch without Google's verified owner email.
        if not user.is_staff:
            user.is_staff = True
            user.save(update_fields=['is_staff'])
        return redirect('/control-room/')
    request.session.pop('pixel_google_verified_sub', None)
    return redirect('account')


def _unique_nickname(value, exclude_profile_id=None):
    cleaned = ''.join(ch for ch in value if ch.isalnum() or ch in ' _-').strip()
    cleaned = ' '.join(cleaned.split())[:32] or 'Игрок'
    candidate = cleaned
    number = 1
    while PlayerProfile.objects.filter(nickname__iexact=candidate).exclude(pk=exclude_profile_id).exists():
        suffix = ' (' + str(number) + ')'
        candidate = cleaned[:32 - len(suffix)] + suffix
        number += 1
    return candidate


@login_required(login_url='login')
def account(request):
    profile, created = PlayerProfile.objects.get_or_create(
        user=request.user,
        defaults={
            'google_sub': 'legacy_' + str(request.user.pk),
            'nickname': _unique_nickname(request.user.first_name or request.user.username),
        },
    )
    if request.method == 'POST':
        if 'homepage_theme' in request.POST:
            from .premium_access import has_premium_access
            theme = request.POST.get('homepage_theme', 'classic')
            allowed_themes = {'classic', 'midnight', 'ocean', 'forest', 'sunset'}
            if not has_premium_access(request):
                messages.error(request, 'Оформление главной страницы доступно только PIXEL PREMIUM.')
            elif theme not in allowed_themes:
                messages.error(request, 'Неизвестная тема оформления.')
            else:
                profile.homepage_theme = theme
                profile.save(update_fields=['homepage_theme'])
                messages.success(request, 'Оформление главной страницы сохранено.')
            if request.POST.get('next') == 'home':
                return redirect('home')
            return redirect('account')
        if 'bio' in request.POST:
            bio = request.POST.get('bio', '').strip()[:240]
            profile.bio = bio
            profile.save(update_fields=['bio'])
            messages.success(request, 'Описание профиля сохранено.')
            return redirect('account')
        requested_nickname = request.POST.get('nickname', '').strip()
        if profile.nickname_changed_at and timezone.now() < profile.nickname_changed_at + timedelta(hours=48):
            available_at = profile.nickname_changed_at + timedelta(hours=48)
            messages.error(request, 'Никнейм можно будет изменить ' + timezone.localtime(available_at).strftime('%d.%m.%Y в %H:%M') + '.')
        elif not requested_nickname:
            messages.error(request, 'Введи новый никнейм.')
        elif len(requested_nickname) > 32:
            messages.error(request, 'Никнейм должен быть не длиннее 32 символов.')
        else:
            new_nickname = _unique_nickname(requested_nickname, profile.pk)
            if new_nickname == profile.nickname:
                messages.info(request, 'Этот никнейм уже установлен.')
            else:
                profile.nickname = new_nickname
                profile.nickname_changed_at = timezone.now()
                profile.save(update_fields=['nickname', 'nickname_changed_at'])
                messages.success(request, 'Никнейм обновлён: ' + new_nickname)
        return redirect('account')
    # The profile must remain usable even if an older deployment is missing
    # the optional cloud-save table; log the database issue instead of turning
    # the entire account page into HTTP 500.
    try:
        game_saves = list(PlayerGameSave.objects.filter(user=request.user).order_by('-updated_at'))
    except DatabaseError:
        logger.exception('Could not load cloud game saves for PIXEL user_id=%s', request.user.pk)
        game_saves = []
    equipped_items = PlayerInventory.objects.filter(user=request.user, is_equipped=True).select_related('item')
    equipped_frame = next((row for row in equipped_items if row.item.item_type == 'profile_frame'), None)
    equipped_title = next((row for row in equipped_items if row.item.item_type == 'title'), None)
    equipped_effect = next((row for row in equipped_items if row.item.item_type == 'profile_effect'), None)
    achievements = PlayerAchievement.objects.filter(user=request.user).select_related('achievement')[:4]
    return render(request, 'games/account.html', {
        'profile': profile, 'game_saves': game_saves,
        'has_premium': has_premium_access(request),
        'equipped_frame': equipped_frame, 'equipped_title': equipped_title,
        'equipped_effect': equipped_effect, 'achievements': achievements,
    })


@require_POST
def logout_view(request):
    logout(request)
    return redirect('home')


def mahjong(request):
    return render(request, 'games/mahjong.html')


def football(request):
    return render(request, 'games/football.html')


def basketball(request):
    return render(request, 'games/basketball.html')


def tictactoe(request):
    return render(request, 'games/tictactoe.html')


def simpsons(request):
    return render(request, 'games/simpsons.html')


def chess(request):
    return render(request, 'games/chess.html')


def breakout(request):
    return render(request, 'games/breakout.html')


def prison_pacman(request):
    return render(request, 'games/prison_pacman.html')


def prison_pacman2(request):
    return render(request, 'games/prison_pacman2.html')


def paint(request):
    return render(request, 'games/paint.html')


def city_simulator(request):
    return render(request, 'games/city_simulator.html')


def christmas_tower(request):
    return render(request, 'games/christmas_tower.html')


def santa_delivery(request):
    return render(request, 'games/santa_delivery.html')


def match3(request):
    return render(request, 'games/match3.html')


def chernobyl_fishing(request):
    return render(request, 'games/chernobyl_fishing.html')


def chernobyl_fishing_load(request):
    if not request.user.is_authenticated:
        return JsonResponse({'authenticated': False, 'save': None})
    saved = ChernobylFishingSave.objects.filter(user=request.user).first()
    return JsonResponse({
        'authenticated': True,
        'save': saved.state if saved else None,
        'updated_at': saved.updated_at.isoformat() if saved else None,
    })


@login_required(login_url='login')
@require_POST
def chernobyl_fishing_save(request):
    if len(request.body) > 100000:
        return JsonResponse({'error': 'Слишком большой файл сохранения.'}, status=413)
    try:
        payload = json.loads(request.body.decode('utf-8'))
        state = payload.get('state')
        if not isinstance(state, dict):
            raise ValueError('Некорректное сохранение')
    except (ValueError, UnicodeDecodeError, AttributeError):
        return JsonResponse({'error': 'Не удалось прочитать сохранение.'}, status=400)

    # Keep the stored game state bounded and JSON-safe.
    numeric_limits = {
        'health': 100, 'radiation': 100, 'hunger': 100, 'energy': 100,
        'level': 1000, 'xp': 1000000, 'caught': 10000000, 'trips': 1000000,
        'money': 100000000, 'rod': 3, 'suit': 1, 'mask': 1, 'bait': 100000,
        'food': 100000, 'medkits': 100000, 'fictionalMedicine': 100000,
    }
    for key, maximum in numeric_limits.items():
        if key in state:
            try:
                state[key] = max(0, min(maximum, int(state[key])))
            except (TypeError, ValueError):
                state[key] = 0
    try:
        state['location'] = max(0, min(6, int(state.get('location', 0) or 0)))
    except (TypeError, ValueError):
        state['location'] = 0
    state['fish'] = state.get('fish', []) if isinstance(state.get('fish', []), list) else []
    state['fish'] = state['fish'][:500]
    state['fishing'] = False
    state['phase'] = 'idle'

    best_weight = 0.0
    for fish in state['fish']:
        if isinstance(fish, dict):
            try:
                best_weight = max(best_weight, min(1000.0, max(0.0, float(fish.get('weight', 0)))))
            except (TypeError, ValueError):
                pass
    try:
        best_weight = max(best_weight, min(1000.0, max(0.0, float(state.get('bestWeight', 0)))))
    except (TypeError, ValueError):
        pass

    fish_count = state.get('caught', 0)
    level = state.get('level', 1)
    score = min(2000000000, level * 100 + fish_count * 10 + int(best_weight * 5))
    saved, _ = ChernobylFishingSave.objects.update_or_create(
        user=request.user,
        defaults={'state': state, 'score': score, 'fish_count': fish_count, 'best_weight': best_weight},
    )
    return JsonResponse({'ok': True, 'score': saved.score, 'updated_at': saved.updated_at.isoformat()})



@require_http_methods(['GET', 'POST'])
def game_save_api(request, game_slug):
    """Browser-local saves work for guests; signed-in saves sync to the account."""
    if len(game_slug) > 80 or not all(ch.isalnum() or ch in '-_' for ch in game_slug) or not game_slug:
        return JsonResponse({'error': 'Некорректный код игры.'}, status=400)

    if not request.user.is_authenticated:
        if request.method == 'GET':
            return JsonResponse({'authenticated': False, 'save': None})
        return JsonResponse({'error': 'Войди в PIXEL, чтобы сохранить прогресс в аккаунте.'}, status=401)

    if request.method == 'GET':
        saved = PlayerGameSave.objects.filter(user=request.user, game_slug=game_slug).first()
        return JsonResponse({
            'authenticated': True,
            'save': saved.state if saved else None,
            'updated_at': saved.updated_at.isoformat() if saved else None,
        })

    if len(request.body) > 150000:
        return JsonResponse({'error': 'Сохранение слишком большое (максимум 150 КБ).'}, status=413)
    try:
        payload = json.loads(request.body.decode('utf-8'))
        state = payload.get('state')
        if not isinstance(state, dict):
            raise ValueError('Состояние должно быть объектом JSON.')
    except (ValueError, UnicodeDecodeError, AttributeError):
        return JsonResponse({'error': 'Не удалось прочитать сохранение.'}, status=400)

    saved, _ = PlayerGameSave.objects.update_or_create(
        user=request.user,
        game_slug=game_slug,
        defaults={'state': state},
    )
    return JsonResponse({'ok': True, 'updated_at': saved.updated_at.isoformat()})


def chernobyl_fishing_leaderboard(request):
    rows = ChernobylFishingSave.objects.select_related('user').order_by(
        '-score', '-fish_count', '-best_weight', 'updated_at'
    )[:50]
    result = []
    for position, row in enumerate(rows, 1):
        profile = getattr(row.user, 'player_profile', None)
        nickname = profile.nickname if profile else (row.user.first_name or row.user.username)
        result.append({
            'position': position,
            'nickname': nickname,
            'score': row.score,
            'fish_count': row.fish_count,
            'best_weight': round(row.best_weight, 2),
            'level': row.state.get('level', 1),
        })
    return JsonResponse({'results': result})


def christmas_circuit(request):
    return render(request, 'games/christmas_circuit.html')


def puzzle(request):
    return render(request, 'games/pixel_puzzle.html')


def sliding_puzzle(request):
    return render(request, 'games/puzzle.html')


def articles(request):
    articles_list = Article.objects.filter(is_published=True)
    return render(request, 'games/articles.html', {'articles': articles_list})


def article_detail(request, slug):
    article = get_object_or_404(Article, slug=slug, is_published=True)
    return render(request, 'games/article_detail.html', {'article': article})


# PIXEL Tanks: room state is stored in the database so players can meet across devices.
def neon_runner(request):
    return render(request, 'games/neon_runner.html')


def tanks(request):
    if request.user.is_authenticated:
        from .rewards_views import record_quest_event
        record_quest_event(request.user, 'play_tanks')
    return render(request, 'games/tanks.html')


def _tank_player_name(user):
    try:
        return user.player_profile.nickname
    except PlayerProfile.DoesNotExist:
        return user.first_name or user.username


def _tank_hp_for(user):
    garage, _ = TankGarage.objects.get_or_create(user=user)
    return 3 + min(3, garage.armor_level)


@login_required(login_url='login')
@require_http_methods(['GET', 'POST'])
def tanks_garage(request):
    garage, _ = TankGarage.objects.get_or_create(user=request.user)
    costs = {'engine': [100, 200, 350], 'armor': [120, 240, 400], 'cannon': [100, 220, 380]}
    levels = {'engine': garage.engine_level, 'armor': garage.armor_level, 'cannon': garage.cannon_level}
    if request.method == 'POST':
        try:
            data = json.loads(request.body.decode('utf-8') or '{}')
        except (ValueError, UnicodeDecodeError):
            return JsonResponse({'error': 'Некорректный запрос'}, status=400)
        upgrade = data.get('upgrade')
        if upgrade not in costs:
            return JsonResponse({'error': 'Неизвестное улучшение'}, status=400)
        level = levels[upgrade]
        if level >= 3:
            return JsonResponse({'error': 'Это улучшение уже максимального уровня'}, status=400)
        cost = costs[upgrade][level]
        with transaction.atomic():
            garage = TankGarage.objects.select_for_update().get(pk=garage.pk)
            level_field = upgrade + '_level'
            level = getattr(garage, level_field)
            if level >= 3:
                return JsonResponse({'error': 'Это улучшение уже максимального уровня'}, status=400)
            cost = costs[upgrade][level]
            if garage.coins < cost:
                return JsonResponse({'error': 'Недостаточно монет. Зарабатывай их за победы в онлайн-боях.'}, status=400)
            garage.coins -= cost
            setattr(garage, level_field, level + 1)
            garage.save(update_fields=['coins', level_field, 'updated_at'])
        return JsonResponse({'ok': True, 'garage': {'coins': garage.coins, 'engine': garage.engine_level, 'armor': garage.armor_level, 'cannon': garage.cannon_level}})
    skin = garage.equipped_skin
    skin_data = {'primary': skin.primary_color, 'secondary': skin.secondary_color, 'accent': skin.accent_color} if skin else {'primary': '#71836a', 'secondary': '#344638', 'accent': '#d4cba4'}
    return JsonResponse({'garage': {'coins': str(garage.coins), 'engine': garage.engine_level, 'armor': garage.armor_level, 'cannon': garage.cannon_level}, 'costs': costs, 'skin': skin_data})


@login_required(login_url='login')
@require_http_methods(['GET', 'POST'])
def tanks_rooms(request):
    if request.method == 'GET':
        now = timezone.now()
        rooms = TankRoom.objects.filter(is_active=True, updated_at__gte=now - timedelta(minutes=3)).order_by('-updated_at')[:60]
        rooms = [room for room in rooms if not room.state.get('invite_only')]
        return JsonResponse({'rooms': [
            {'code': room.code, 'players': len(room.state.get('players', [])),
             'max_players': room.state.get('max_players', 2),
             'host': room.state.get('players', [{}])[0].get('name', 'Игрок'),
             'teams': [p.get('team') for p in room.state.get('players', [])]}
            for room in rooms
        ]})
    try:
        data = json.loads(request.body.decode('utf-8') or '{}')
    except (ValueError, UnicodeDecodeError):
        return JsonResponse({'error': 'Некорректный запрос'}, status=400)
    team = data.get('team')
    if team not in {'af', 'al', 'dz', 'ad', 'ao', 'ag', 'ar', 'am', 'au', 'at', 'az', 'bs', 'bh', 'bd', 'bb', 'by', 'be', 'bz', 'bj', 'bt', 'bo', 'ba', 'bw', 'br', 'bn', 'bg', 'bf', 'bi', 'cv', 'kh', 'cm', 'ca', 'cf', 'td', 'cl', 'cn', 'co', 'km', 'cg', 'cd', 'cr', 'ci', 'hr', 'cu', 'cy', 'cz', 'dk', 'dj', 'dm', 'do', 'ec', 'eg', 'sv', 'gq', 'er', 'ee', 'sz', 'et', 'fj', 'fi', 'fr', 'ga', 'gm', 'ge', 'de', 'gh', 'gr', 'gd', 'gt', 'gn', 'gw', 'gy', 'ht', 'hn', 'hu', 'is', 'in', 'id', 'ir', 'iq', 'ie', 'il', 'it', 'jm', 'jp', 'jo', 'kz', 'ke', 'ki', 'kp', 'kr', 'kw', 'kg', 'la', 'lv', 'lb', 'ls', 'lr', 'ly', 'li', 'lt', 'lu', 'mg', 'mw', 'my', 'mv', 'ml', 'mt', 'mh', 'mr', 'mu', 'mx', 'fm', 'md', 'mc', 'mn', 'me', 'ma', 'mz', 'mm', 'na', 'nr', 'np', 'nl', 'nz', 'ni', 'ne', 'ng', 'mk', 'no', 'om', 'pk', 'pw', 'pa', 'pg', 'py', 'pe', 'ph', 'pl', 'pt', 'qa', 'ro', 'ru', 'rw', 'kn', 'lc', 'vc', 'ws', 'sm', 'st', 'sa', 'sn', 'rs', 'sc', 'sl', 'sg', 'sk', 'si', 'sb', 'so', 'za', 'ss', 'es', 'lk', 'sd', 'sr', 'se', 'ch', 'sy', 'tj', 'tz', 'th', 'tl', 'tg', 'to', 'tt', 'tn', 'tr', 'tm', 'tv', 'ug', 'ua', 'ae', 'gb', 'us', 'uy', 'uz', 'vu', 'va', 've', 'vn', 'ye', 'zm', 'zw', 'ps', 'xk', 'tw', 'pmr'}:
        return JsonResponse({'error': 'Выбери страну из списка'}, status=400)
    try:
        max_players = int(data.get('max_players', 2))
    except (TypeError, ValueError):
        max_players = 2
    if max_players not in (2, 3, 4, 5, 6, 7, 8):
        return JsonResponse({'error': 'Выбери вместимость от 2 до 8 игроков'}, status=400)
    invited_ids = data.get('invited_ids', [])
    if not isinstance(invited_ids, list):
        invited_ids = []
    invited_ids = list({int(x) for x in invited_ids if str(x).isdigit() and int(x) != request.user.pk})[:7]
    accepted_ids = set()
    relations = FriendRequest.objects.filter(status='accepted').filter(
        Q(sender=request.user, recipient_id__in=invited_ids) |
        Q(recipient=request.user, sender_id__in=invited_ids)
    )
    for relation in relations:
        accepted_ids.add(relation.recipient_id if relation.sender_id == request.user.pk else relation.sender_id)
    blocked_ids = set(UserBlock.objects.filter(
        Q(blocker=request.user, blocked_id__in=invited_ids) |
        Q(blocked=request.user, blocker_id__in=invited_ids)
    ).values_list('blocked_id', flat=True))
    blocked_ids.update(UserBlock.objects.filter(
        Q(blocker=request.user, blocked_id__in=invited_ids) |
        Q(blocked=request.user, blocker_id__in=invited_ids)
    ).values_list('blocker_id', flat=True))
    invited_ids = [uid for uid in invited_ids if uid in accepted_ids and uid not in blocked_ids]
    if data.get('invited_ids') and not invited_ids:
        return JsonResponse({'error': 'Приглашать можно только друзей без блокировки'}, status=400)
    if len(invited_ids) + 1 > max_players:
        return JsonResponse({'error': 'Увеличь вместимость комнаты для всех приглашённых'}, status=400)
    code = get_random_string(6, allowed_chars='ABCDEFGHJKLMNPQRSTUVWXYZ23456789')
    player = {'id': request.user.pk, 'name': _tank_player_name(request.user)[:32],
              'team': team, 'x': 80 if (ord(team[0]) + ord(team[1])) % 2 == 0 else 560, 'y': 80, 'angle': 0, 'hp': _tank_hp_for(request.user), 'last_fire': 0}
    room = TankRoom.objects.create(code=code, host=request.user, state={'players': [player], 'bullets': [], 'map': 1, 'max_players': max_players, 'invited_ids': invited_ids, 'invite_only': bool(invited_ids)})
    return JsonResponse({'ok': True, 'code': room.code, 'state': room.state})


@login_required(login_url='login')
@require_http_methods(['GET'])
def tanks_friends(request):
    accepted = FriendRequest.objects.filter(status='accepted').filter(
        Q(sender=request.user) | Q(recipient=request.user)
    ).select_related('sender', 'recipient')
    blocked = set(UserBlock.objects.filter(
        Q(blocker=request.user) | Q(blocked=request.user)
    ).values_list('blocker_id', flat=True))
    blocked.update(UserBlock.objects.filter(
        Q(blocker=request.user) | Q(blocked=request.user)
    ).values_list('blocked_id', flat=True))
    friends = []
    for relation in accepted:
        friend = relation.recipient if relation.sender_id == request.user.id else relation.sender
        if friend.id == request.user.id or friend.id in blocked:
            continue
        friends.append({'id': friend.id, 'name': _tank_player_name(friend)[:32]})
    friends.sort(key=lambda item: item['name'].lower())
    return JsonResponse({'friends': friends})


@login_required(login_url='login')
@require_http_methods(['GET'])
def tanks_invites(request):
    now = timezone.now()
    rooms = TankRoom.objects.filter(
        is_active=True, updated_at__gte=now - timedelta(minutes=10)
    ).exclude(host=request.user)
    result = []
    for room in rooms:
        invited = room.state.get('invited_ids', [])
        players = room.state.get('players', [])
        if request.user.pk in invited and not any(p.get('id') == request.user.pk for p in players):
            result.append({
                'code': room.code,
                'host': next((p.get('name', 'Игрок') for p in players if p.get('id') == room.host_id), 'Игрок'),
                'players': len(players),
                'max_players': room.state.get('max_players', 2),
            })
    return JsonResponse({'invites': result})


@login_required(login_url='login')
@require_POST
def tanks_join(request, code):
    try:
        data = json.loads(request.body.decode('utf-8') or '{}')
    except (ValueError, UnicodeDecodeError):
        return JsonResponse({'error': 'Некорректный запрос'}, status=400)
    team = data.get('team')
    if team not in {'af', 'al', 'dz', 'ad', 'ao', 'ag', 'ar', 'am', 'au', 'at', 'az', 'bs', 'bh', 'bd', 'bb', 'by', 'be', 'bz', 'bj', 'bt', 'bo', 'ba', 'bw', 'br', 'bn', 'bg', 'bf', 'bi', 'cv', 'kh', 'cm', 'ca', 'cf', 'td', 'cl', 'cn', 'co', 'km', 'cg', 'cd', 'cr', 'ci', 'hr', 'cu', 'cy', 'cz', 'dk', 'dj', 'dm', 'do', 'ec', 'eg', 'sv', 'gq', 'er', 'ee', 'sz', 'et', 'fj', 'fi', 'fr', 'ga', 'gm', 'ge', 'de', 'gh', 'gr', 'gd', 'gt', 'gn', 'gw', 'gy', 'ht', 'hn', 'hu', 'is', 'in', 'id', 'ir', 'iq', 'ie', 'il', 'it', 'jm', 'jp', 'jo', 'kz', 'ke', 'ki', 'kp', 'kr', 'kw', 'kg', 'la', 'lv', 'lb', 'ls', 'lr', 'ly', 'li', 'lt', 'lu', 'mg', 'mw', 'my', 'mv', 'ml', 'mt', 'mh', 'mr', 'mu', 'mx', 'fm', 'md', 'mc', 'mn', 'me', 'ma', 'mz', 'mm', 'na', 'nr', 'np', 'nl', 'nz', 'ni', 'ne', 'ng', 'mk', 'no', 'om', 'pk', 'pw', 'pa', 'pg', 'py', 'pe', 'ph', 'pl', 'pt', 'qa', 'ro', 'ru', 'rw', 'kn', 'lc', 'vc', 'ws', 'sm', 'st', 'sa', 'sn', 'rs', 'sc', 'sl', 'sg', 'sk', 'si', 'sb', 'so', 'za', 'ss', 'es', 'lk', 'sd', 'sr', 'se', 'ch', 'sy', 'tj', 'tz', 'th', 'tl', 'tg', 'to', 'tt', 'tn', 'tr', 'tm', 'tv', 'ug', 'ua', 'ae', 'gb', 'us', 'uy', 'uz', 'vu', 'va', 've', 'vn', 'ye', 'zm', 'zw', 'ps', 'xk', 'tw', 'pmr'}:
        return JsonResponse({'error': 'Выбери страну из списка'}, status=400)
    with transaction.atomic():
        room = TankRoom.objects.select_for_update().filter(code=code.upper(), is_active=True).first()
        if not room:
            return JsonResponse({'error': 'Комната не найдена'}, status=404)
        players = room.state.get('players', [])
        existing = next((p for p in players if p.get('id') == request.user.pk), None)
        if room.state.get('invite_only') and not existing:
            if request.user.pk not in room.state.get('invited_ids', []):
                return JsonResponse({'error': 'Эта комната доступна только приглашённым друзьям'}, status=403)
            relation_exists = FriendRequest.objects.filter(status='accepted').filter(
                Q(sender=request.user, recipient=room.host) | Q(recipient=request.user, sender=room.host)
            ).exists()
            blocked = UserBlock.objects.filter(
                Q(blocker=request.user, blocked=room.host) | Q(blocker=room.host, blocked=request.user)
            ).exists()
            if not relation_exists or blocked:
                return JsonResponse({'error': 'Приглашение больше недоступно'}, status=403)
        max_players = int(room.state.get('max_players', 2))
        if not existing and len(players) >= max_players:
            return JsonResponse({'error': 'Комната уже заполнена'}, status=409)
        garage, _ = TankGarage.objects.get_or_create(user=request.user)
        equipped = garage.equipped_skin
        skin_data = {'primary': equipped.primary_color, 'secondary': equipped.secondary_color, 'accent': equipped.accent_color} if equipped else None
        if existing:
            existing['team'] = team
            existing['skin'] = skin_data
        else:
            players.append({'id': request.user.pk, 'name': _tank_player_name(request.user)[:32],
                            'team': team, 'skin': skin_data,
                            'x': 80 if (ord(team[0]) + ord(team[1])) % 2 == 0 else 560, 'y': 80 + (len(players) % 4) * 95, 'angle': 0, 'hp': _tank_hp_for(request.user), 'last_fire': 0})
        room.state['players'] = players
        room.state['invited_ids'] = [uid for uid in room.state.get('invited_ids', []) if uid != request.user.pk]
        room.save(update_fields=['state', 'updated_at'])
    return JsonResponse({'ok': True, 'code': room.code, 'state': room.state})


@login_required(login_url='login')
@require_http_methods(['GET', 'POST'])
def tanks_room_state(request, code):
    try:
        data = json.loads(request.body.decode('utf-8') or '{}') if request.method == 'POST' else {}
    except (ValueError, UnicodeDecodeError):
        return JsonResponse({'error': 'Некорректный запрос'}, status=400)
    with transaction.atomic():
        room = TankRoom.objects.select_for_update().filter(code=code.upper(), is_active=True).first()
        if not room:
            return JsonResponse({'error': 'Комната не найдена'}, status=404)
        state = room.state or {}
        players = state.get('players', [])
        me = next((p for p in players if p.get('id') == request.user.pk), None)
        if not me:
            return JsonResponse({'error': 'Ты не участник этой комнаты'}, status=403)
        if request.method == 'GET':
            return JsonResponse({'state': state, 'me': request.user.pk})
        me['x'] = max(28, min(932, int(data.get('x', me.get('x', 80)))))
        me['y'] = max(28, min(612, int(data.get('y', me.get('y', 80)))))
        me['angle'] = int(data.get('angle', me.get('angle', 0))) % 360
        now = timezone.now().timestamp()
        import math
        # Сервер двигает снаряды и удаляет их по времени, границам арены и укрытиям.
        arena_walls = [
            (170, 95, 105, 34), (420, 95, 120, 34), (700, 95, 105, 34),
            (310, 235, 125, 38), (555, 235, 125, 38), (90, 330, 115, 38),
            (755, 330, 115, 38), (170, 500, 105, 34), (420, 500, 120, 34),
            (700, 500, 105, 34),
        ]
        bullets = []
        for bullet in state.get('bullets', []):
            born = bullet.get('born', bullet.get('t', now))
            if now - born > 2.4:
                continue
            elapsed = min(0.25, max(0, now - bullet.get('t', now)))
            angle = bullet.get('angle', 0) * math.pi / 180
            bullet['x'] += math.cos(angle) * 5 * elapsed * 60
            bullet['y'] += math.sin(angle) * 5 * elapsed * 60
            bullet['t'] = now
            bx, by = bullet['x'], bullet['y']
            hit = bx < 0 or bx > 960 or by < 0 or by > 640
            if not hit:
                hit = any(x <= bx <= x + w and y <= by <= y + h for x, y, w, h in arena_walls)
            if not hit:
                for target in players:
                    if target.get('id') != bullet.get('owner') and target.get('team') != bullet.get('team') and target.get('hp', 3) > 0:
                        if (target['x'] - bx) ** 2 + (target['y'] - by) ** 2 < 18 ** 2:
                            target['hp'] = max(0, target.get('hp', 3) - 1)
                            hit = True
                            if target['hp'] == 0 and bullet.get('owner'):
                                with transaction.atomic():
                                    reward, _ = TankGarage.objects.select_for_update().get_or_create(user_id=bullet['owner'])
                                    reward.coins += Decimal('25.000')
                                    reward.save(update_fields=['coins', 'updated_at'])
                                    WalletTransaction.objects.create(
                                        action='game_reward', to_user_id=bullet['owner'],
                                        target_currency='TC', amount=Decimal('25.000'),
                                        fee=Decimal('0.000'), net_amount=Decimal('25.000'),
                                        reason='Награда за уничтожение танка',
                                    )
                                from .rewards_views import record_quest_event
                                killer = User.objects.filter(pk=bullet['owner']).first()
                                if killer:
                                    record_quest_event(killer, 'tank_kills')
                            break
            if not hit:
                bullets.append(bullet)
        if data.get('fire'):
            garage, _ = TankGarage.objects.get_or_create(user=request.user)
            fire_delay = max(0.24, 0.48 - garage.cannon_level * 0.06)
            if now - float(me.get('last_fire', 0)) >= fire_delay:
                bullets.append({'x': me['x'] + math.cos(me['angle'] * math.pi / 180) * 22,
                                'y': me['y'] + math.sin(me['angle'] * math.pi / 180) * 22,
                                'angle': me['angle'], 'team': me['team'], 'owner': request.user.pk,
                                't': now, 'born': now})
                me['last_fire'] = now
        state['bullets'] = bullets[-40:]
        state['players'] = players
        room.state = state
        room.save(update_fields=['state', 'updated_at'])
    return JsonResponse({'ok': True})


@login_required(login_url='login')
@require_POST
def tanks_leave(request, code):
    room = TankRoom.objects.filter(code=code.upper(), is_active=True).first()
    if not room:
        return JsonResponse({'ok': True})
    room.state['players'] = [p for p in room.state.get('players', []) if p.get('id') != request.user.pk]
    if not room.state['players']:
        room.is_active = False
        room.save(update_fields=['state', 'is_active', 'updated_at'])
    else:
        room.save(update_fields=['state', 'updated_at'])
    return JsonResponse({'ok': True})


def car_factory(request):
    return render(request, 'games/car_factory.html')



def bridge_builder(request):
    return render(request, 'games/transport_games.html', {
        'title': 'PIXEL Bridge Builder',
        'subtitle': 'СТРОИТЕЛЬСТВО И ИСПЫТАНИЕ МОСТОВ',
        'intro': 'Проектируй мост через широкую реку, комбинируй материалы и отправляй грузовик на испытание.',
        'game_mode': 'bridge',
    })


# Новые самостоятельные игры PIXEL
def deep_expedition(request):
    return render(request, 'games/deep_expedition.html')

def postal_service(request):
    return render(request, 'games/postal_service.html')

def mechanism_lab(request):
    return render(request, 'games/mechanism_lab.html')


def connect_dots(request):
    return render(request, 'games/connect_dots.html')


# --- PIXEL WORLD EDITOR -------------------------------------------------------
from django.utils.text import slugify
from django.views.decorators.csrf import ensure_csrf_cookie


def _is_pixel_admin(user):
    return user.is_authenticated and user.is_staff


@user_passes_test(_is_pixel_admin)
@ensure_csrf_cookie
def world_editor(request):
    """Visual editor for data-driven PIXEL games. Staff only."""
    if request.method == 'POST':
        try:
            payload = json.loads(request.body.decode('utf-8'))
            name = str(payload.get('name', '')).strip()[:100]
            slug = slugify(str(payload.get('slug', '')).strip())[:100]
            description = str(payload.get('description', '')).strip()[:500]
            world = payload.get('world', {})
            if not isinstance(world, dict):
                raise ValueError('Некорректные данные мира')
            objects = world.get('objects', [])
            if not name or not slug:
                return JsonResponse({'ok': False, 'error': 'Укажи название и адрес игры.'}, status=400)
            if not isinstance(objects, list) or len(objects) > 500:
                return JsonResponse({'ok': False, 'error': 'Допускается не более 500 объектов.'}, status=400)
            clean_objects = []
            allowed = {'item', 'npc', 'wall', 'decoration'}
            for obj in objects:
                if not isinstance(obj, dict) or obj.get('type') not in allowed:
                    continue
                clean_objects.append({
                    'id': str(obj.get('id', secrets.token_hex(5)))[:32],
                    'type': obj['type'],
                    'x': max(0, min(960, int(obj.get('x', 100)))),
                    'y': max(0, min(540, int(obj.get('y', 100)))),
                    'label': str(obj.get('label', ''))[:60],
                    'color': str(obj.get('color', '#d9a441'))[:20],
                    'dialogue': str(obj.get('dialogue', ''))[:500],
                })
            spawn_data = world.get('spawn', {})
            if not isinstance(spawn_data, dict):
                spawn_data = {}
            world_data = {
                'width': 960, 'height': 540,
                'background': str(world.get('background', '#172638'))[:20],
                'spawn': {
                    'x': max(0, min(960, int(spawn_data.get('x', 80)))),
                    'y': max(0, min(540, int(spawn_data.get('y', 270)))),
                },
                'objects': clean_objects,
            }
            existing = Game.objects.filter(slug=slug).first()
            if existing and not existing.game_data:
                return JsonResponse({'ok': False, 'error': 'Этот адрес уже занят существующей игрой PIXEL. Выбери другой.'}, status=409)
            game, created = Game.objects.update_or_create(
                slug=slug,
                defaults={
                    'name': name,
                    'description': description,
                    'category': payload.get('category', 'other') if payload.get('category') in ('arcade', 'sports', 'logic', 'other') else 'other',
                    'game_data': world_data,
                    'is_visible': bool(payload.get('is_visible', True)),
                    'is_enabled': True,
                    'is_new': bool(payload.get('is_new', True)),
                },
            )
            return JsonResponse({'ok': True, 'created': created, 'slug': game.slug, 'url': '/world/%s/' % game.slug})
        except (ValueError, TypeError, KeyError, json.JSONDecodeError) as exc:
            return JsonResponse({'ok': False, 'error': 'Проверь заполнение полей: %s' % str(exc)[:120]}, status=400)
    custom_games = Game.objects.filter(game_data__isnull=False).exclude(game_data={}).order_by('name')
    selected_game = custom_games.filter(slug=request.GET.get('game', '')).first()
    editor_payload = {}
    if selected_game:
        editor_payload = {'name': selected_game.name, 'slug': selected_game.slug, 'description': selected_game.description, 'category': selected_game.category, 'is_visible': selected_game.is_visible, 'is_new': selected_game.is_new, 'world': selected_game.game_data}
    return render(request, 'games/world_editor.html', {'custom_games': custom_games, 'selected_game': selected_game, 'editor_payload': editor_payload})


def custom_world(request, slug):
    game = get_object_or_404(Game, slug=slug, is_enabled=True)
    if not isinstance(game.game_data, dict) or not game.game_data:
        from django.http import Http404
        raise Http404()
    return render(request, 'games/custom_world.html', {'game': game, 'world': game.game_data})
