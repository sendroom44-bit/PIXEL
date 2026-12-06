from django.conf import settings
from django.db import models
from django.utils import timezone


class Book(models.Model):
    title = models.CharField(max_length=200, verbose_name='Название')
    slug = models.SlugField(max_length=200, unique=True)
    subtitle = models.CharField(max_length=240, blank=True, verbose_name='Подзаголовок')
    description = models.TextField(blank=True, verbose_name='Аннотация')
    cover = models.ImageField(upload_to='book_covers/', blank=True, null=True, verbose_name='Обложка')
    is_published = models.BooleanField(default=False, verbose_name='Опубликована')
    is_featured = models.BooleanField(default=False, verbose_name='На главной')
    sort_order = models.PositiveIntegerField(default=100)
    created_at = models.DateTimeField(default=timezone.now)

    class Meta:
        ordering = ['-is_featured', 'sort_order', 'title']
        verbose_name = 'Книга'
        verbose_name_plural = 'Книги'

    def __str__(self):
        return self.title


class Chapter(models.Model):
    book = models.ForeignKey(Book, on_delete=models.CASCADE, related_name='chapters')
    title = models.CharField(max_length=200, verbose_name='Название главы')
    slug = models.SlugField(max_length=200)
    content = models.TextField(blank=True, verbose_name='Текст главы')
    order = models.PositiveIntegerField(default=1)
    is_published = models.BooleanField(default=False, verbose_name='Опубликована')

    class Meta:
        ordering = ['order', 'id']
        unique_together = [('book', 'slug')]
        verbose_name = 'Глава'
        verbose_name_plural = 'Главы'

    def __str__(self):
        return '%s — %s' % (self.book.title, self.title)


class ReadingProgress(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='book_reading_progress')
    book = models.ForeignKey(Book, on_delete=models.CASCADE, related_name='reading_progress')
    chapter = models.ForeignKey(Chapter, on_delete=models.SET_NULL, null=True, blank=True)
    position = models.PositiveIntegerField(default=0)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        unique_together = [('user', 'book')]
        ordering = ['-updated_at']
        verbose_name = 'Прогресс чтения'
        verbose_name_plural = 'Прогресс чтения'


class Favorite(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='book_favorites')
    book = models.ForeignKey(Book, on_delete=models.CASCADE, related_name='favorited_by')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = [('user', 'book')]
        verbose_name = 'Избранная книга'
        verbose_name_plural = 'Избранные книги'


class BookRating(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE)
    book = models.ForeignKey(Book, on_delete=models.CASCADE, related_name='ratings')
    value = models.PositiveSmallIntegerField()
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        unique_together = [('user', 'book')]
        verbose_name = 'Оценка книги'
        verbose_name_plural = 'Оценки книг'


class BookComment(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE)
    book = models.ForeignKey(Book, on_delete=models.CASCADE, related_name='comments')
    chapter = models.ForeignKey(Chapter, on_delete=models.SET_NULL, null=True, blank=True, related_name='comments')
    body = models.TextField(max_length=2000)
    is_visible = models.BooleanField(default=True, verbose_name='Показывать')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at']
        verbose_name = 'Комментарий к книге'
        verbose_name_plural = 'Комментарии к книгам'

    def __str__(self):
        return 'Комментарий %s к %s' % (self.user, self.book)
