# Merge the independent 0008 migrations for site presence and fishing saves.
from django.db import migrations


class Migration(migrations.Migration):
    dependencies = [
        ('games', '0008_sitepresence'),
        ('games', '0008_chernobylfishing_save'),
    ]

    operations = []
