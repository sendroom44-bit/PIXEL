import json
from decimal import Decimal, InvalidOperation, ROUND_HALF_UP
from datetime import timedelta, datetime

from django.contrib import messages
from django.contrib.auth.decorators import login_required, user_passes_test
from django.contrib.auth.models import User
from django.db import transaction
from django.db.models import Count, Q, Sum
from django.http import JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.utils import timezone
from django.views.decorators.http import require_GET, require_POST, require_http_methods

from .models import (
    Achievement, ControlAuditLog, DailyQuest, DailyQuestProgress, InventoryItem,
    PlayerAchievement, PlayerInventory, PlayerProfile, PollOption, PollVote,
    SitePoll, SiteSettings, TankGarage, UpdateEntry, WalletTransaction,
)

THREE_DP = Decimal('0.001')
FEE_RATE = Decimal('0.005')
EXCHANGE_RATE = Decimal('100')


def _profile(user):
    nickname = (user.first_name or user.username)[:32]
    base = nickname
    suffix_number = 1
    while PlayerProfile.objects.filter(nickname__iexact=nickname).exclude(user=user).exists():
        suffix = ' (' + str(suffix_number) + ')'
        nickname = base[:32 - len(suffix)] + suffix
        suffix_number += 1
    profile, _ = PlayerProfile.objects.get_or_create(
        user=user,
        defaults={'google_sub': 'legacy_' + str(user.pk), 'nickname': nickname},
    )
    return profile


def _amount(value):
    amount = Decimal(str(value)).quantize(THREE_DP, rounding=ROUND_HALF_UP)
    if amount <= 0 or amount > Decimal('1000000000'):
        raise ValueError('Укажи сумму больше нуля и не выше 1 000 000 000.')
    return amount


def _fee(amount):
    return (amount * FEE_RATE).quantize(THREE_DP, rounding=ROUND_HALF_UP)


def record_quest_event(user, quest_type, amount=1):
    if not user or not user.is_authenticated:
        return
    now = timezone.now()
    today = timezone.localdate()
    quests = DailyQuest.objects.filter(is_active=True, quest_type=quest_type).filter(
        Q(starts_at__isnull=True) | Q(starts_at__lte=now),
        Q(ends_at__isnull=True) | Q(ends_at__gte=now),
    )
    for quest in quests:
        progress, _ = DailyQuestProgress.objects.get_or_create(user=user, quest=quest, day=today)
        if quest_type in ('login', 'play_tanks') and progress.progress:
            continue
        progress.progress = min(quest.goal, progress.progress + amount)
        progress.completed = progress.progress >= quest.goal
        progress.save(update_fields=['progress', 'completed'])


def _credit(user, currency, amount):
    if currency == 'PC':
        profile = PlayerProfile.objects.select_for_update().get(user=user)
        profile.pc_balance += amount
        profile.save(update_fields=['pc_balance'])
    else:
        garage, _ = TankGarage.objects.select_for_update().get_or_create(user=user)
        garage.coins += amount
        garage.save(update_fields=['coins', 'updated_at'])


def _debit(user, currency, amount):
    if currency == 'PC':
        profile = PlayerProfile.objects.select_for_update().get(user=user)
        if profile.pc_balance < amount:
            raise ValueError('Недостаточно PC.')
        profile.pc_balance -= amount
        profile.save(update_fields=['pc_balance'])
    else:
        garage, _ = TankGarage.objects.select_for_update().get_or_create(user=user)
        if garage.coins < amount:
            raise ValueError('Недостаточно TC.')
        garage.coins -= amount
        garage.save(update_fields=['coins', 'updated_at'])


def _record(action, from_user=None, to_user=None, source='', target='', amount=0, fee=0, net=0, reason='', created_by=None, idempotency_key=None):
    return WalletTransaction.objects.create(
        action=action, from_user=from_user, to_user=to_user,
        source_currency=source, target_currency=target,
        amount=amount, fee=fee, net_amount=net, reason=reason[:240],
        created_by=created_by, idempotency_key=idempotency_key,
    )


