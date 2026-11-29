from django.contrib import admin
from .models import Game, Article, SiteSettings, PlayerProfile, FriendRequest, UserBlock, DirectMessage, ChatRoom, ChatRoomMessage, CommunityReport, PlayerGameSave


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
    fieldsets = (('Оформление PIXEL', {'fields': ('christmas_mode',)}),)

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
    readonly_fields = ('user', 'google_sub', 'avatar_url', 'created_at', 'nickname_changed_at')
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
