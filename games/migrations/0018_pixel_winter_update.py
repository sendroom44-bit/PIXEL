# Generated for PIXEL Winter Update 2027.
from django.conf import settings
from django.db import migrations, models
import datetime
import django.db.models.deletion


def seed_initial_rewards(apps, schema_editor):
    Achievement = apps.get_model('games', 'Achievement')
    DailyQuest = apps.get_model('games', 'DailyQuest')
    InventoryItem = apps.get_model('games', 'InventoryItem')
    SitePoll = apps.get_model('games', 'SitePoll')
    PollOption = apps.get_model('games', 'PollOption')
    UpdateEntry = apps.get_model('games', 'UpdateEntry')

    Achievement.objects.get_or_create(slug='first-steps', defaults={
        'title': 'Первый шаг', 'description': 'Ты стал частью PIXEL.',
        'rarity': 'common', 'medal_style': 'ice', 'is_active': True,
    })
    Achievement.objects.get_or_create(slug='steel-will', defaults={
        'title': 'Стальная воля', 'description': 'За упорство и боевой дух.',
        'rarity': 'rare', 'medal_style': 'silver', 'is_active': True,
    })
    Achievement.objects.get_or_create(slug='winter-pioneer', defaults={
        'title': 'Зимний первопроходец', 'description': 'Участник зимнего обновления PIXEL 2027.',
        'rarity': 'legendary', 'medal_style': 'ice', 'is_active': True,
    })
    DailyQuest.objects.get_or_create(title='Зимний привет', defaults={
        'description': 'Зайди в PIXEL в период зимнего события.',
        'quest_type': 'login', 'goal': 1, 'reward_currency': 'PC', 'reward_amount': 10,
        'is_active': True, 'ends_at': datetime.datetime(2027, 1, 15, 21, 59, 59, tzinfo=datetime.timezone.utc),
    })
    DailyQuest.objects.get_or_create(title='Зимний дозор', defaults={
        'description': 'Открой танковый режим во время зимнего события.',
        'quest_type': 'play_tanks', 'goal': 1, 'reward_currency': 'TC', 'reward_amount': 30,
        'is_active': True, 'ends_at': datetime.datetime(2027, 1, 15, 21, 59, 59, tzinfo=datetime.timezone.utc),
    })
    DailyQuest.objects.get_or_create(title='Заглянуть на PIXEL', defaults={
        'description': 'Открой страницу наград один раз за день.',
        'quest_type': 'login', 'goal': 1, 'reward_currency': 'PC', 'reward_amount': 5,
        'is_active': True,
    })
    DailyQuest.objects.get_or_create(title='Выйти на арену', defaults={
        'description': 'Зайди в танковый режим.',
        'quest_type': 'play_tanks', 'goal': 1, 'reward_currency': 'TC', 'reward_amount': 25,
        'is_active': True,
    })
    DailyQuest.objects.get_or_create(title='Стальной натиск', defaults={
        'description': 'Уничтожь три танка соперников в онлайн-боях.',
        'quest_type': 'tank_kills', 'goal': 3, 'reward_currency': 'TC', 'reward_amount': 50,
        'is_active': True,
    })
    InventoryItem.objects.get_or_create(slug='field-green', defaults={
        'title': 'Полевой стандарт', 'description': 'Базовый фирменный камуфляж PIXEL.',
        'item_type': 'tank_skin', 'rarity': 'common', 'price_tc': 0,
        'primary_color': '#71836a', 'secondary_color': '#344638', 'accent_color': '#d4cba4',
        'is_available': True, 'is_default': True,
    })
    InventoryItem.objects.get_or_create(slug='arctic-guard', defaults={
        'title': 'Полярный дозор', 'description': 'Холодный камуфляж с ледяными акцентами.',
        'item_type': 'tank_skin', 'rarity': 'rare', 'price_tc': 400,
        'primary_color': '#a9c9d5', 'secondary_color': '#425b72', 'accent_color': '#e8f5f5',
        'is_available': True,
    })
    InventoryItem.objects.get_or_create(slug='amethyst-frame', defaults={
        'title': 'Рамка «Аметист»', 'description': 'Фиолетовая рамка для оформления профиля.',
        'item_type': 'profile_frame', 'rarity': 'rare', 'price_pc': 25,
        'primary_color': '#b69aff', 'secondary_color': '#493078', 'accent_color': '#f0dcff', 'is_available': True,
    })
    InventoryItem.objects.get_or_create(slug='neon-profile', defaults={
        'title': 'Неоновый профиль', 'description': 'Яркий декоративный эффект для профиля.',
        'item_type': 'profile_effect', 'rarity': 'epic', 'price_pc': 40,
        'primary_color': '#62d9ff', 'secondary_color': '#30226d', 'accent_color': '#d4a6ff', 'is_available': True,
    })
    InventoryItem.objects.get_or_create(slug='pixel-pioneer-title', defaults={
        'title': 'Титул «Пионер PIXEL»', 'description': 'Особый титул для витрины профиля.',
        'item_type': 'title', 'rarity': 'legendary', 'price_pc': 50,
        'primary_color': '#f4d98a', 'secondary_color': '#76532d', 'accent_color': '#fff1c8', 'is_available': True,
    })
    InventoryItem.objects.get_or_create(slug='winter-frost', defaults={
        'title': 'Морозный фронт', 'description': 'Сезонный ледяной камуфляж зимнего события 2027 года.',
        'item_type': 'tank_skin', 'rarity': 'legendary', 'price_tc': 900,
        'primary_color': '#b9e5f5', 'secondary_color': '#355c7a', 'accent_color': '#f4ffff',
        'is_available': True, 'available_until': datetime.datetime(2027, 1, 15, 21, 59, 59, tzinfo=datetime.timezone.utc),
    })
    InventoryItem.objects.get_or_create(slug='night-hunter', defaults={
        'title': 'Ночной охотник', 'description': 'Тёмный бронекорпус с фиолетовыми деталями.',
        'item_type': 'tank_skin', 'rarity': 'epic', 'price_tc': 700,
        'primary_color': '#765c9d', 'secondary_color': '#28243c', 'accent_color': '#c4a7ff',
        'is_available': True,
    })
    poll, _ = SitePoll.objects.get_or_create(question='Что стоит развивать в PIXEL следующим?', defaults={
        'description': 'Голосование сообщества: выбери направление будущего обновления.',
        'is_active': True, 'allow_change': False,
    })
    for i, title in enumerate(['Новые карты для танков', 'Больше скинов и медалей', 'Новые игровые режимы', 'Социальные функции']):
        PollOption.objects.get_or_create(poll=poll, title=title, defaults={'sort_order': i})
    UpdateEntry.objects.get_or_create(title='PIXEL Winter Update 2027', defaults={
        'body': 'Добавлены PC и TC, обмен валюты, переводы между игроками, ежедневные задания, медали, инвентарь, магазин косметики и голосования. Новогодний ивент продлится до 15 января 2027 года.',
        'category': 'event', 'is_published': True,
    })


class Migration(migrations.Migration):
    dependencies = [
        ('games', '0017_taras_bulba_post'),
        migrations.swappable_dependency(settings.AUTH_USER_MODEL),
    ]

    operations = [
        migrations.AddField(
            model_name='sitesettings', name='winter_event_ends_at',
            field=models.DateTimeField(default=datetime.datetime(2027, 1, 15, 21, 59, 59, tzinfo=datetime.timezone.utc), verbose_name='Окончание зимнего события'),
        ),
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
        migrations.AddField(
            model_name='inventoryitem', name='price_pc',
            field=models.DecimalField(decimal_places=3, default=0, max_digits=12, verbose_name='Цена в PC'),
        ),
        migrations.AddField(
            model_name='inventoryitem', name='available_until',
            field=models.DateTimeField(blank=True, null=True, verbose_name='Доступен до'),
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
        migrations.RunPython(seed_initial_rewards, migrations.RunPython.noop),
    ]
