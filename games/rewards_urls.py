from django.urls import path
from .rewards_views import rewards_home, rewards_api, poll_vote, rewards_admin

urlpatterns = [
    path('rewards/', rewards_home, name='rewards_home'),
    path('rewards/api/', rewards_api, name='rewards_api'),
    path('rewards/polls/<int:poll_id>/vote/', poll_vote, name='poll_vote'),
    path('control-room/rewards/', rewards_admin, name='rewards_admin'),
]
