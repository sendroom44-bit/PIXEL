from django.contrib import admin
from .models import Game, Article, SiteSettings, PlayerProfile, FriendRequest, UserBlock, DirectMessage, ChatRoom, ChatRoomMessage, CommunityReport, PlayerGameSave, TankGarage, WalletTransaction, Achievement, PlayerAchievement, DailyQuest, DailyQuestProgress, InventoryItem, PlayerInventory, SitePoll, PollOption, PollVote, UpdateEntry


@admin.register(Game)
class GameAdmin(admin.ModelAdmin):
    list_display = ('name', 'category', 'sort_order', 'is_visible', 'is_enabled', 'is_new')
    list_editable = ('category', 'sort_order', 'is_visible', 'is_enabled', 'is_new')
    list_filter = ('category', 'is_visible', 'is_enabled', 'is_new')
    search_fields = ('name', 'slug', 'description')
    ordering = ('sort_order', 'name')
    fieldsets = (
        ('Основное', {'fields': ('name', 'slug', 'description', 'category')}),
        ('Публикация и доступ', {'fields': ('sort_order', 'is_visible', 'is_enabled', 'is_new')}),
    )


@admin.register(Article)
class ArticleAdmin(admin.ModelAdmin):
    list_display = ('title', 'category', 'is_published', 'created_at')
    list_filter = ('category', 'is_published')
    search_fields = ('title', 'description')
    prepopulated_fields = {'slug': ('title',)}
    date_hierarchy = 'created_at'


@admin.register(SiteSettings)
class SiteSettingsAdmin(admin.ModelAdmin):
    list_display = ('__str__',)
    fieldsets = (('Оформление PIXEL', {'fields': ('christmas_mode', 'winter_event_ends_at')}),)

    def has_add_permission(self, request):
        return not SiteSettings.objects.exists()

    def has_delete_permission(self, request, obj=None):
        return False


@admin.register(PlayerProfile)
class PlayerProfileAdmin(admin.ModelAdmin):
    list_display = ('nickname', 'user', 'is_premium', 'premium_until', 'created_at')
    list_editable = ('is_premium', 'premium_until')
    list_filter = ('is_premium', 'created_at')
    search_fields = ('nickname', 'user__email', 'user__username')
    readonly_fields = ('user', 'google_sub', 'avatar_url', 'created_at', 'nickname_changed_at', 'pc_balance')
    ordering = ('-created_at',)


@admin.register(FriendRequest)
class FriendRequestAdmin(admin.ModelAdmin):
    list_display = ('sender', 'recipient', 'status', 'created_at')
    list_filter = ('status', 'created_at')
    search_fields = ('sender__username', 'recipient__username', 'sender__player_profile__nickname', 'recipient__player_profile__nickname')


@admin.register(UserBlock)
class UserBlockAdmin(admin.ModelAdmin):
    list_display = ('blocker', 'blocked', 'created_at')
    search_fields = ('blocker__username', 'blocked__username')


@admin.register(DirectMessage)
class DirectMessageAdmin(admin.ModelAdmin):
    list_display = ('sender', 'recipient', 'created_at', 'is_read')
    list_filter = ('is_read', 'created_at')
    search_fields = ('sender__username', 'recipient__username', 'body')
    readonly_fields = ('sender', 'recipient', 'body', 'created_at')


@admin.register(ChatRoom)
class ChatRoomAdmin(admin.ModelAdmin):
    list_display = ('title', 'slug', 'is_active')
    list_editable = ('is_active',)


@admin.register(ChatRoomMessage)
class ChatRoomMessageAdmin(admin.ModelAdmin):
    list_display = ('room', 'sender', 'created_at')
    list_filter = ('room', 'created_at')
    search_fields = ('sender__username', 'body')
    readonly_fields = ('room', 'sender', 'body', 'created_at')


@admin.register(CommunityReport)
class CommunityReportAdmin(admin.ModelAdmin):
    list_display = ('reporter', 'reported_user', 'reason', 'created_at', 'is_reviewed')
    list_filter = ('is_reviewed', 'created_at')
    list_editable = ('is_reviewed',)
    search_fields = ('reporter__username', 'reported_user__username', 'reason')


@admin.register(PlayerGameSave)
class PlayerGameSaveAdmin(admin.ModelAdmin):
    list_display = ('user', 'game_slug', 'updated_at')
    list_filter = ('game_slug', 'updated_at')
    search_fields = ('user__username', 'user__email', 'game_slug')
    readonly_fields = ('user', 'game_slug', 'state', 'updated_at')


