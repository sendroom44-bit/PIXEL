from django.urls import path, include

urlpatterns = [
    # The custom article form uses django-ckeditor's upload widget. Its
    # renderer reverses the ckeditor_upload URL even on the initial GET.
    path('ckeditor/', include('ckeditor_uploader.urls')),
    path('control-room/', include('games.control_urls')),
    path('', include('games.urls')),
    path('', include('games.extra_urls')),
    path('', include('games.community_urls')),
]
