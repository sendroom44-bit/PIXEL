from django.shortcuts import render


def authority_3d(request):
    """Public early-access page for the in-development 3D story game."""
    return render(request, 'games/authority_3d.html')
