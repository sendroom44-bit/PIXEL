from django.db import migrations, models

class Migration(migrations.Migration):
    dependencies = [
        ('games', '0010_pixel_community'),
        ('games', '0006_game_admin_controls'),
    ]
    operations = [
        migrations.AddField(model_name='playerprofile', name='is_premium',
            field=models.BooleanField(default=False, verbose_name='PIXEL PREMIUM')),
        migrations.AddField(model_name='playerprofile', name='premium_until',
            field=models.DateTimeField(blank=True, null=True, verbose_name='Premium действует до (пусто = бессрочно)')),
    ]
