from django.urls import path
from .community_views import community, community_action, direct_chat, group_chat, premium_developer_chat

urlpatterns = [
    path('community/', community, name='community'),
    path('community/<str:action>/<int:user_id>/', community_action, name='community_action'),
    path('messages/<int:user_id>/', direct_chat, name='direct_chat'),
    path('premium/chat/', premium_developer_chat, name='premium_chat'),
    path('community/chat/<slug:slug>/', group_chat, name='group_chat'),
]
