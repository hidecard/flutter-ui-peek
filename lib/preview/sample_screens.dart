import 'package:flutter/material.dart';

/// Sample screens with fake data only. In a real project these are the
/// app's own screens, registered manually with sample data.
class SampleHomeScreen extends StatelessWidget {
  const SampleHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('ဆန် ၁ အိတ်', '85,000 Ks', Icons.rice_bowl_outlined),
      ('ဆီ ၁ ပုံး', '62,000 Ks', Icons.local_drink_outlined),
      ('သကြား ၁၀ ပိဿာ', '48,000 Ks', Icons.cake_outlined),
      ('လက်ဖက် ၁ ထုပ်', '3,500 Ks', Icons.emoji_food_beverage_outlined),
      ('ကော်ဖီ ၁ ထုပ်', '12,000 Ks', Icons.coffee_outlined),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Mm Shop — ပင်မ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ဒီနေ့ ရောင်းအား'),
                  const SizedBox(height: 8),
                  Text(
                    '245,000 Ks',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const Text('အကြွေးကျန် ၃ ယောက်'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final item in items)
            ListTile(
              leading: Icon(item.$3),
              title: Text(item.$1),
              trailing: Text(item.$2),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'ပင်မ'),
          NavigationDestination(
              icon: Icon(Icons.point_of_sale_outlined), label: 'ရောင်းရန်'),
          NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined), label: 'ပစ္စည်း'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined), label: 'ဆက်တင်'),
        ],
      ),
    );
  }
}

class SampleEmptyScreen extends StatelessWidget {
  const SampleEmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('အကြွေးစာအုပ်')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_outlined, size: 56),
            SizedBox(height: 12),
            Text('အကြွေး မရှိသေးပါ'),
            Text('အသစ်ထည့်ရန် အောက်ခလုတ်ကို နှိပ်ပါ'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}

class SampleSettingsScreen extends StatelessWidget {
  const SampleSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ဆက်တင်')),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.store_outlined),
            title: Text('ဆိုင်နာမည်'),
            subtitle: Text('အောင်မြင် ကုန်စုံဆိုင်'),
          ),
          ListTile(
            leading: Icon(Icons.print_outlined),
            title: Text('Receipt printer'),
            subtitle: Text('MP211 — ချိတ်ထားသည်'),
          ),
          ListTile(
            leading: Icon(Icons.language_outlined),
            title: Text('ဘာသာစကား'),
            subtitle: Text('မြန်မာ'),
          ),
          SwitchListTile(
            value: true,
            onChanged: null,
            title: Text('Dark mode'),
          ),
        ],
      ),
    );
  }
}

/// Same screen, other sample-data states. Register each state as its
/// own entry so empty / loading / error / success are one tap apart.
class SampleLoadingScreen extends StatelessWidget {
  const SampleLoadingScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mm Shop — ပင်မ')),
        body: const Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('ဒေတာ ဖတ်နေသည်…'),
          ]),
        ),
      );
}

class SampleErrorScreen extends StatelessWidget {
  const SampleErrorScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mm Shop — ပင်မ')),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_outlined, size: 56),
            const SizedBox(height: 12),
            const Text('ဒေတာ ဖတ်လို့ မရပါ'),
            const Text('အင်တာနက် ချိတ်ဆက်မှု စစ်ပါ'),
            const SizedBox(height: 16),
            FilledButton(onPressed: () {}, child: const Text('ထပ်ကြိုးစားရန်')),
          ]),
        ),
      );
}

class SampleSuccessScreen extends StatelessWidget {
  const SampleSuccessScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('အောင်မြင်ပါသည်')),
        body: const Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.check_circle_outline, size: 64),
            SizedBox(height: 12),
            Text('ရောင်းချမှု သိမ်းဆည်းပြီးပါပြီ'),
            Text('245,000 Ks'),
          ]),
        ),
      );
}
