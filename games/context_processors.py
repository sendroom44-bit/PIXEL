import logging

from .models import SiteSettings


logger = logging.getLogger(__name__)


def site_settings(request):
    # This context processor runs while rendering both public pages and the
    # Django admin. A temporary database/schema problem must not take down the
    # entire control panel just because the optional appearance setting cannot
    # be loaded.
    try:
        settings_obj = SiteSettings.objects.first()
    except Exception:
        logger.exception("Could not load PIXEL SiteSettings context")
        settings_obj = None

    return {
        'site_settings': settings_obj,
        'christmas_mode': settings_obj.christmas_mode if settings_obj else False,
    }
