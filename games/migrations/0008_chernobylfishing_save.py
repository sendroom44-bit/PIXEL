# Generated for PIXEL CHERNOBYL account saves and leaderboard.
from django.conf import settings
from django.db import migrations, models
import django.db.models.deletion


class Migration(migrations.Migration):
    dependencies = [
        ('games', '0007_tankroom'),
        migrations.swappable_dependency(settings.AUTH_USER_MODEL),
    ]

    operations = [
        migrations.CreateModel(
            name='ChernobylFishingSave',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('state', models.JSONField(default=dict, verbose_name='Игровое сохранение')),
                ('score', models.PositiveIntegerField(db_index=True, default=0, verbose_name='Рейтинг')),
                ('fish_count', models.PositiveIntegerField(default=0, verbose_name='Поймано рыб')),
                ('best_weight', models.FloatField(default=0, verbose_name='Лучший вес улова')),
                ('updated_at', models.DateTimeField(auto_now=True, verbose_name='Последнее сохранение')),
                ('user', models.OneToOneField(on_delete=django.db.models.deletion.CASCADE, related_name='chernobyl_fishing_save', to=settings.AUTH_USER_MODEL)),
            ],
            options={
                'verbose_name': 'Сохранение Чернобыльской рыбалки',
                'verbose_name_plural': 'Сохранения Чернобыльской рыбалки',
                'ordering': ['-score', '-fish_count', '-best_weight', 'updated_at'],
            },
        ),
    ]
