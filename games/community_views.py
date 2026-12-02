from datetime import timedelta

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.contrib.auth.models import User
from django.conf import settings
from django.db.models import Q
from django.shortcuts import get_object_or_404, redirect, render
from django.utils import timezone
from django.views.decorators.http import require_POST

from .models import (
    PlayerProfile, FriendRequest, UserBlock, DirectMessage,
    ChatRoom, ChatRoomMessage, CommunityReport,
)
from .premium_access import has_premium_access


ROOMS = [
    ('general', 'Общий чат', 'Общение игроков PIXEL на разные темы.'),
    ('games', 'Обсуждение игр', 'Советы, впечатления и поиск напарников.'),
    ('tanks', 'Танки', 'Обсуждение танковых сражений и комнат.'),
    ('workshop', 'Автомастерская', 'Машины, сборка и транспорт.'),
]


def _nickname(user):
    try:
        return user.player_profile.nickname
    except PlayerProfile.DoesNotExist:
        return user.first_name or user.username


def _are_friends(a, b):
    return FriendRequest.objects.filter(
        Q(sender=a, recipient=b) | Q(sender=b, recipient=a),
        status='accepted',
    ).exists()


def _is_blocked(a, b):
    return UserBlock.objects.filter(
        Q(blocker=a, blocked=b) | Q(blocker=b, blocked=a)
    ).exists()


@login_required(login_url='login')
def community(request):
    for slug, title, description in ROOMS:
        ChatRoom.objects.get_or_create(
            slug=slug, defaults={'title': title, 'description': description}
        )

    query = request.GET.get('q', '').strip()[:32]
    profiles = PlayerProfile.objects.select_related('user').exclude(user=request.user)
    if query:
        profiles = profiles.filter(nickname__icontains=query)
    profiles = profiles.order_by('nickname')[:30]

    incoming = FriendRequest.objects.filter(recipient=request.user, status='pending').select_related('sender')
    outgoing = FriendRequest.objects.filter(sender=request.user, status='pending').select_related('recipient')
    friends = FriendRequest.objects.filter(
        Q(sender=request.user) | Q(recipient=request.user), status='accepted'
    ).select_related('sender', 'recipient')

    friend_users = []
    seen = set()
    for item in friends:
        other = item.recipient if item.sender_id == request.user.id else item.sender
        if other.id not in seen:
            seen.add(other.id)
            friend_users.append(other)

    conversations = []
    partner_ids = set()
    recent = DirectMessage.objects.filter(
        Q(sender=request.user) | Q(recipient=request.user)
    ).order_by('-created_at')[:250]
    for msg in recent:
        other = msg.recipient if msg.sender_id == request.user.id else msg.sender
        if other.id not in partner_ids and _are_friends(request.user, other) and not _is_blocked(request.user, other):
            partner_ids.add(other.id)
            conversations.append({
                'user': other,
                'nickname': _nickname(other),
                'unread': DirectMessage.objects.filter(sender=other, recipient=request.user, is_read=False).count(),
                'last_message': msg,
            })

    return render(request, 'games/community.html', {
        'profiles': profiles,
        'query': query,
        'incoming': incoming,
        'outgoing': outgoing,
        'friends': friend_users,
        'conversations': conversations,
        'rooms': ChatRoom.objects.filter(is_active=True),
        'blocked_users': UserBlock.objects.filter(blocker=request.user).select_related('blocked'),
    })


