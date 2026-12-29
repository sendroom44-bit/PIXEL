# -*- coding: utf-8 -*-
from django.db import models
from datetime import datetime, timezone as dt_timezone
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
    winter_event_ends_at = models.DateTimeField(default=datetime(2027, 1, 15, 21, 59, 59, tzinfo=dt_timezone.utc), verbose_name='Окончание зимнего события')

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
    pc_balance = models.DecimalField(max_digits=20, decimal_places=3, default=0, verbose_name="Баланс PC")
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
    coins = models.DecimalField(max_digits=20, decimal_places=3, default=120, verbose_name="Баланс TC")
    equipped_skin = models.ForeignKey('InventoryItem', null=True, blank=True, on_delete=models.SET_NULL, related_name='equipped_in_garages')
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


class WalletTransaction(models.Model):
    ACTION_CHOICES = [
        ('exchange', 'Обмен валюты'), ('transfer', 'Перевод игроку'),
        ('grant', 'Выдача администрацией'), ('quest', 'Награда за задание'), ('game_reward', 'Награда за игру'),
        ('purchase', 'Покупка предмета'), ('reversal', 'Возврат'),
    ]
    CURRENCY_CHOICES = [('PC', 'PIXEL COINS'), ('TC', 'TANK COINS')]
    action = models.CharField(max_length=16, choices=ACTION_CHOICES, db_index=True)
    from_user = models.ForeignKey('auth.User', null=True, blank=True, on_delete=models.SET_NULL, related_name='pixel_wallet_sent')
    to_user = models.ForeignKey('auth.User', null=True, blank=True, on_delete=models.SET_NULL, related_name='pixel_wallet_received')
    source_currency = models.CharField(max_length=2, choices=CURRENCY_CHOICES, blank=True)
    target_currency = models.CharField(max_length=2, choices=CURRENCY_CHOICES, blank=True)
    amount = models.DecimalField(max_digits=20, decimal_places=3, default=0)
    fee = models.DecimalField(max_digits=20, decimal_places=3, default=0)
    net_amount = models.DecimalField(max_digits=20, decimal_places=3, default=0)
    reason = models.CharField(max_length=240, blank=True)
    idempotency_key = models.CharField(max_length=64, unique=True, null=True, blank=True)
    created_by = models.ForeignKey('auth.User', null=True, blank=True, on_delete=models.SET_NULL, related_name='pixel_wallet_admin_actions')
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        ordering = ['-created_at']
        verbose_name = 'Операция PIXEL'
        verbose_name_plural = 'История операций PIXEL'

    def __str__(self):
        return '%s · %s' % (self.get_action_display(), self.created_at)


class Achievement(models.Model):
    RARITY_CHOICES = [
        ('common', 'Обычная'), ('uncommon', 'Необычная'), ('rare', 'Редкая'),
        ('epic', 'Эпическая'), ('legendary', 'Легендарная'),
    ]
    MEDAL_CHOICES = [
        ('gold', 'Золото'), ('silver', 'Серебро'), ('bronze', 'Бронза'),
        ('violet', 'Аметист'), ('ice', 'Лёд'), ('emerald', 'Изумруд'),
    ]
    title = models.CharField(max_length=100, verbose_name='Название медали')
    slug = models.SlugField(max_length=100, unique=True)
    description = models.CharField(max_length=240, blank=True)
    rarity = models.CharField(max_length=12, choices=RARITY_CHOICES, default='common')
    medal_style = models.CharField(max_length=12, choices=MEDAL_CHOICES, default='gold')
    is_secret = models.BooleanField(default=False)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['rarity', 'title']
        verbose_name = 'Достижение'
        verbose_name_plural = 'Достижения'

    def __str__(self):
        return self.title


class PlayerAchievement(models.Model):
    user = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='pixel_achievements')
    achievement = models.ForeignKey(Achievement, on_delete=models.CASCADE, related_name='holders')
    granted_by = models.ForeignKey('auth.User', null=True, blank=True, on_delete=models.SET_NULL, related_name='pixel_achievement_grants')
    reason = models.CharField(max_length=240, blank=True)
    granted_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-granted_at']
        constraints = [models.UniqueConstraint(fields=['user', 'achievement'], name='unique_player_achievement')]
        verbose_name = 'Медаль игрока'
        verbose_name_plural = 'Медали игроков'

    def __str__(self):
        return '%s — %s' % (self.user.username, self.achievement.title)


class DailyQuest(models.Model):
    QUEST_TYPES = [
        ('login', 'Зайти на PIXEL'), ('play_tanks', 'Сыграть в танки'),
        ('tank_kills', 'Уничтожить танки'), ('play_games', 'Открыть игру'),
    ]
    CURRENCIES = [('PC', 'PIXEL COINS'), ('TC', 'TANK COINS')]
    title = models.CharField(max_length=120)
    description = models.CharField(max_length=240, blank=True)
    quest_type = models.CharField(max_length=20, choices=QUEST_TYPES, default='login')
    goal = models.PositiveIntegerField(default=1)
    reward_currency = models.CharField(max_length=2, choices=CURRENCIES, default='PC')
    reward_amount = models.DecimalField(max_digits=12, decimal_places=3, default=1)
    is_active = models.BooleanField(default=True)
    starts_at = models.DateTimeField(null=True, blank=True)
    ends_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ['id']
        verbose_name = 'Ежедневное задание'
        verbose_name_plural = 'Ежедневные задания'

    def __str__(self):
        return self.title


