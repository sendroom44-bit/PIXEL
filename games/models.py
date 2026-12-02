# -*- coding: utf-8 -*-
from django.db import models
from django.utils import timezone
from ckeditor_uploader.fields import RichTextUploadingField


class Game(models.Model):
    CATEGORY_CHOICES = [
        ('arcade', 'Аркады'),
        ('sports', 'Спорт'),
        ('logic', 'Логика'),
        ('other', 'Другое'),
    ]
    name = models.CharField(max_length=100, verbose_name="Название")
    slug = models.CharField(max_length=100, unique=True, verbose_name="Адрес игры")
    description = models.TextField(blank=True, verbose_name="Описание на карточке")
    category = models.CharField(max_length=20, choices=CATEGORY_CHOICES, default='other', verbose_name="Категория")
    sort_order = models.PositiveIntegerField(default=100, verbose_name="Порядок в каталоге")
    is_visible = models.BooleanField(default=True, verbose_name="Показывать в каталоге")
    is_enabled = models.BooleanField(default=True, verbose_name="Игра доступна")
    is_new = models.BooleanField(default=False, verbose_name="Показывать NEW")
    game_data = models.JSONField(default=dict, blank=True, verbose_name="Данные конструктора PIXEL")

    class Meta:
        ordering = ['sort_order', 'name']
        verbose_name = "Игра"
        verbose_name_plural = "Игры"

    def __str__(self):
        return self.name


class Article(models.Model):
    title = models.CharField(max_length=200, verbose_name="Заголовок")
    slug = models.SlugField(max_length=200, unique=True, verbose_name="Адрес статьи")
    category = models.CharField(max_length=100, default="Новости", verbose_name="Категория")
    description = models.TextField(blank=True, verbose_name="Краткое описание")
    cover = models.ImageField(upload_to="article_covers/", blank=True, null=True, verbose_name="Обложка")
    content = RichTextUploadingField(verbose_name="Текст статьи")
    is_published = models.BooleanField(default=False, verbose_name="Опубликована")
    created_at = models.DateTimeField(auto_now_add=True, verbose_name="Дата создания")

    class Meta:
        ordering = ["-created_at"]
        verbose_name = "Статья"
        verbose_name_plural = "Статьи"

    def __str__(self):
        return self.title


class SiteSettings(models.Model):
    christmas_mode = models.BooleanField(default=False, verbose_name="Новогоднее настроение")

    class Meta:
        verbose_name = "Настройки сайта"
        verbose_name_plural = "Настройки сайта"

    def save(self, *args, **kwargs):
        self.pk = 1
        super().save(*args, **kwargs)

    def __str__(self):
        return "Настройки PIXEL"


class PlayerProfile(models.Model):
    user = models.OneToOneField('auth.User', on_delete=models.CASCADE, related_name='player_profile')
    google_sub = models.CharField(max_length=255, unique=True, verbose_name="Google ID")
    nickname = models.CharField(max_length=32, unique=True, verbose_name="Никнейм")
    avatar_url = models.URLField(max_length=500, blank=True, verbose_name="Аватар Google")
    nickname_changed_at = models.DateTimeField(null=True, blank=True, verbose_name="Последняя смена никнейма")
    bio = models.CharField(max_length=240, blank=True, verbose_name="О себе")
    is_premium = models.BooleanField(default=False, verbose_name="PIXEL PREMIUM")
    premium_until = models.DateTimeField(null=True, blank=True, verbose_name="Premium действует до (пусто = бессрочно)")
    homepage_theme = models.CharField(max_length=20, default='classic', choices=[('classic', 'Классическая'), ('midnight', 'Полночь'), ('ocean', 'Океан'), ('forest', 'Лес'), ('sunset', 'Закат')], verbose_name="Тема главной страницы")
    created_at = models.DateTimeField(auto_now_add=True, verbose_name="Дата регистрации")

    class Meta:
        verbose_name = "Профиль игрока"
        verbose_name_plural = "Профили игроков"
        ordering = ['-created_at']

    @property
    def is_premium_active(self):
        return self.is_premium and (self.premium_until is None or self.premium_until > timezone.now())

    def __str__(self):
        return self.nickname


class TankRoom(models.Model):
    code = models.CharField(max_length=12, unique=True, db_index=True)
    host = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='tank_rooms')
    state = models.JSONField(default=dict)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-updated_at']

    def __str__(self):
        return 'Танки — ' + self.code


class TankGarage(models.Model):
    user = models.OneToOneField('auth.User', on_delete=models.CASCADE, related_name='tank_garage')
    coins = models.PositiveIntegerField(default=120)
    engine_level = models.PositiveSmallIntegerField(default=0)
    armor_level = models.PositiveSmallIntegerField(default=0)
    cannon_level = models.PositiveSmallIntegerField(default=0)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'Танковый ангар'
        verbose_name_plural = 'Танковые ангары'

    def __str__(self):
        return 'Танковый ангар — ' + self.user.username


