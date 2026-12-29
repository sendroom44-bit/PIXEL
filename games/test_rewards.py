import json
from decimal import Decimal

from django.contrib.auth.models import User
from django.test import TestCase
from django.urls import reverse
from django.utils import timezone

from .models import (
    Achievement, DailyQuest, DailyQuestProgress, InventoryItem, PlayerAchievement,
    PlayerInventory, PlayerProfile, PollOption, PollVote, SitePoll, TankGarage,
    WalletTransaction,
)


class PixelWalletTests(TestCase):
    def setUp(self):
        self.sender = User.objects.create_user(username='wallet_sender', password='test-password-123')
        self.receiver = User.objects.create_user(username='wallet_receiver', password='test-password-123')
        self.sender_profile = PlayerProfile.objects.create(
            user=self.sender, google_sub='wallet-sender-sub', nickname='Sender',
            pc_balance=Decimal('10.000'),
        )
        self.receiver_profile = PlayerProfile.objects.create(
            user=self.receiver, google_sub='wallet-receiver-sub', nickname='Receiver',
            pc_balance=Decimal('0.000'),
        )
        self.sender_garage = TankGarage.objects.create(user=self.sender, coins=Decimal('200.000'))
        self.receiver_garage = TankGarage.objects.create(user=self.receiver, coins=Decimal('0.000'))
        self.client.force_login(self.sender)
        self.url = reverse('rewards_api')

    def post_json(self, payload):
        return self.client.post(self.url, data=json.dumps(payload), content_type='application/json')

    def test_exchange_tc_to_pc_uses_rate_and_fee(self):
        response = self.post_json({
            'action': 'exchange', 'currency': 'TC', 'amount': '100.000',
            'request_id': 'exchange-tc-test-001',
        })
        self.assertEqual(response.status_code, 200)
        self.sender_profile.refresh_from_db()
        self.sender_garage.refresh_from_db()
        self.assertEqual(self.sender_profile.pc_balance, Decimal('10.995'))
        self.assertEqual(self.sender_garage.coins, Decimal('100.000'))
        tx = WalletTransaction.objects.get(idempotency_key='exchange-tc-test-001')
        self.assertEqual(tx.fee, Decimal('0.005'))
        self.assertEqual(tx.net_amount, Decimal('0.995'))

    def test_exchange_pc_to_tc_uses_rate_and_fee(self):
        response = self.post_json({
            'action': 'exchange', 'currency': 'PC', 'amount': '1.000',
            'request_id': 'exchange-pc-test-001',
        })
        self.assertEqual(response.status_code, 200)
        self.sender_profile.refresh_from_db()
        self.sender_garage.refresh_from_db()
        self.assertEqual(self.sender_profile.pc_balance, Decimal('9.000'))
        self.assertEqual(self.sender_garage.coins, Decimal('299.500'))

    def test_transfer_credits_recipient_net_of_fee(self):
        response = self.post_json({
            'action': 'transfer', 'currency': 'PC', 'amount': '1.000',
            'nickname': 'Receiver', 'request_id': 'transfer-test-001',
        })
        self.assertEqual(response.status_code, 200)
        self.sender_profile.refresh_from_db()
        self.receiver_profile.refresh_from_db()
        self.assertEqual(self.sender_profile.pc_balance, Decimal('9.000'))
        self.assertEqual(self.receiver_profile.pc_balance, Decimal('0.995'))
        tx = WalletTransaction.objects.get(idempotency_key='transfer-test-001')
        self.assertEqual(tx.fee, Decimal('0.005'))
        self.assertEqual(tx.net_amount, Decimal('0.995'))

    def test_duplicate_request_id_does_not_repeat_exchange(self):
        payload = {'action': 'exchange', 'currency': 'TC', 'amount': '100.000', 'request_id': 'repeat-test-001'}
        self.assertEqual(self.post_json(payload).status_code, 200)
        self.assertEqual(self.post_json(payload).status_code, 200)
        self.sender_profile.refresh_from_db()
        self.sender_garage.refresh_from_db()
        self.assertEqual(self.sender_profile.pc_balance, Decimal('10.995'))
        self.assertEqual(self.sender_garage.coins, Decimal('100.000'))
        self.assertEqual(WalletTransaction.objects.filter(idempotency_key='repeat-test-001').count(), 1)


