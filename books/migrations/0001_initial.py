# Generated for Pixel Bibliopostum
import django.db.models.deletion
from django.conf import settings
from django.db import migrations, models
from django.utils import timezone


def add_secretary(apps, schema_editor):
    Book = apps.get_model('books', 'Book')
    Book.objects.get_or_create(
        slug='sekretar',
        defaults={
            'title': 'Секретарь',
            'subtitle': 'Криминальная драма с мистическими элементами',
            'description': 'Авторский роман, действие которого разворачивается в атмосфере 1990-х. Страница книги и место для публикации глав.',
            'is_published': True,
            'is_featured': True,
            'sort_order': 1,
        },
    )


class Migration(migrations.Migration):
    initial = True
    dependencies = [
        migrations.swappable_dependency(settings.AUTH_USER_MODEL),
        ('games', '0016_tankgarage'),
    ]
    operations = [
        migrations.CreateModel(
            name='Book',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('title', models.CharField(max_length=200, verbose_name='Название')),
                ('slug', models.SlugField(max_length=200, unique=True)),
                ('subtitle', models.CharField(blank=True, max_length=240, verbose_name='Подзаголовок')),
                ('description', models.TextField(blank=True, verbose_name='Аннотация')),
                ('cover', models.ImageField(blank=True, null=True, upload_to='book_covers/', verbose_name='Обложка')),
                ('is_published', models.BooleanField(default=False, verbose_name='Опубликована')),
                ('is_featured', models.BooleanField(default=False, verbose_name='На главной')),
                ('sort_order', models.PositiveIntegerField(default=100)),
                ('created_at', models.DateTimeField(default=timezone.now)),
            ],
            options={'ordering': ['-is_featured', 'sort_order', 'title'], 'verbose_name': 'Книга', 'verbose_name_plural': 'Книги'},
        ),
        migrations.CreateModel(
            name='Chapter',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('title', models.CharField(max_length=200, verbose_name='Название главы')),
                ('slug', models.SlugField(max_length=200)),
                ('content', models.TextField(blank=True, verbose_name='Текст главы')),
                ('order', models.PositiveIntegerField(default=1)),
                ('is_published', models.BooleanField(default=False, verbose_name='Опубликована')),
                ('book', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='chapters', to='books.book')),
            ],
            options={'ordering': ['order', 'id'], 'unique_together': {('book', 'slug')}, 'verbose_name': 'Глава', 'verbose_name_plural': 'Главы'},
        ),
        migrations.CreateModel(
            name='ReadingProgress',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('position', models.PositiveIntegerField(default=0)),
                ('updated_at', models.DateTimeField(auto_now=True)),
                ('book', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='reading_progress', to='books.book')),
                ('chapter', models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.SET_NULL, to='books.chapter')),
                ('user', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='book_reading_progress', to=settings.AUTH_USER_MODEL)),
            ],
            options={'ordering': ['-updated_at'], 'unique_together': {('user', 'book')}, 'verbose_name': 'Прогресс чтения', 'verbose_name_plural': 'Прогресс чтения'},
        ),
        migrations.CreateModel(
            name='Favorite',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('created_at', models.DateTimeField(auto_now_add=True)),
                ('book', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='favorited_by', to='books.book')),
                ('user', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='book_favorites', to=settings.AUTH_USER_MODEL)),
            ],
            options={'unique_together': {('user', 'book')}, 'verbose_name': 'Избранная книга', 'verbose_name_plural': 'Избранные книги'},
        ),
        migrations.CreateModel(
            name='BookRating',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('value', models.PositiveSmallIntegerField()),
                ('updated_at', models.DateTimeField(auto_now=True)),
                ('book', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='ratings', to='books.book')),
                ('user', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, to=settings.AUTH_USER_MODEL)),
            ],
            options={'unique_together': {('user', 'book')}, 'verbose_name': 'Оценка книги', 'verbose_name_plural': 'Оценки книг'},
        ),
        migrations.CreateModel(
            name='BookComment',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('body', models.TextField(max_length=2000)),
                ('is_visible', models.BooleanField(default=True, verbose_name='Показывать')),
                ('created_at', models.DateTimeField(auto_now_add=True)),
                ('book', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='comments', to='books.book')),
                ('chapter', models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.SET_NULL, related_name='comments', to='books.chapter')),
                ('user', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, to=settings.AUTH_USER_MODEL)),
            ],
            options={'ordering': ['-created_at'], 'verbose_name': 'Комментарий к книге', 'verbose_name_plural': 'Комментарии к книгам'},
        ),
        migrations.RunPython(add_secretary, migrations.RunPython.noop),
    ]
