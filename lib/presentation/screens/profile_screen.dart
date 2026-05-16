import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'dart:io';

import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../../domain/entities/property.dart';
import '../widgets/property_card.dart';
import 'booking_screen.dart';

// MOCK agent profiles
final profileRoleProvider = StateProvider<String>((ref) => 'Agent');
final profileAvatarProvider = StateProvider<String>((ref) => 'https://i.pravatar.cc/150?u=123');
final profileNameProvider = StateProvider<String>((ref) => 'William Smith');
final profileEmailProvider = StateProvider<String>((ref) => 'william.smith@nestiq.com');

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _updateAvatar() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
       try {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Uploading avatar...')));
          final cloudinary = CloudinaryPublic('demo_cloud', 'demo_preset', cache: false);
          final res = await cloudinary.uploadFile(CloudinaryFile.fromFile(file.path, folder: 'avatars'));
          ref.read(profileAvatarProvider.notifier).state = res.secureUrl;
       } catch (e) {
          ref.read(profileAvatarProvider.notifier).state = file.path; // Fallback mapping internally
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(profileRoleProvider);
    final avatar = ref.watch(profileAvatarProvider);
    final name = ref.watch(profileNameProvider);
    final email = ref.watch(profileEmailProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
           IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
        ]
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          // Avatar Editor
          GestureDetector(
             onTap: _updateAvatar,
             child: Stack(
               alignment: Alignment.bottomRight,
               children: [
                  CircleAvatar(
                     radius: 50,
                     backgroundColor: Colors.grey.shade200,
                     backgroundImage: avatar.startsWith('http') ? NetworkImage(avatar) : FileImage(File(avatar)) as ImageProvider,
                  ),
                  Container(
                     padding: const EdgeInsets.all(6),
                     decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
                     child: Icon(Icons.camera_alt, color: Theme.of(context).colorScheme.primary, size: 18),
                  )
               ],
             ),
          ),
          const SizedBox(height: 12),
          Text(name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          Text(email, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 4),
          const Text('Joined Jan 2024 • +1 234 567 8900', style: TextStyle(color: Colors.grey, fontSize: 13)),
          
          const SizedBox(height: 24),
          TabBar(
            controller: _tabController,
            labelColor: Theme.of(context).colorScheme.primary,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            unselectedLabelColor: Colors.grey,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: const [
              Tab(text: 'Settings'),
              Tab(text: 'My Visits'),
              Tab(text: 'My Listings'),
            ],
          ),
          
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                 _buildSettingsTab(ref),
                 const BookingScreen(),
                 _buildMyListingsTab(),
              ]
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSettingsTab(WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark || (themeMode == ThemeMode.system && MediaQuery.of(context).platformBrightness == Brightness.dark);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Preferences', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 8),
        SwitchListTile(
          title: const Text('Push Notifications'),
          secondary: const Icon(Icons.notifications_active_outlined),
          value: true,
          onChanged: (v) {},
        ),
        SwitchListTile(
          title: const Text('Dark Mode'),
          secondary: const Icon(Icons.dark_mode_outlined),
          value: isDark,
          onChanged: (v) {
             ref.read(themeModeProvider.notifier).setTheme(v ? ThemeMode.dark : ThemeMode.light);
          },
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: const Text('Language'),
          trailing: const Text('English (US)'),
          onTap: () {},
        ),
        
        const SizedBox(height: 24),
        const Text('Account Security', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Change Password'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
        const Divider(height: 32),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          onTap: () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Logout Confirm'),
                content: const Text('Are you sure you want to log out from NestIQ?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () { 
                       Navigator.pop(ctx);
                       ref.read(authStateProvider.notifier).state = false;
                       // Ensure context clears cleanly toward unauthenticated zones
                    }, 
                    child: const Text('Logout')
                  ),
                ],
              )
            );
          },
        ),
      ],
    );
  }

  Widget _buildMyListingsTab() {
    final listings = Property.mocks.take(3).toList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: listings.length,
      itemBuilder: (context, index) {
        final p = listings[index];
        final status = index == 0 ? 'Active' : (index == 1 ? 'Pending' : 'Sold');
        final statusColor = index == 0 ? Colors.green : (index == 1 ? Colors.orange : Colors.red);
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                    Text('Listing #${p.id.toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                      child: Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
                    )
                 ]
               ),
               const SizedBox(height: 12),
               PropertyCard(
                 property: p,
                 width: double.infinity,
                 onTap: () => context.push('/property/${p.id}'),
               )
            ]
          )
        );
      }
    );
  }
}
