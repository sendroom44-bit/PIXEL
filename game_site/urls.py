from django.urls import path, include
from django.contrib import admin

urlpatterns = [
    # The custom article form uses django-ckeditor's upload widget.
    path('ckeditor/', include('ckeditor_uploader.urls')),
    path('control-room/', include('games.control_urls')),
    path('admin/', admin.site.urls),
    # The literary portal is the new PIXEL homepage. Games remain available at /games/.
    path('', include('books.urls')),
    path('', include('games.urls')),
    path('', include('games.extra_urls')),
    path('', include('games.community_urls')),
    path('', include('games.rewards_urls')),
]
