from django.db import migrations, models


class Migration(migrations.Migration):
    dependencies = [
        ('games', '0018_pixel_winter_update'),
    ]

    operations = [
        migrations.AlterModelOptions(
            name='game',
            options={
                'ordering': ['sort_order', 'name'],
                'verbose_name': 'Игра',
                'verbose_name_plural': 'Игры',
            },
        ),
        migrations.AlterField(
            model_name='wallettransaction',
            name='action',
            field=models.CharField(choices=[('exchange','Обмен валюты'),('transfer','Перевод игроку'),('grant','Выдача администрацией'),('quest','Награда за задание'),('game_reward','Награда за игру'),('purchase','Покупка предмета'),('reversal','Возврат')], db_index=True, max_length=16),
        ),
        migrations.AlterField(
            model_name='game',
            name='is_new',
            field=models.BooleanField(default=False, verbose_name='Показывать NEW'),
        ),
        migrations.AlterField(
            model_name='game',
            name='is_visible',
            field=models.BooleanField(default=True, verbose_name='Показывать в каталоге'),
        ),
        migrations.AlterField(
            model_name='inventoryitem',
            name='price_tc',
            field=models.DecimalField(decimal_places=3, default=0, max_digits=12, verbose_name='Цена в TC'),
        ),
    ]