@login_required(login_url='login')
@require_POST
def community_action(request, action, user_id):
    other = get_object_or_404(User, pk=user_id)
    if other == request.user:
        return redirect('community')

    if action == 'request':
        if _is_blocked(request.user, other) or _are_friends(request.user, other):
            messages.error(request, 'Нельзя отправить заявку этому игроку.')
        else:
            reverse = FriendRequest.objects.filter(sender=other, recipient=request.user, status='pending').first()
            if reverse:
                reverse.status = 'accepted'
                reverse.save(update_fields=['status', 'updated_at'])
                messages.success(request, 'Вы теперь друзья!')
            else:
                existing = FriendRequest.objects.filter(sender=request.user, recipient=other).first()
                if existing and existing.status == 'declined':
                    existing.status = 'pending'
                    existing.save(update_fields=['status', 'updated_at'])
                elif not existing:
                    FriendRequest.objects.create(sender=request.user, recipient=other, status='pending')
                messages.success(request, 'Заявка отправлена.')
    elif action in ('accept', 'decline'):
        req = get_object_or_404(FriendRequest, sender=other, recipient=request.user, status='pending')
        req.status = 'accepted' if action == 'accept' else 'declined'
        req.save(update_fields=['status', 'updated_at'])
        messages.success(request, 'Заявка принята.' if action == 'accept' else 'Заявка отклонена.')
    elif action == 'cancel':
        FriendRequest.objects.filter(sender=request.user, recipient=other, status='pending').delete()
    elif action == 'remove':
        FriendRequest.objects.filter(
            Q(sender=request.user, recipient=other) | Q(sender=other, recipient=request.user),
            status='accepted',
        ).update(status='declined')
        messages.success(request, 'Игрок удалён из друзей.')
    elif action == 'block':
        UserBlock.objects.get_or_create(blocker=request.user, blocked=other)
        FriendRequest.objects.filter(
            Q(sender=request.user, recipient=other) | Q(sender=other, recipient=request.user)
        ).delete()
        messages.success(request, 'Игрок заблокирован. Он не сможет писать вам.')
    elif action == 'unblock':
        UserBlock.objects.filter(blocker=request.user, blocked=other).delete()
        messages.success(request, 'Блокировка снята.')
    elif action == 'report':
        reason = request.POST.get('reason', '').strip()[:500]
        if reason:
            CommunityReport.objects.create(reporter=request.user, reported_user=other, reason=reason)
            messages.success(request, 'Жалоба отправлена администрации.')
        else:
            messages.error(request, 'Укажите причину жалобы.')
    return redirect('community')


@login_required(login_url='login')
def direct_chat(request, user_id):
    other = get_object_or_404(User, pk=user_id)
    if other == request.user or not _are_friends(request.user, other) or _is_blocked(request.user, other):
        messages.error(request, 'Личные сообщения доступны только друзьям. Проверьте список друзей и блокировки.')
        return redirect('community')

    if request.method == 'POST':
        body = request.POST.get('body', '').strip()
        recent_count = DirectMessage.objects.filter(
            sender=request.user, created_at__gte=timezone.now() - timedelta(minutes=1)
        ).count()
        if not body:
            messages.error(request, 'Сообщение пустое.')
        elif len(body) > 2000:
            messages.error(request, 'Сообщение слишком длинное (максимум 2000 символов).')
        elif recent_count >= 8:
            messages.error(request, 'Слишком часто. Подожди минуту и попробуй снова.')
        else:
            DirectMessage.objects.create(sender=request.user, recipient=other, body=body)
        return redirect('direct_chat', user_id=other.id)

    DirectMessage.objects.filter(sender=other, recipient=request.user, is_read=False).update(is_read=True)
    chat_messages = DirectMessage.objects.filter(
        Q(sender=request.user, recipient=other) | Q(sender=other, recipient=request.user)
    ).select_related('sender', 'recipient').order_by('-created_at')[:60]
    return render(request, 'games/direct_chat.html', {
        'other': other, 'other_nickname': _nickname(other),
        'chat_messages': reversed(list(chat_messages)),
    })


