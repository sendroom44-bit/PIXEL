from django.shortcuts import render


def authority_3d(request):
    """Public page for the first story game."""
    return render(request, 'games/authority_3d.html')


def authority_game(request):
    """Public playable document for the first story game."""
    return render(request, 'games/authority_2d.html')


def authority_game_two(request):
    """Public playable document for the second story game."""
    return render(request, 'games/authority_2.html')


def authority_game_three(request):
    """Web wrapper for the third free Godot story part."""
    return render(request, 'games/authority_3.html')
