from django.shortcuts import render


def garden_defense(request):
    """Original lane-based garden defense game for PIXEL."""
    return render(request, 'games/pvz.html')
