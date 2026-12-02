from django.db import migrations, models


class Migration(migrations.Migration):
    dependencies = [('games', '0012_pixel_premium')]
    operations = [
        migrations.AddField(
            model_name='game',
            name='game_data',
            field=models.JSONField(blank=True, default=dict, verbose_name='Данные конструктора PIXEL'),
        ),
    ]
