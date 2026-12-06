from django.urls import path
from . import views

urlpatterns = [
    path('', views.library_home, name='home'),
    path('books/<slug:slug>/', views.book_detail, name='book_detail'),
    path('books/<slug:slug>/read/<slug:chapter_slug>/', views.read_chapter, name='read_chapter'),
    path('books/<slug:slug>/read/<slug:chapter_slug>/progress/', views.save_progress, name='save_progress'),
    path('books/<slug:slug>/favorite/', views.toggle_favorite, name='toggle_favorite'),
    path('books/<slug:slug>/rate/', views.rate_book, name='rate_book'),
    path('books/<slug:slug>/comment/', views.add_comment, name='add_comment'),
    path('my-library/', views.my_library, name='my_library'),
]
