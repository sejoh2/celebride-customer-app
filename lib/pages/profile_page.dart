import 'package:celeb_ride/components/my_button.dart';
import 'package:celeb_ride/components/profile_tile.dart';
import 'package:celeb_ride/helper/forgot_password.dart';
import 'package:celeb_ride/helper/image_uploader.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ProfilePage extends StatefulWidget {
  final ValueNotifier<String?>? profilePicNotifier;
  const ProfilePage({super.key, this.profilePicNotifier});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? selectedPayment;
  final resetpassController = TextEditingController();
  String? profileImageUrl;
  bool isUploading = false;

  final List<String> paymentOptions = ['M-Pesa', 'Airtel Money', 'Cash'];

  Future<void> _handleImageChange() async {
    setState(() => isUploading = true);
    final url = await ImageUploader.pickAndUploadImage(context);
    if (url != null) {
      setState(() {
        profileImageUrl = url;
        isUploading = false;
      });

      // Update notifier value
      if (widget.profilePicNotifier != null) {
        widget.profilePicNotifier!.value = url;
      }

      // Save to backend
      await ImageUploader.saveProfileImage(url);
    } else {
      setState(() => isUploading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    try {
      final url = await ImageUploader.fetchProfileImage();
      setState(() {
        if (url != null && url.isNotEmpty) {
          profileImageUrl = url; // ✅ Got image
        } else {
          profileImageUrl = ''; // ✅ No image → force person icon fallback
        }
      });

      // Update notifier value
      if (widget.profilePicNotifier != null) {
        widget.profilePicNotifier!.value = profileImageUrl;
      }
    } catch (e) {
      debugPrint('Error loading profile image: $e');
      setState(() {
        profileImageUrl = ''; // ✅ On error, also show icon
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? "No name set";
    final phone = user?.photoURL ?? "No phone set";

    return Scaffold(
      backgroundColor: Colors.grey.shade300,
      appBar: AppBar(
        title: Center(child: Text('Profile')),
        backgroundColor: Colors.grey.shade300,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Center(
                child: Column(
                  children: [
                    InkWell(
                      onTap: _handleImageChange,
                      child: Container(
                        height: 90,
                        width: 90,
                        decoration: const BoxDecoration(shape: BoxShape.circle),
                        clipBehavior: Clip.antiAlias,
                        child: isUploading
                            ? const Center(child: CircularProgressIndicator())
                            : profileImageUrl == null
                            // Step 1: Still fetching URL → shimmer
                            ? Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(color: Colors.grey),
                              )
                            : (profileImageUrl!.isNotEmpty
                                  // Step 2: Got URL → load from network
                                  ? Image.network(
                                      profileImageUrl!,
                                      fit: BoxFit.cover,
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                            if (loadingProgress == null)
                                              return child;
                                            return Shimmer.fromColors(
                                              baseColor: Colors.grey[300]!,
                                              highlightColor: Colors.grey[100]!,
                                              child: Container(
                                                color: Colors.grey,
                                              ),
                                            );
                                          },
                                      // Step 3: URL exists but image fails → person icon
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Container(
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade400,
                                              ),
                                              child: const Icon(
                                                Icons.person,
                                                size: 50,
                                                color: Colors.black,
                                              ),
                                            );
                                          },
                                    )
                                  // Step 4: URL fetched but empty → person icon
                                  : Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade400,
                                      ),
                                      child: const Icon(
                                        Icons.person,
                                        size: 50,
                                        color: Colors.black,
                                      ),
                                    )),
                      ),
                    ),

                    Text(displayName, style: TextStyle(fontSize: 24)),
                    Text(
                      phone.startsWith('0')
                          ? '+254 ${phone.substring(1)}'
                          : phone.startsWith('+')
                          ? phone
                          : '+254 $phone',
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              ProfileTile(
                icon: Icons.directions_car_outlined,
                title: 'My Rides',
              ),

              const SizedBox(height: 10),

              ProfileTile(
                icon: Icons.calendar_month,
                title: 'My Reservations',
                onTap: () {
                  Future.delayed(const Duration(milliseconds: 150), () {
                    Navigator.pushNamed(context, '/schedulehistory');
                  });
                },
              ),

              const SizedBox(height: 10),

              // ✅ Payment Methods with dropdown-on-click
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final double menuWidth = 100; // width of popup menu
                    final double tileWidth = constraints.maxWidth;

                    return PopupMenuButton<String>(
                      onSelected: (value) {
                        setState(() {
                          selectedPayment = value;
                        });
                      },
                      itemBuilder: (context) => paymentOptions.map((method) {
                        return PopupMenuItem<String>(
                          value: method,
                          child: Text(method),
                        );
                      }).toList(),

                      // ✅ Use calculated offset to align menu to the right edge
                      offset: Offset(tileWidth - menuWidth, 0),

                      color: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      position: PopupMenuPosition.under,

                      child: ProfileTile(
                        icon: Icons.payment,
                        title: selectedPayment ?? 'Payment Methods',
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              ProfileTile(
                icon: Icons.lock_outlined,
                title: 'Change Password',
                onTap: () {
                  final user = FirebaseAuth.instance.currentUser;
                  final email = user?.email;

                  if (email != null) {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text('Reset Password'),
                        content: Text(
                          'We will send a password reset link to:\n$email',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              sendPasswordResetEmail(context, email);
                            },
                            child: Text('Send'),
                          ),
                        ],
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("No user email found.")),
                    );
                  }
                },
              ),

              const SizedBox(height: 10),

              const ProfileTile(
                icon: Icons.help_outlined,
                title: 'Help & Support',
              ),

              const SizedBox(height: 10),

              const ProfileTile(
                icon: Icons.info_outline,
                title: 'About Celebride',
              ),

              const SizedBox(height: 20),

              MyButton(
                text: 'Log Out',
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, '/SigninPage');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