class PixelRewardsTests(TestCase):
    def setUp(self):
        self.user = User.objects.create_user(username='reward_tester', password='test-password-123')
        self.profile = PlayerProfile.objects.create(
            user=self.user, google_sub='reward-tester-sub', nickname='RewardTester',
            pc_balance=Decimal('50.000'),
        )
        self.garage = TankGarage.objects.create(user=self.user, coins=Decimal('500.000'))
        self.client.force_login(self.user)
        self.url = reverse('rewards_api')

    def post_json(self, payload):
        return self.client.post(self.url, data=json.dumps(payload), content_type='application/json')

    def test_tank_skin_purchase_uses_tc(self):
        skin = InventoryItem.objects.create(
            title='Test skin', slug='test-skin-tc', item_type='tank_skin',
            price_tc=Decimal('120.000'), price_pc=Decimal('0.000'),
        )
        response = self.post_json({'action': 'buy', 'item_id': skin.pk, 'request_id': 'buy-skin-001'})
        self.assertEqual(response.status_code, 200)
        self.garage.refresh_from_db()
        self.assertEqual(self.garage.coins, Decimal('380.000'))
        self.assertTrue(PlayerInventory.objects.filter(user=self.user, item=skin).exists())

    def test_profile_cosmetic_purchase_uses_pc(self):
        item = InventoryItem.objects.create(
            title='Test frame', slug='test-frame-pc', item_type='profile_frame',
            price_pc=Decimal('25.000'), price_tc=Decimal('0.000'),
        )
        response = self.post_json({'action': 'buy', 'item_id': item.pk, 'request_id': 'buy-frame-001'})
        self.assertEqual(response.status_code, 200)
        self.profile.refresh_from_db()
        self.assertEqual(self.profile.pc_balance, Decimal('25.000'))
        self.assertTrue(PlayerInventory.objects.filter(user=self.user, item=item).exists())

    def test_completed_daily_quest_can_be_claimed_only_once(self):
        quest = DailyQuest.objects.create(
            title='Test daily', quest_type='login', goal=1,
            reward_currency='PC', reward_amount=Decimal('5.000'),
        )
        progress = DailyQuestProgress.objects.create(
            user=self.user, quest=quest, day=timezone.localdate(),
            progress=1, completed=True,
        )
        first = self.post_json({'action': 'claim', 'progress_id': progress.pk, 'request_id': 'claim-test-001'})
        second = self.post_json({'action': 'claim', 'progress_id': progress.pk, 'request_id': 'claim-test-002'})
        self.assertEqual(first.status_code, 200)
        self.assertEqual(second.status_code, 400)
        self.profile.refresh_from_db()
        self.assertEqual(self.profile.pc_balance, Decimal('55.000'))

    def test_rewards_page_renders_with_seeded_content(self):
        response = self.client.get(reverse('rewards_home'))
        self.assertEqual(response.status_code, 200)
        self.assertContains(response, 'PIXEL REWARDS')
        self.assertContains(response, 'Ежедневные задания')

    def test_poll_vote_is_unique_per_player(self):
        poll = SitePoll.objects.create(question='Test poll')
        option = PollOption.objects.create(poll=poll, title='Option A')
        first = self.client.post(
            reverse('poll_vote', args=[poll.pk]),
            data=json.dumps({'option_id': option.pk}), content_type='application/json',
        )
        second = self.client.post(
            reverse('poll_vote', args=[poll.pk]),
            data=json.dumps({'option_id': option.pk}), content_type='application/json',
        )
        self.assertEqual(first.status_code, 200)
        self.assertEqual(second.status_code, 400)
        self.assertEqual(PollVote.objects.filter(poll=poll, user=self.user).count(), 1)
