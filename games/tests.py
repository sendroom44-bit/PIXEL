import json

from django.contrib.auth.models import User
from django.test import TestCase
from django.urls import reverse

from .models import PlayerGameSave


class PlayerGameSaveApiTests(TestCase):
    def setUp(self):
        self.user = User.objects.create_user(username='save_tester', password='test-password-123')
        self.url = reverse('game_save_api', kwargs={'game_slug': 'crime-story'})

    def test_guest_can_check_but_not_write_cloud_save(self):
        response = self.client.get(self.url)
        self.assertEqual(response.status_code, 200)
        self.assertFalse(response.json()['authenticated'])

        response = self.client.post(
            self.url,
            data=json.dumps({'state': {'chapter': 2}}),
            content_type='application/json',
        )
        self.assertEqual(response.status_code, 401)
        self.assertEqual(PlayerGameSave.objects.count(), 0)

    def test_authenticated_player_can_create_and_load_save(self):
        self.client.force_login(self.user)
        payload = {'state': {'chapter': 3, 'clues': ['note', 'photo']}}

        response = self.client.post(self.url, data=json.dumps(payload), content_type='application/json')
        self.assertEqual(response.status_code, 200)
        self.assertTrue(response.json()['ok'])

        loaded = self.client.get(self.url)
        self.assertTrue(loaded.json()['authenticated'])
        self.assertEqual(loaded.json()['save'], payload['state'])
        self.assertEqual(PlayerGameSave.objects.filter(user=self.user).count(), 1)

    def test_save_slots_are_isolated_between_users(self):
        self.client.force_login(self.user)
        self.client.post(self.url, data=json.dumps({'state': {'chapter': 1}}), content_type='application/json')

        other = User.objects.create_user(username='other_save_tester', password='test-password-123')
        self.client.force_login(other)
        loaded = self.client.get(self.url)
        self.assertIsNone(loaded.json()['save'])

    def test_rejects_invalid_or_oversized_payload(self):
        self.client.force_login(self.user)
        invalid = self.client.post(self.url, data='[]', content_type='application/json')
        self.assertEqual(invalid.status_code, 400)

        oversized = self.client.post(
            self.url,
            data=json.dumps({'state': {'blob': 'x' * 151000}}),
            content_type='application/json',
        )
        self.assertEqual(oversized.status_code, 413)