class SitePresence(models.Model):
    session_key = models.CharField(max_length=40, unique=True, db_index=True)
    user = models.ForeignKey('auth.User', null=True, blank=True, on_delete=models.SET_NULL)
    last_seen = models.DateTimeField(db_index=True)

    class Meta:
        verbose_name = "Посетитель онлайн"
        verbose_name_plural = "Посетители онлайн"



class ChernobylFishingSave(models.Model):
    user = models.OneToOneField('auth.User', on_delete=models.CASCADE, related_name='chernobyl_fishing_save')
    state = models.JSONField(default=dict, verbose_name="Игровое сохранение")
    score = models.PositiveIntegerField(default=0, db_index=True, verbose_name="Рейтинг")
    fish_count = models.PositiveIntegerField(default=0, verbose_name="Поймано рыб")
    best_weight = models.FloatField(default=0, verbose_name="Лучший вес улова")
    updated_at = models.DateTimeField(auto_now=True, verbose_name="Последнее сохранение")

    class Meta:
        ordering = ['-score', '-fish_count', '-best_weight', 'updated_at']
        verbose_name = "Сохранение Чернобыльской рыбалки"
        verbose_name_plural = "Сохранения Чернобыльской рыбалки"

    def __str__(self):
        return "Чернобыльская рыбалка — " + self.user.username


class FriendRequest(models.Model):
    STATUS_CHOICES = [('pending', 'Ожидает'), ('accepted', 'Принята'), ('declined', 'Отклонена')]
    sender = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='sent_friend_requests')
    recipient = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='received_friend_requests')
    status = models.CharField(max_length=12, choices=STATUS_CHOICES, default='pending', db_index=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-created_at']
        constraints = [models.UniqueConstraint(fields=['sender', 'recipient'], name='unique_friend_request_direction')]

    def __str__(self):
        return '%s → %s (%s)' % (self.sender_id, self.recipient_id, self.status)


class UserBlock(models.Model):
    blocker = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='blocks_made')
    blocked = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='blocks_received')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        constraints = [models.UniqueConstraint(fields=['blocker', 'blocked'], name='unique_user_block')]


class DirectMessage(models.Model):
    sender = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='pixel_messages_sent')
    recipient = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='pixel_messages_received')
    body = models.TextField(max_length=2000)
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)
    is_read = models.BooleanField(default=False)

    class Meta:
        ordering = ['created_at']

    def __str__(self):
        return 'Личное сообщение #%s' % self.pk


class ChatRoom(models.Model):
    slug = models.SlugField(max_length=50, unique=True)
    title = models.CharField(max_length=100)
    description = models.CharField(max_length=240, blank=True)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['title']

    def __str__(self):
        return self.title


class ChatRoomMessage(models.Model):
    room = models.ForeignKey(ChatRoom, on_delete=models.CASCADE, related_name='messages')
    sender = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='pixel_room_messages')
    body = models.TextField(max_length=1500)
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        ordering = ['created_at']

    def __str__(self):
        return '%s — сообщение #%s' % (self.room.title, self.pk)


class CommunityReport(models.Model):
    reporter = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='pixel_reports_sent')
    reported_user = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='pixel_reports_received')
    reason = models.CharField(max_length=500)
    created_at = models.DateTimeField(auto_now_add=True)
    is_reviewed = models.BooleanField(default=False)

    class Meta:
        ordering = ['-created_at']

    def __str__(self):
        return 'Жалоба #%s' % self.pk


class ControlAuditLog(models.Model):
    admin_user = models.ForeignKey('auth.User', on_delete=models.PROTECT, related_name='pixel_control_actions')
    action = models.CharField(max_length=80)
    target_type = models.CharField(max_length=50, blank=True)
    target_id = models.CharField(max_length=80, blank=True)
    details = models.JSONField(default=dict, blank=True)
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        ordering = ['-created_at']
        verbose_name = 'Запись журнала панели'
        verbose_name_plural = 'Журнал панели управления'

    def __str__(self):
        return '%s — %s' % (self.action, self.created_at)


class PlayerGameSave(models.Model):
    """A per-player save slot shared by PIXEL games and devices."""
    user = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='pixel_game_saves')
    game_slug = models.SlugField(max_length=80, verbose_name="Код игры")
    state = models.JSONField(default=dict, verbose_name="Игровое состояние")
    updated_at = models.DateTimeField(auto_now=True, verbose_name="Последнее сохранение")

    class Meta:
        constraints = [models.UniqueConstraint(fields=['user', 'game_slug'], name='unique_player_game_save')]
        ordering = ['-updated_at']
        verbose_name = "Сохранение игры"
        verbose_name_plural = "Сохранения игр"

    def __str__(self):
        return '%s — %s' % (self.user.username, self.game_slug)
