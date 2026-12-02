from django.conf import settings
from django.db import migrations, models
import django.db.models.deletion


class Migration(migrations.Migration):
    dependencies = [
        ('games', '0015_playerprofile_homepage_theme'),
        migrations.swappable_dependency(settings.AUTH_USER_MODEL),
    ]

    operations = [
        migrations.CreateModel(
            name='TankGarage',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('coins', models.PositiveIntegerField(default=120)),
                ('engine_level', models.PositiveSmallIntegerField(default=0)),
                ('armor_level', models.PositiveSmallIntegerField(default=0)),
                ('cannon_level', models.PositiveSmallIntegerField(default=0)),
                ('updated_at', models.DateTimeField(auto_now=True)),
                ('user', models.OneToOneField(on_delete=django.db.models.deletion.CASCADE, related_name='tank_garage', to=settings.AUTH_USER_MODEL)),
            ],
            options={
                'verbose_name': 'Танковый ангар',
                'verbose_name_plural': 'Танковые ангары',
            },
        ),
    ]
