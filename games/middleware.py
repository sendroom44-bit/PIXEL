import time
from django.conf import settings
from django.core.mail import send_mail
from django.shortcuts import redirect
from django.utils.crypto import salted_hmac
from .models import Game


ADMIN_PREFIX = '/control-room/'
VERIFY_PATH = '/control-room/confirm/'


def _otp_digest(code):
    return salted_hmac('pixel-admin-email-otp', code, secret=settings.SECRET_KEY).hexdigest()


def issue_admin_code(request):
    now = int(time.time())
    if request.session.get('pixel_otp_sent_at', 0) > now - 60:
        return
    if not settings.DEBUG and not settings.EMAIL_HOST:
        request.session['pixel_otp_error'] = 'Почтовая отправка не настроена. Администратор должен добавить SMTP-переменные в Render.'
        return
    import secrets
    code = ''.join(str(secrets.randbelow(10)) for _ in range(6))
    send_mail(
        'Код входа в PIXEL CONTROL',
        'Код подтверждения: %s\\nОн действует 5 минут. Никому не сообщайте этот код.' % code,
        settings.DEFAULT_FROM_EMAIL,
        [settings.PIXEL_ADMIN_EMAIL],
        fail_silently=False,
    )
    request.session['pixel_otp_hash'] = _otp_digest(code)
    request.session['pixel_otp_expires'] = now + 300
    request.session['pixel_otp_sent_at'] = now
    request.session['pixel_otp_attempts'] = 0
    request.session.pop('pixel_otp_error', None)


class AdminSecondFactorMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        # Email OTP is opt-in. SMTP is not reliably reachable from every Render
        # instance; attempting delivery during an admin page request can stall
        # the worker and turn ordinary admin navigation into HTTP 500 errors.
        if not getattr(settings, 'PIXEL_ADMIN_OTP_ENABLED', False):
            return self.get_response(request)

        path = request.path
        if path.startswith(ADMIN_PREFIX) and path != VERIFY_PATH and not path.startswith('/control-room/logout/'):
            user = getattr(request, 'user', None)
            if user and user.is_authenticated and user.is_staff:
                verified_at = request.session.get('pixel_admin_verified_at')
                now = int(time.time())
                if verified_at and now - int(verified_at) <= 1800:
                    pass
                else:
                    request.session.pop('pixel_admin_verified_at', None)
                    if not request.session.get('pixel_otp_hash') or now > request.session.get('pixel_otp_expires', 0):
                        try:
                            issue_admin_code(request)
                        except Exception:
                            request.session['pixel_otp_error'] = 'Не удалось отправить письмо. Вход продолжен по паролю администратора.'
                    if not request.session.get('pixel_otp_hash'):
                        request.session['pixel_admin_verified_at'] = now
                        request.session['pixel_admin_email_fallback'] = True
                        return redirect('/control-room/')
                    return redirect('pixel_admin_otp')
        return self.get_response(request)


class GameAccessMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        # Never apply game routing checks or public-page heartbeat injection
        # to Django admin pages. The control panel should receive Django's
        # response unchanged.
        if request.path.startswith(ADMIN_PREFIX):
            return self.get_response(request)

        if request.method == 'GET' and not request.path.startswith(('/admin/', '/articles/')):
            segment = request.path.strip('/').split('/')[0]
            if segment:
                game = Game.objects.filter(slug=segment).only('is_enabled').first()
                if game and not game.is_enabled:
                    from django.http import HttpResponse
                    return HttpResponse('Эта игра временно отключена администрацией PIXEL.', status=403)
        response = self.get_response(request)
        if response.status_code == 200 and not getattr(response, 'streaming', False):
            content_type = response.get('Content-Type', '')
            if 'text/html' in content_type:
                try:
                    content = response.content
                    heartbeat = b"""<script>(function(){function ping(){fetch('/api/presence/').then(function(r){return r.json()}).then(function(d){['onlineCount','tankOnlineCount'].forEach(function(id){var e=document.getElementById(id);if(e)e.textContent=d.online})}).catch(function(){})}ping();setInterval(ping,30000)})();</script>"""
                    if b'</body>' in content:
                        response.content = content.replace(b'</body>', heartbeat + b'</body>', 1)
                except Exception:
                    pass
        return response
