# Generated for PIXEL Winter Update 2027.
from django.conf import settings
from django.db import migrations, models
import django.db.models.deletion


class Migration(migrations.Migration):
    dependencies = [
        ('games', '0017_taras_bulba_post'),
        migrations.swappable_dependency(settings.AUTH_USER_MODEL),
    ]

    operations = [
        migrations.AddField(
            model_name='playerprofile', name='pc_balance',
            field=models.DecimalField(decimal_places=3, default=0, max_digits=20, verbose_name='Баланс PC'),
        ),
        migrations.AlterField(
            model_name='tankgarage', name='coins',
            field=models.DecimalField(decimal_places=3, default=120, max_digits=20, verbose_name='Баланс TC'),
        ),
        migrations.CreateModel(
            name='Achievement',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('title', models.CharField(max_length=100, verbose_name='Название медали')),
                ('slug', models.SlugField(max_length=100, unique=True)),
                ('description', models.CharField(blank=True, max_length=240)),
                ('rarity', models.CharField(choices=[('common','Обычная'),('uncommon','Необычная'),('rare','Редкая'),('epic','Эпическая'),('legendary','Легендарная')], default='common', max_length=12)),
                ('medal_style', models.CharField(choices=[('gold','Золото'),('silver','Серебро'),('bronze','Бронза'),('violet','Аметист'),('ice','Лёд'),('emerald','Изумруд')], default='gold', max_length=12)),
                ('is_secret', models.BooleanField(default=False)),
                ('is_active', models.BooleanField(default=True)),
                ('created_at', models.DateTimeField(auto_now_add=True)),
            ],
            options={'verbose_name':'Достижение','verbose_name_plural':'Достижения','ordering':['rarity','title']},
        ),
        migrations.CreateModel(
            name='DailyQuest',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('title', models.CharField(max_length=120)),
                ('description', models.CharField(blank=True, max_length=240)),
                ('quest_type', models.CharField(choices=[('login','Зайти на PIXEL'),('play_tanks','Сыграть в танки'),('tank_kills','Уничтожить танки'),('play_games','Открыть игру')], default='login', max_length=20)),
                ('goal', models.PositiveIntegerField(default=1)),
                ('reward_currency', models.CharField(choices=[('PC','PIXEL COINS'),('TC','TANK COINS')], default='PC', max_length=2)),
                ('reward_amount', models.DecimalField(decimal_places=3, default=1, max_digits=12)),
                ('is_active', models.BooleanField(default=True)),
                ('starts_at', models.DateTimeField(blank=True, null=True)),
                ('ends_at', models.DateTimeField(blank=True, null=True)),
            ],
            options={'verbose_name':'Ежедневное задание','verbose_name_plural':'Ежедневные задания','ordering':['id']},
        ),
        migrations.CreateModel(
            name='InventoryItem',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('title', models.CharField(max_length=100)),
                ('slug', models.SlugField(max_length=100, unique=True)),
                ('description', models.CharField(blank=True, max_length=240)),
                ('item_type', models.CharField(choices=[('tank_skin','Скин танка'),('profile_frame','Рамка профиля'),('profile_effect','Эффект профиля'),('title','Титул')], default='tank_skin', max_length=20)),
                ('rarity', models.CharField(choices=[('common','Обычная'),('uncommon','Необычная'),('rare','Редкая'),('epic','Эпическая'),('legendary','Легендарная')], default='common', max_length=12)),
                ('price_tc', models.DecimalField(decimal_places=3, default=0, max_digits=12)),
                ('primary_color', models.CharField(default='#71836a', max_length=7)),
                ('secondary_color', models.CharField(default='#344638', max_length=7)),
                ('accent_color', models.CharField(default='#d4cba4', max_length=7)),
                ('is_available', models.BooleanField(default=True)),
                ('is_default', models.BooleanField(default=False)),
            ],
            options={'verbose_name':'Предмет инвентаря','verbose_name_plural':'Предметы инвентаря','ordering':['price_tc','title']},
        ),
        migrations.CreateModel(
            name='SitePoll',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('question', models.CharField(max_length=240)),
                ('description', models.CharField(blank=True, max_length=500)),
                ('is_active', models.BooleanField(default=True)),
                ('allow_change', models.BooleanField(default=False)),
                ('ends_at', models.DateTimeField(blank=True, null=True)),
                ('created_at', models.DateTimeField(auto_now_add=True)),
            ],
            options={'verbose_name':'Голосование','verbose_name_plural':'Голосования','ordering':['-created_at']},
        ),
        migrations.CreateModel(
            name='UpdateEntry',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('title', models.CharField(max_length=160)),
                ('body', models.TextField()),
                ('category', models.CharField(choices=[('feature','Функция'),('balance','Баланс'),('event','Событие'),('fix','Исправление')], default='feature', max_length=12)),
                ('is_published', models.BooleanField(default=True)),
                ('created_at', models.DateTimeField(auto_now_add=True)),
            ],
            options={'verbose_name':'Запись обновлений','verbose_name_plural':'История обновлений','ordering':['-created_at']},
        ),
        migrations.CreateModel(
            name='WalletTransaction',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('action', models.CharField(choices=[('exchange','Обмен валюты'),('transfer','Перевод игроку'),('grant','Выдача администрацией'),('quest','Награда за задание'),('purchase','Покупка предмета'),('reversal','Возврат')], db_index=True, max_length=16)),
                ('source_currency', models.CharField(blank=True, choices=[('PC','PIXEL COINS'),('TC','TANK COINS')], max_length=2)),
                ('target_currency', models.CharField(blank=True, choices=[('PC','PIXEL COINS'),('TC','TANK COINS')], max_length=2)),
                ('amount', models.DecimalField(decimal_places=3, default=0, max_digits=20)),
                ('fee', models.DecimalField(decimal_places=3, default=0, max_digits=20)),
                ('net_amount', models.DecimalField(decimal_places=3, default=0, max_digits=20)),
                ('reason', models.CharField(blank=True, max_length=240)),
                ('idempotency_key', models.CharField(blank=True, max_length=64, null=True, unique=True)),
                ('created_at', models.DateTimeField(auto_now_add=True, db_index=True)),
                ('created_by', models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.SET_NULL, related_name='pixel_wallet_admin_actions', to=settings.AUTH_USER_MODEL)),
                ('from_user', models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.SET_NULL, related_name='pixel_wallet_sent', to=settings.AUTH_USER_MODEL)),
                ('to_user', models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.SET_NULL, related_name='pixel_wallet_received', to=settings.AUTH_USER_MODEL)),
            ],
            options={'verbose_name':'Операция PIXEL','verbose_name_plural':'История операций PIXEL','ordering':['-created_at']},
        ),
        migrations.AddField(
            model_name='tankgarage', name='equipped_skin',
            field=models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.SET_NULL, related_name='equipped_in_garages', to='games.inventoryitem'),
        ),
        migrations.CreateModel(
            name='PollOption',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('title', models.CharField(max_length=160)),
                ('sort_order', models.PositiveSmallIntegerField(default=0)),
                ('poll', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='options', to='games.sitepoll')),
            ],
            options={'verbose_name':'Вариант ответа','verbose_name_plural':'Варианты ответа','ordering':['sort_order','id']},
        ),
        migrations.CreateModel(
            name='PlayerAchievement',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('reason', models.CharField(blank=True, max_length=240)),
                ('granted_at', models.DateTimeField(auto_now_add=True)),
                ('achievement', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='holders', to='games.achievement')),
                ('granted_by', models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.SET_NULL, related_name='pixel_achievement_grants', to=settings.AUTH_USER_MODEL)),
                ('user', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='pixel_achievements', to=settings.AUTH_USER_MODEL)),
            ],
            options={'verbose_name':'Медаль игрока','verbose_name_plural':'Медали игроков','ordering':['-granted_at']},
        ),
        migrations.AddConstraint(
            model_name='playerachievement',
            constraint=models.UniqueConstraint(fields=('user','achievement'), name='unique_player_achievement'),
        ),
        migrations.CreateModel(
            name='PlayerInventory',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('acquired_at', models.DateTimeField(auto_now_add=True)),
                ('is_equipped', models.BooleanField(default=False)),
                ('item', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='owners', to='games.inventoryitem')),
                ('user', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='pixel_inventory', to=settings.AUTH_USER_MODEL)),
            ],
            options={'verbose_name':'Предмет игрока','verbose_name_plural':'Инвентарь игроков','ordering':['-acquired_at']},
        ),
        migrations.AddConstraint(
            model_name='playerinventory',
            constraint=models.UniqueConstraint(fields=('user','item'), name='unique_player_inventory_item'),
        ),
        migrations.CreateModel(
            name='DailyQuestProgress',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('day', models.DateField(db_index=True)),
                ('progress', models.PositiveIntegerField(default=0)),
                ('completed', models.BooleanField(default=False)),
                ('claimed', models.BooleanField(default=False)),
                ('quest', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='progress_rows', to='games.dailyquest')),
                ('user', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='pixel_daily_quests', to=settings.AUTH_USER_MODEL)),
            ],
            options={'verbose_name':'Прогресс ежедневного задания','verbose_name_plural':'Прогресс ежедневных заданий','ordering':['quest_id']},
        ),
        migrations.AddConstraint(
            model_name='dailyquestprogress',
            constraint=models.UniqueConstraint(fields=('user','quest','day'), name='unique_daily_quest_progress'),
        ),
        migrations.CreateModel(
            name='PollVote',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('created_at', models.DateTimeField(auto_now_add=True)),
                ('option', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='votes', to='games.polloption')),
                ('poll', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='votes', to='games.sitepoll')),
                ('user', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='pixel_poll_votes', to=settings.AUTH_USER_MODEL)),
            ],
            options={'verbose_name':'Голос игрока','verbose_name_plural':'Голоса игроков'},
        ),
        migrations.AddConstraint(
            model_name='pollvote',
            constraint=models.UniqueConstraint(fields=('poll','user'), name='unique_player_poll_vote'),
        ),
    ]
