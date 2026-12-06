from django.contrib.auth.decorators import login_required
from django.db.models import Avg, Count
from django.http import JsonResponse, HttpResponseBadRequest
from django.shortcuts import get_object_or_404, redirect, render
from django.views.decorators.http import require_POST

from games.models import Game
from .models import Book, Chapter, ReadingProgress, Favorite, BookRating, BookComment


def library_home(request):
    books = Book.objects.filter(is_published=True).annotate(
        rating_average=Avg('ratings__value'),
        rating_count=Count('ratings', distinct=True),
    )
    featured = books.filter(is_featured=True).first() or books.first()
    games = Game.objects.filter(is_visible=True, is_enabled=True).exclude(slug='authority-3d')[:4]
    progress = []
    if request.user.is_authenticated:
        progress = ReadingProgress.objects.filter(user=request.user, book__is_published=True).select_related('book', 'chapter')[:4]
    return render(request, 'books/home.html', {
        'books': books,
        'featured': featured,
        'games': games,
        'reading_progress': progress,
    })


def book_detail(request, slug):
    book = get_object_or_404(Book.objects.filter(is_published=True), slug=slug)
    chapters = book.chapters.filter(is_published=True)
    comments = book.comments.filter(is_visible=True).select_related('user', 'chapter')[:50]
    rating = book.ratings.aggregate(average=Avg('value'), count=Count('id'))
    user_rating = BookRating.objects.filter(user=request.user, book=book).first() if request.user.is_authenticated else None
    is_favorite = Favorite.objects.filter(user=request.user, book=book).exists() if request.user.is_authenticated else False
    progress = ReadingProgress.objects.filter(user=request.user, book=book).select_related('chapter').first() if request.user.is_authenticated else None
    return render(request, 'books/detail.html', {
        'book': book, 'chapters': chapters, 'comments': comments,
        'rating': rating, 'user_rating': user_rating,
        'is_favorite': is_favorite, 'progress': progress,
    })


def read_chapter(request, slug, chapter_slug):
    book = get_object_or_404(Book.objects.filter(is_published=True), slug=slug)
    chapter = get_object_or_404(book.chapters.filter(is_published=True), slug=chapter_slug)
    chapters = list(book.chapters.filter(is_published=True))
    index = chapters.index(chapter)
    previous_chapter = chapters[index - 1] if index > 0 else None
    next_chapter = chapters[index + 1] if index + 1 < len(chapters) else None
    saved_position = 0
    if request.user.is_authenticated:
        progress, created = ReadingProgress.objects.get_or_create(
            user=request.user, book=book,
            defaults={'chapter': chapter, 'position': 0},
        )
        if not created and progress.chapter_id != chapter.id:
            progress.chapter = chapter
            progress.position = 0
            progress.save(update_fields=['chapter', 'position', 'updated_at'])
        saved_position = progress.position
    return render(request, 'books/reader.html', {
        'book': book, 'chapter': chapter,
        'previous_chapter': previous_chapter, 'next_chapter': next_chapter,
        'saved_position': saved_position,
    })


@login_required
@require_POST
def save_progress(request, slug, chapter_slug):
    book = get_object_or_404(Book.objects.filter(is_published=True), slug=slug)
    chapter = get_object_or_404(book.chapters.filter(is_published=True), slug=chapter_slug)
    try:
        position = max(0, int(request.POST.get('position', '0')))
    except (TypeError, ValueError):
        return HttpResponseBadRequest('Некорректная позиция чтения')
    ReadingProgress.objects.update_or_create(
        user=request.user, book=book,
        defaults={'chapter': chapter, 'position': position},
    )
    return JsonResponse({'saved': True})


@login_required
@require_POST
def toggle_favorite(request, slug):
    book = get_object_or_404(Book.objects.filter(is_published=True), slug=slug)
    favorite, created = Favorite.objects.get_or_create(user=request.user, book=book)
    if not created:
        favorite.delete()
    return redirect('book_detail', slug=slug)


@login_required
@require_POST
def rate_book(request, slug):
    book = get_object_or_404(Book.objects.filter(is_published=True), slug=slug)
    try:
        value = int(request.POST.get('rating', '0'))
    except (TypeError, ValueError):
        return HttpResponseBadRequest('Некорректная оценка')
    if value < 1 or value > 5:
        return HttpResponseBadRequest('Оценка должна быть от 1 до 5')
    BookRating.objects.update_or_create(user=request.user, book=book, defaults={'value': value})
    return redirect('book_detail', slug=slug)


@login_required
@require_POST
def add_comment(request, slug):
    book = get_object_or_404(Book.objects.filter(is_published=True), slug=slug)
    body = request.POST.get('body', '').strip()
    if not body or len(body) > 2000:
        return HttpResponseBadRequest('Комментарий должен содержать от 1 до 2000 символов')
    chapter_id = request.POST.get('chapter')
    chapter = None
    if chapter_id:
        chapter = get_object_or_404(book.chapters, pk=chapter_id)
    BookComment.objects.create(user=request.user, book=book, chapter=chapter, body=body)
    return redirect('book_detail', slug=slug)


@login_required
def my_library(request):
    favorites = Favorite.objects.filter(user=request.user).select_related('book')
    progress = ReadingProgress.objects.filter(user=request.user).select_related('book', 'chapter')
    return render(request, 'books/shelf.html', {'favorites': favorites, 'progress': progress})