@login_required(login_url='login')
def rewards_home(request):
    profile = _profile(request.user)
    today = timezone.localdate()
    record_quest_event(request.user, 'login')
    starter_skin = InventoryItem.objects.filter(slug='field-green', is_available=True).first()
    if starter_skin:
        owned, created = PlayerInventory.objects.get_or_create(user=request.user, item=starter_skin)
        if starter_skin.item_type == 'tank_skin':
            garage, _ = TankGarage.objects.get_or_create(user=request.user)
            if garage.equipped_skin_id is None:
                garage.equipped_skin = starter_skin
                garage.save(update_fields=['equipped_skin', 'updated_at'])
    quests = DailyQuest.objects.filter(is_active=True).filter(
        Q(starts_at__isnull=True) | Q(starts_at__lte=timezone.now()),
        Q(ends_at__isnull=True) | Q(ends_at__gte=timezone.now()),
    )
    progress_rows = []
    for quest in quests:
        progress, _ = DailyQuestProgress.objects.get_or_create(user=request.user, quest=quest, day=today)
        progress_rows.append(progress)
    inventory = PlayerInventory.objects.filter(user=request.user).select_related('item')
    polls = SitePoll.objects.filter(is_active=True).filter(Q(ends_at__isnull=True) | Q(ends_at__gte=timezone.now())).prefetch_related('options')
    for poll in polls:
        poll.my_vote = PollVote.objects.filter(poll=poll, user=request.user).select_related('option').first()
        poll.results = list(poll.options.annotate(votes_count=Count('votes')).order_by('sort_order', 'id'))
    history = WalletTransaction.objects.filter(Q(from_user=request.user) | Q(to_user=request.user)).select_related('from_user', 'to_user')[:20]
    shop = InventoryItem.objects.filter(is_available=True).filter(Q(available_until__isnull=True) | Q(available_until__gte=timezone.now())).order_by('price_tc', 'title')
    updates = UpdateEntry.objects.filter(is_published=True)[:12]
    garage, _ = TankGarage.objects.get_or_create(user=request.user)
    settings_obj = SiteSettings.objects.first()
    event_ends_at = settings_obj.winter_event_ends_at if settings_obj else timezone.make_aware(datetime(2027, 1, 15, 21, 59, 59), timezone=timezone.get_fixed_timezone(120))
    winter_event_active = timezone.now() <= event_ends_at
    return render(request, 'games/rewards.html', {
        'profile': profile, 'garage': garage, 'quests': progress_rows,
        'achievements': PlayerAchievement.objects.filter(user=request.user).select_related('achievement'),
        'inventory': inventory, 'shop': shop, 'owned_item_ids': set(inventory.values_list('item_id', flat=True)), 'polls': polls, 'history': history,
        'updates': updates, 'today': today, 'winter_event_active': winter_event_active, 'event_ends_at': event_ends_at,
    })