class DailyQuestProgress(models.Model):
    user = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='pixel_daily_quests')
    quest = models.ForeignKey(DailyQuest, on_delete=models.CASCADE, related_name='progress_rows')
    day = models.DateField(db_index=True)
    progress = models.PositiveIntegerField(default=0)
    completed = models.BooleanField(default=False)
    claimed = models.BooleanField(default=False)

    class Meta:
        constraints = [models.UniqueConstraint(fields=['user', 'quest', 'day'], name='unique_daily_quest_progress')]
        ordering = ['quest_id']
        verbose_name = 'Прогресс ежедневного задания'
        verbose_name_plural = 'Прогресс ежедневных заданий'


class InventoryItem(models.Model):
    ITEM_TYPES = [
        ('tank_skin', 'Скин танка'), ('profile_frame', 'Рамка профиля'),
        ('profile_effect', 'Эффект профиля'), ('title', 'Титул'),
    ]
    RARITY_CHOICES = Achievement.RARITY_CHOICES
    title = models.CharField(max_length=100)
    slug = models.SlugField(max_length=100, unique=True)
    description = models.CharField(max_length=240, blank=True)
    item_type = models.CharField(max_length=20, choices=ITEM_TYPES, default='tank_skin')
    rarity = models.CharField(max_length=12, choices=RARITY_CHOICES, default='common')
    price_tc = models.DecimalField(max_digits=12, decimal_places=3, default=0, verbose_name='Цена в TC')
    price_pc = models.DecimalField(max_digits=12, decimal_places=3, default=0, verbose_name='Цена в PC')
    primary_color = models.CharField(max_length=7, default='#71836a')
    secondary_color = models.CharField(max_length=7, default='#344638')
    accent_color = models.CharField(max_length=7, default='#d4cba4')
    is_available = models.BooleanField(default=True)
    available_until = models.DateTimeField(null=True, blank=True, verbose_name='Доступен до')
    is_default = models.BooleanField(default=False)

    class Meta:
        ordering = ['price_tc', 'title']
        verbose_name = 'Предмет инвентаря'
        verbose_name_plural = 'Предметы инвентаря'

    def __str__(self):
        return self.title


class PlayerInventory(models.Model):
    user = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='pixel_inventory')
    item = models.ForeignKey(InventoryItem, on_delete=models.CASCADE, related_name='owners')
    acquired_at = models.DateTimeField(auto_now_add=True)
    is_equipped = models.BooleanField(default=False)

    class Meta:
        constraints = [models.UniqueConstraint(fields=['user', 'item'], name='unique_player_inventory_item')]
        ordering = ['-acquired_at']
        verbose_name = 'Предмет игрока'
        verbose_name_plural = 'Инвентарь игроков'


class SitePoll(models.Model):
    question = models.CharField(max_length=240)
    description = models.CharField(max_length=500, blank=True)
    is_active = models.BooleanField(default=True)
    allow_change = models.BooleanField(default=False)
    ends_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at']
        verbose_name = 'Голосование'
        verbose_name_plural = 'Голосования'

    def __str__(self):
        return self.question


class PollOption(models.Model):
    poll = models.ForeignKey(SitePoll, on_delete=models.CASCADE, related_name='options')
    title = models.CharField(max_length=160)
    sort_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering = ['sort_order', 'id']
        verbose_name = 'Вариант ответа'
        verbose_name_plural = 'Варианты ответа'

    def __str__(self):
        return self.title


class PollVote(models.Model):
    poll = models.ForeignKey(SitePoll, on_delete=models.CASCADE, related_name='votes')
    option = models.ForeignKey(PollOption, on_delete=models.CASCADE, related_name='votes')
    user = models.ForeignKey('auth.User', on_delete=models.CASCADE, related_name='pixel_poll_votes')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        constraints = [models.UniqueConstraint(fields=['poll', 'user'], name='unique_player_poll_vote')]
        verbose_name = 'Голос игрока'
        verbose_name_plural = 'Голоса игроков'


class UpdateEntry(models.Model):
    CATEGORY_CHOICES = [('feature', 'Функция'), ('balance', 'Баланс'), ('event', 'Событие'), ('fix', 'Исправление')]
    title = models.CharField(max_length=160)
    body = models.TextField()
    category = models.CharField(max_length=12, choices=CATEGORY_CHOICES, default='feature')
    is_published = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at']
        verbose_name = 'Запись обновлений'
        verbose_name_plural = 'История обновлений'

    def __str__(self):
        return self.title
