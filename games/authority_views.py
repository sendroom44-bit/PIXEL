from django.shortcuts import render, redirect

from .premium_access import has_premium_access


def _premium_authority_required(request):
    if not request.user.is_authenticated:
        return redirect('login')
    if not has_premium_access(request):
        return redirect('premium')
    return None


def authority_3d(request):
    """Premium-only page for the 2D story platformer."""
    denied = _premium_authority_required(request)
    if denied:
        return denied
    return render(request, 'games/authority_3d.html')


def authority_game(request):
    """Serve the actual game document only to active PIXEL PREMIUM members."""
    denied = _premium_authority_required(request)
    if denied:
        return denied
    return render(request, 'games/authority_2d.html')

 
def authority_game_two(request):
    """Serve the premium sequel to the 2D story platformer."""
    denied = _premium_authority_required(request)
    if denied:
        return denied
    return render(request, 'games/authority_2.html')