@login_required(login_url='login')
@require_http_methods(['GET', 'POST'])
def rewards_api(request):
    profile = _profile(request.user)
    garage, _ = TankGarage.objects.get_or_create(user=request.user)
    if request.method == 'GET':
        return JsonResponse({
            'pc': str(profile.pc_balance), 'tc': str(garage.coins),
            'rate': '100 TC = 1 PC', 'fee': '0.5%',
        })
    try:
        data = json.loads(request.body.decode('utf-8') or '{}')
        if not isinstance(data, dict):
            raise ValueError('Некорректный формат запроса.')
        action = data.get('action')
        request_id = str(data.get('request_id') or '')[:64]
        if request_id:
            previous = WalletTransaction.objects.filter(idempotency_key=request_id).first()
            if previous:
                if request.user.pk not in (previous.from_user_id, previous.to_user_id):
                    return JsonResponse({'ok': False, 'error': 'Некорректный идентификатор операции.'}, status=409)
                profile.refresh_from_db(); garage.refresh_from_db()
                return JsonResponse({'ok': True, 'pc': str(profile.pc_balance), 'tc': str(garage.coins), 'duplicate': True})
        if action == 'exchange':
            source = data.get('currency')
            if source not in ('PC', 'TC'):
                raise ValueError('Неизвестная валюта.')
            amount = _amount(data.get('amount'))
            minimum = Decimal('100.000') if source == 'TC' else Decimal('1.000')
            if amount < minimum:
                raise ValueError('Минимум для обмена: 100 TC или 1 PC.')
            with transaction.atomic():
                if source == 'TC':
                    _debit(request.user, 'TC', amount)
                    gross = (amount / EXCHANGE_RATE).quantize(THREE_DP, rounding=ROUND_HALF_UP)
                    fee = _fee(gross)
                    net = gross - fee
                    _credit(request.user, 'PC', net)
                    _record('exchange', request.user, request.user, 'TC', 'PC', amount, fee, net, 'Курс 100 TC = 1 PC', idempotency_key=request_id)
                else:
                    _debit(request.user, 'PC', amount)
                    gross = amount * EXCHANGE_RATE
                    fee = _fee(gross)
                    net = gross - fee
                    _credit(request.user, 'TC', net)
                    _record('exchange', request.user, request.user, 'PC', 'TC', amount, fee, net, 'Курс 100 TC = 1 PC', idempotency_key=request_id)
        elif action == 'transfer':
            currency = data.get('currency')
            if currency not in ('PC', 'TC'):
                raise ValueError('Неизвестная валюта.')
            amount = _amount(data.get('amount'))
            if amount < Decimal('1.000'):
                raise ValueError('Минимальный перевод — 1.000.')
            nickname = str(data.get('nickname', '')).strip()[:32]
            recipient_profile = PlayerProfile.objects.filter(nickname__iexact=nickname).select_related('user').first()
            if not recipient_profile:
                raise ValueError('Игрок с таким никнеймом не найден.')
            recipient = recipient_profile.user
            if recipient.pk == request.user.pk:
                raise ValueError('Нельзя переводить самому себе.')
            daily_transfers = WalletTransaction.objects.filter(from_user=request.user, action='transfer', source_currency=currency, created_at__date=timezone.localdate())
            if daily_transfers.count() >= 15:
                raise ValueError('Достигнут дневной лимит переводов этой валюты (15 операций).')
            sent_today = daily_transfers.aggregate(total=Sum('amount'))['total'] or Decimal('0.000')
            if sent_today + amount > Decimal('10000.000'):
                raise ValueError('Достигнут дневной лимит переводов этой валюты (10 000).')
            fee = _fee(amount)
            net = amount - fee
            with transaction.atomic():
                if currency == 'PC':
                    ids = sorted([request.user.pk, recipient.pk])
                    locked = list(PlayerProfile.objects.select_for_update().filter(user_id__in=ids).order_by('user_id'))
                    sender_profile = next(p for p in locked if p.user_id == request.user.pk)
                    target_profile = next(p for p in locked if p.user_id == recipient.pk)
                    if sender_profile.pc_balance < amount:
                        raise ValueError('Недостаточно PC.')
                    sender_profile.pc_balance -= amount
                    target_profile.pc_balance += net
                    sender_profile.save(update_fields=['pc_balance'])
                    target_profile.save(update_fields=['pc_balance'])
                else:
                    ids = sorted([request.user.pk, recipient.pk])
                    for uid in ids:
                        TankGarage.objects.get_or_create(user_id=uid)
                    locked = list(TankGarage.objects.select_for_update().filter(user_id__in=ids).order_by('user_id'))
                    sender_garage = next(g for g in locked if g.user_id == request.user.pk)
                    target_garage = next(g for g in locked if g.user_id == recipient.pk)
                    if sender_garage.coins < amount:
                        raise ValueError('Недостаточно TC.')
                    sender_garage.coins -= amount
                    target_garage.coins += net
                    sender_garage.save(update_fields=['coins', 'updated_at'])
                    target_garage.save(update_fields=['coins', 'updated_at'])
                _record('transfer', request.user, recipient, currency, currency, amount, fee, net, 'Перевод игроку', idempotency_key=request_id)
        elif action == 'claim':
            progress = get_object_or_404(DailyQuestProgress.objects.select_related('quest'), pk=data.get('progress_id'), user=request.user, day=timezone.localdate())
            with transaction.atomic():
                progress = DailyQuestProgress.objects.select_for_update().select_related('quest').get(pk=progress.pk)
                if progress.claimed or not progress.completed:
                    raise ValueError('Задание ещё не выполнено или награда уже получена.')
                _credit(request.user, progress.quest.reward_currency, progress.quest.reward_amount)
                _record('quest', request.user, request.user, progress.quest.reward_currency, progress.quest.reward_currency, progress.quest.reward_amount, 0, progress.quest.reward_amount, progress.quest.title, idempotency_key=request_id)
                progress.claimed = True
                progress.save(update_fields=['claimed'])
        elif action == 'buy':
            item = get_object_or_404(InventoryItem, pk=data.get('item_id'), is_available=True)
            if item.available_until and item.available_until < timezone.now():
                raise ValueError('Срок продажи этого предмета закончился.')
            currency = 'TC' if item.item_type == 'tank_skin' else 'PC'
            price = item.price_tc if currency == 'TC' else item.price_pc
            with transaction.atomic():
                if currency == 'TC':
                    wallet, _ = TankGarage.objects.select_for_update().get_or_create(user=request.user)
                else:
                    wallet = PlayerProfile.objects.select_for_update().get(user=request.user)
                if PlayerInventory.objects.filter(user=request.user, item=item).exists():
                    raise ValueError('Этот предмет уже есть в инвентаре.')
                balance = wallet.coins if currency == 'TC' else wallet.pc_balance
                if balance < price:
                    raise ValueError('Недостаточно ' + currency + '.')
                if currency == 'TC':
                    wallet.coins -= price
                    wallet.save(update_fields=['coins', 'updated_at'])
                else:
                    wallet.pc_balance -= price
                    wallet.save(update_fields=['pc_balance'])
                PlayerInventory.objects.create(user=request.user, item=item)
                _record('purchase', request.user, request.user, currency, '', price, 0, 0, 'Покупка: ' + item.title, idempotency_key=request_id)
        elif action == 'equip':
            item = get_object_or_404(InventoryItem, pk=data.get('item_id'))
            if not PlayerInventory.objects.filter(user=request.user, item=item).exists():
                raise ValueError('Предмет отсутствует в инвентаре.')
            if item.item_type == 'tank_skin':
                garage, _ = TankGarage.objects.get_or_create(user=request.user)
                garage.equipped_skin = item
                garage.save(update_fields=['equipped_skin', 'updated_at'])
            else:
                PlayerInventory.objects.filter(user=request.user, item__item_type=item.item_type).update(is_equipped=False)
                PlayerInventory.objects.filter(user=request.user, item=item).update(is_equipped=True)
        else:
            raise ValueError('Неизвестное действие.')
    except (ValueError, InvalidOperation, TypeError, KeyError) as exc:
        return JsonResponse({'ok': False, 'error': str(exc)}, status=400)
    profile.refresh_from_db()
    garage.refresh_from_db()
    return JsonResponse({'ok': True, 'pc': str(profile.pc_balance), 'tc': str(garage.coins)})


