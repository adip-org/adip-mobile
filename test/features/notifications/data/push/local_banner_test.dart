import 'package:adip_mobile/features/notifications/data/push/local_banner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the channel id matches the one the backend sends on', () {
    expect(expertRepliesChannelId, 'expert_replies');
  });

  test('the no-op banner accepts calls and has no launch payload', () async {
    const banner = NoopLocalBanner();
    await banner.initialize(
      channelName: 'Expert replies',
      channelDescription: 'd',
      onTap: (_) {},
    );
    await banner.show(id: 1, title: 't', body: 'b', payload: 'p');
    expect(await banner.launchPayload(), isNull);
  });
}
