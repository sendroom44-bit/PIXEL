from django.contrib import admin
from .models import Book, Chapter, ReadingProgress, Favorite, BookRating, BookComment


class ChapterInline(admin.TabularInline):
    model = Chapter
    extra = 0
    prepopulated_fields = {'slug': ('title',)}


@admin.register(Book)
class BookAdmin(admin.ModelAdmin):
    list_display = ('title', 'is_published', 'is_featured', 'sort_order')
    list_editable = ('is_published', 'is_featured', 'sort_order')
    prepopulated_fields = {'slug': ('title',)}
    search_fields = ('title', 'description')
    inlines = [ChapterInline]


@admin.register(Chapter)
class ChapterAdmin(admin.ModelAdmin):
    list_display = ('title', 'book', 'order', 'is_published')
    list_filter = ('book', 'is_published')
    list_editable = ('order', 'is_published')
    search_fields = ('title', 'content')


@admin.register(BookComment)
class BookCommentAdmin(admin.ModelAdmin):
    list_display = ('book', 'user', 'created_at', 'is_visible')
    list_filter = ('is_visible', 'book')
    list_editable = ('is_visible',)
    search_fields = ('body', 'user__username', 'book__title')


admin.site.register(ReadingProgress)
admin.site.register(Favorite)
admin.site.register(BookRating)
