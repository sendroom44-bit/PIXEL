from django.urls import path

from . import control_views as views

urlpatterns = [
    path('', views.control_dashboard, name='pixel_control_home'),
    path('games/', views.control_games, name='pixel_control_games'),
    path('games/new/', views.control_game_edit, name='pixel_control_game_new'),
    path('games/<int:pk>/', views.control_game_edit, name='pixel_control_game_edit'),
    path('users/', views.control_users, name='pixel_control_users'),
    path('users/<int:user_id>/premium/', views.control_user_premium, name='pixel_control_user_premium'),
    path('premium-preview/on/', views.control_premium_preview, name='pixel_control_premium_preview'),
    path('premium-preview/off/', views.control_premium_preview_off, name='pixel_control_premium_preview_off'),
    path('messages/', views.control_messages, name='pixel_control_messages'),
    path('articles/', views.control_articles, name='pixel_control_articles'),
    path('articles/new/', views.control_article_edit, name='pixel_control_article_new'),
    path('articles/<int:pk>/', views.control_article_edit, name='pixel_control_article_edit'),
    path('settings/', views.control_settings, name='pixel_control_settings'),
    path('reports/', views.control_reports, name='pixel_control_reports'),
    path('logs/', views.control_logs, name='pixel_control_logs'),
]
