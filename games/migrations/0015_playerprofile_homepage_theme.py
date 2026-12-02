from django.db import migrations, models


class Migration(migrations.Migration):
    dependencies = [
        ('games', '0014_control_audit_log'),
    ]

    operations = [
        migrations.AddField(
            model_name='playerprofile',
            name='homepage_theme',
            field=models.CharField(
                choices=[
                    ('classic', 'Классическая'),
                    ('midnight', 'Полночь'),
                    ('ocean', 'Океан'),
                    ('forest', 'Лес'),
                    ('sunset', 'Закат'),
                ],
                default='classic',
                max_length=20,
                verbose_name='Тема главной страницы',
            ),
        ),
    ]