@login_required(login_url='login')
@require_POST
def poll_vote(request, poll_id):
    poll = get_object_or_404(SitePoll, pk=poll_id, is_active=True)
    if poll.ends_at and poll.ends_at < timezone.now():
        return JsonResponse({'ok': False, 'error': 'Голосование завершено.'}, status=400)
    try:
        data = json.loads(request.body.decode('utf-8') or '{}')
        if not isinstance(data, dict):
            raise ValueError('Некорректный формат запроса.')
        option = get_object_or_404(PollOption, pk=data.get('option_id'), poll=poll)
    except (ValueError, TypeError):
        return JsonResponse({'ok': False, 'error': 'Выбери вариант ответа.'}, status=400)
    vote = PollVote.objects.filter(poll=poll, user=request.user).first()
    if vote and not poll.allow_change:
        return JsonResponse({'ok': False, 'error': 'Ты уже проголосовал.'}, status=400)
    if vote:
        vote.option = option
        vote.save(update_fields=['option'])
    else:
        PollVote.objects.create(poll=poll, option=option, user=request.user)
    return JsonResponse({'ok': True})


@user_passes_test(lambda u: u.is_staff, login_url='login')
def rewards_admin(request):
    if request.method == 'POST':
        action = request.POST.get('action')
        nickname = request.POST.get('nickname', '').strip()[:32]
        target_profile = PlayerProfile.objects.filter(nickname__iexact=nickname).select_related('user').first()
        if not target_profile:
            messages.error(request, 'Игрок не найден.')
            return redirect('rewards_admin')
        target = target_profile.user
        reason = request.POST.get('reason', '').strip()[:240]
        try:
            if not reason:
                raise ValueError('Укажи причину выдачи.')
            if action == 'grant_currency':
                currency = request.POST.get('currency')
                if currency not in ('PC', 'TC'):
                    raise ValueError('Неизвестная валюта.')
                amount = _amount(request.POST.get('amount'))
                with transaction.atomic():
                    _credit(target, currency, amount)
                    _record('grant', None, target, '', currency, amount, 0, amount, reason or 'Выдача администрации', request.user)
            elif action == 'grant_achievement':
                achievement = get_object_or_404(Achievement, pk=request.POST.get('achievement_id'), is_active=True)
                PlayerAchievement.objects.get_or_create(user=target, achievement=achievement, defaults={'granted_by': request.user, 'reason': reason})
            elif action == 'grant_item':
                item = get_object_or_404(InventoryItem, pk=request.POST.get('item_id'))
                PlayerInventory.objects.get_or_create(user=target, item=item)
            else:
                raise ValueError('Неизвестный тип выдачи.')
            ControlAuditLog.objects.create(admin_user=request.user, action='rewards_grant', target_type='User', target_id=str(target.pk), details={'nickname': nickname, 'type': action, 'reason': reason})
            messages.success(request, 'Награда выдана. Операция записана в журнал.')
        except (ValueError, InvalidOperation) as exc:
            messages.error(request, str(exc))
        return redirect('rewards_admin')
    return render(request, 'games/rewards_admin.html', {
        'achievements': Achievement.objects.filter(is_active=True),
        'items': InventoryItem.objects.all(),
    })