@admin.register(TankGarage)
class TankGarageAdmin(admin.ModelAdmin):
    list_display = ('user', 'coins', 'engine_level', 'armor_level', 'cannon_level', 'equipped_skin')
    search_fields = ('user__username', 'user__email')
    readonly_fields = ('coins', 'updated_at')


@admin.register(WalletTransaction)
class WalletTransactionAdmin(admin.ModelAdmin):
    list_display = ('action', 'from_user', 'to_user', 'source_currency', 'target_currency', 'amount', 'fee', 'net_amount', 'created_at')
    list_filter = ('action', 'source_currency', 'target_currency', 'created_at')
    search_fields = ('from_user__username', 'to_user__username', 'reason')
    readonly_fields = ('action', 'from_user', 'to_user', 'source_currency', 'target_currency', 'amount', 'fee', 'net_amount', 'reason', 'idempotency_key', 'created_by', 'created_at')


@admin.register(Achievement)
class AchievementAdmin(admin.ModelAdmin):
    list_display = ('title', 'rarity', 'medal_style', 'is_secret', 'is_active')
    list_filter = ('rarity', 'medal_style', 'is_secret', 'is_active')
    search_fields = ('title', 'slug', 'description')
    prepopulated_fields = {'slug': ('title',)}


@admin.register(PlayerAchievement)
class PlayerAchievementAdmin(admin.ModelAdmin):
    list_display = ('user', 'achievement', 'granted_by', 'granted_at')
    search_fields = ('user__username', 'user__player_profile__nickname', 'achievement__title')
    readonly_fields = ('user', 'achievement', 'granted_by', 'reason', 'granted_at')
    def has_add_permission(self, request): return False
    def has_change_permission(self, request, obj=None): return False
    def has_delete_permission(self, request, obj=None): return False


@admin.register(DailyQuest)
class DailyQuestAdmin(admin.ModelAdmin):
    list_display = ('title', 'quest_type', 'goal', 'reward_currency', 'reward_amount', 'is_active', 'starts_at', 'ends_at')
    list_filter = ('quest_type', 'reward_currency', 'is_active')
    search_fields = ('title', 'description')


@admin.register(DailyQuestProgress)
class DailyQuestProgressAdmin(admin.ModelAdmin):
    list_display = ('user', 'quest', 'day', 'progress', 'completed', 'claimed')
    list_filter = ('day', 'completed', 'claimed')
    search_fields = ('user__username', 'quest__title')
    readonly_fields = ('user', 'quest', 'day', 'progress', 'completed', 'claimed')


@admin.register(InventoryItem)
class InventoryItemAdmin(admin.ModelAdmin):
    list_display = ('title', 'item_type', 'rarity', 'price_tc', 'is_available', 'available_until', 'is_default')
    list_filter = ('item_type', 'rarity', 'is_available')
    search_fields = ('title', 'slug', 'description')
    prepopulated_fields = {'slug': ('title',)}


@admin.register(PlayerInventory)
class PlayerInventoryAdmin(admin.ModelAdmin):
    list_display = ('user', 'item', 'acquired_at', 'is_equipped')
    list_filter = ('item__item_type', 'item__rarity', 'is_equipped')
    search_fields = ('user__username', 'user__player_profile__nickname', 'item__title')
    readonly_fields = ('user', 'item', 'acquired_at', 'is_equipped')
    def has_add_permission(self, request): return False
    def has_change_permission(self, request, obj=None): return False
    def has_delete_permission(self, request, obj=None): return False


class PollOptionInline(admin.TabularInline):
    model = PollOption
    extra = 2


@admin.register(SitePoll)
class SitePollAdmin(admin.ModelAdmin):
    list_display = ('question', 'is_active', 'allow_change', 'ends_at', 'created_at')
    list_filter = ('is_active', 'allow_change')
    search_fields = ('question', 'description')
    inlines = (PollOptionInline,)


@admin.register(PollVote)
class PollVoteAdmin(admin.ModelAdmin):
    list_display = ('poll', 'option', 'user', 'created_at')
    list_filter = ('poll', 'created_at')
    search_fields = ('user__username', 'poll__question', 'option__title')
    readonly_fields = ('poll', 'option', 'user', 'created_at')


@admin.register(UpdateEntry)
class UpdateEntryAdmin(admin.ModelAdmin):
    list_display = ('title', 'category', 'is_published', 'created_at')
    list_filter = ('category', 'is_published', 'created_at')
    search_fields = ('title', 'body')
