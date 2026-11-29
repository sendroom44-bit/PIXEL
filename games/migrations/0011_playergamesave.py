# Shared cloud save slots for all PIXEL games.
from django.conf import settings
from django.db import migrations, models
import django.db.models.deletion


class Migration(migrations.Migration):
    dependencies = [
        ('games', '0010_pixel_community'),
        migrations.swappable_dependency(settings.AUTH_USER_MODEL),
    ]

    operations = [
        migrations.CreateModel(
            name='PlayerGameSave',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('game_slug', models.SlugField(max_length=80, verbose_name='Код игры')),
                ('state', models.JSONField(default=dict, verbose_name='Игровое состояние')),
                ('updated_at', models.DateTimeField(auto_now=True, verbose_name='Последнее сохранение')),
                ('user', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='pixel_game_saves', to=settings.AUTH_USER_MODEL)),
            ],
            options={
                'verbose_name': 'Сохранение игры',
                'verbose_name_plural': 'Сохранения игр',
                'ordering': ['-updated_at'],
            },
        ),
        migrations.AddConstraint(
            model_name='playergamesave',
            constraint=models.UniqueConstraint(fields=('user', 'game_slug'), name='unique_player_game_save'),
        ),
    ]
