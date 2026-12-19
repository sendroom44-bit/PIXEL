from django.db import migrations


def remove_mystical_label(apps, schema_editor):
    Book = apps.get_model('books', 'Book')
    Book.objects.filter(slug='sekretar').update(
        subtitle='Криминальная драма 1990-х',
        description=(
            'Криминальная драма о Всеволожске и Санкт-Петербурге 1990-х годов. '
            'История Игоря Пофиченова, который возвращается домой и пытается '
            'разобраться в семейной тайне, чужом завещании и людях, скрывающих правду.'
        ),
    )


class Migration(migrations.Migration):
    dependencies = [('books', '0003_add_last_visitor')]
    operations = [migrations.RunPython(remove_mystical_label, migrations.RunPython.noop)]