@login_required(login_url='login')
def group_chat(request, slug):
    room = get_object_or_404(ChatRoom, slug=slug, is_active=True)
    if request.method == 'POST':
        body = request.POST.get('body', '').strip()
        recent_count = ChatRoomMessage.objects.filter(
            sender=request.user, created_at__gte=timezone.now() - timedelta(minutes=1)
        ).count()
        if not body:
            messages.error(request, 'Сообщение пустое.')
        elif len(body) > 1500:
            messages.error(request, 'Максимум 1500 символов.')
        elif recent_count >= 5:
            messages.error(request, 'Слишком часто. Подожди минуту.')
        else:
            ChatRoomMessage.objects.create(room=room, sender=request.user, body=body)
        return redirect('group_chat', slug=slug)

    blocked_ids = set(UserBlock.objects.filter(blocker=request.user).values_list('blocked_id', flat=True))
    blocked_ids.update(UserBlock.objects.filter(blocked=request.user).values_list('blocker_id', flat=True))
    chat_messages = room.messages.exclude(sender_id__in=blocked_ids).select_related('sender').order_by('-created_at')[:80]
    chat_messages = list(reversed(list(chat_messages)))
    for message in chat_messages:
        message.sender_nickname = _nickname(message.sender)
    return render(request, 'games/group_chat.html', {
        'room': room,
        'chat_messages': chat_messages,
    })



@login_required(login_url='login')
def premium_developer_chat(request):
    owner_email = (getattr(settings, 'PIXEL_ADMIN_EMAIL', '') or '').strip().lower()
    is_developer = bool(owner_email and request.user.email.strip().lower() == owner_email)
    if not is_developer and not has_premium_access(request):
        messages.error(request, 'Индивидуальный чат с разработчиком доступен участникам PIXEL PREMIUM.')
        return redirect('premium')

    developer = User.objects.filter(email__iexact=owner_email).first() if owner_email else None
    if developer is None:
        messages.error(request, 'Чат разработчика пока не настроен.')
        return redirect('premium')

    target = None
    conversations = []
    if is_developer:
        user_id = request.GET.get('user_id') or request.POST.get('user_id')
        if user_id:
            target = get_object_or_404(User, pk=user_id)
            if target.pk == developer.pk:
                return redirect('/control-room/')
            try:
                if not target.player_profile.is_premium_active:
                    messages.error(request, 'Этот пользователь сейчас не имеет активного Premium.')
                    return redirect('premium_chat')
            except PlayerProfile.DoesNotExist:
                messages.error(request, 'У пользователя нет профиля PIXEL.')
                return redirect('premium_chat')
        else:
            senders = User.objects.filter(
                pixel_messages_sent__recipient=developer,
            ).distinct().order_by('username')
            for sender in senders:
                try:
                    active = sender.player_profile.is_premium_active
                except PlayerProfile.DoesNotExist:
                    active = False
                if active:
                    conversations.append({'user': sender, 'nickname': _nickname(sender)})
            return render(request, 'games/premium_chat.html', {
                'is_developer': True, 'conversations': conversations,
            })
    else:
        target = developer

    if request.method == 'POST':
        body = request.POST.get('body', '').strip()
        recent_count = DirectMessage.objects.filter(
            sender=request.user,
            recipient=target,
            created_at__gte=timezone.now() - timedelta(minutes=1),
        ).count()
        if not body:
            messages.error(request, 'Сообщение пустое.')
        elif len(body) > 2000:
            messages.error(request, 'Максимум 2000 символов.')
        elif recent_count >= 5:
            messages.error(request, 'Подожди минуту перед следующим сообщением.')
        else:
            DirectMessage.objects.create(sender=request.user, recipient=target, body=body)
        if is_developer:
            return redirect('/premium/chat/?user_id=%s' % target.pk)
        return redirect('premium_chat')

    DirectMessage.objects.filter(sender=target, recipient=request.user, is_read=False).update(is_read=True)
    chat_messages = DirectMessage.objects.filter(
        Q(sender=request.user, recipient=target) | Q(sender=target, recipient=request.user)
    ).select_related('sender', 'recipient').order_by('-created_at')[:80]
    return render(request, 'games/premium_chat.html', {
        'is_developer': is_developer,
        'target': target,
        'target_nickname': _nickname(target),
        'chat_messages': reversed(list(chat_messages)),
    })
