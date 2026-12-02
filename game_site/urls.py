from django.urls import path, include

urlpatterns = [
    path('control-room/', include('games.control_urls')),
    path('', include('games.urls')),
    path('', include('games.extra_urls')),
    path('', include('games.community_urls')),
]
