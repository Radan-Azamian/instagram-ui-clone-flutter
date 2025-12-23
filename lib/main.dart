import 'package:flutter/material.dart';
import 'models/story.dart';
import 'models/user.dart';
import 'models/post.dart';
import 'models/message.dart';
import 'repositories/story_repository.dart';
import 'repositories/post_repository.dart';
import 'repositories/user_repository.dart';
import 'repositories/message_repository.dart';
import 'registeredUsers.dart';

const instagramBlue = Color(0xFF0095F6);

final StoryRepository _storyRepository = StoryRepository();
final PostRepository _postRepository = PostRepository();
final UserRepository _userRepository = UserRepository();
final MessageRepository _messageRepository = MessageRepository();
void main() {
  registeredUsers.addAll(_userRepository.getUsers());
  runApp(
    MaterialApp(
      routes: {
        '/': (_) => const LoginScreen(),
        '/home': (_) => const HomePage(),
        '/profile': (_) => ProfilePage(),
      },
      initialRoute: '/',
    ),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isPasswordVisible = false;
  bool rememberMe = false;
  bool loginEnabled = false;
  void _updateButtonState() {
    setState(() {
      loginEnabled =
          usernameController.text.trim().isNotEmpty &&
          passwordController.text.trim().isNotEmpty;
    });
  }

  void _login() {
    final usernameInput = usernameController.text.trim();
    final passwordInput = passwordController.text.trim();

    if (registeredUsers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("no users registered, please register.")),
      );
      return;
    }
    User? matchedUser;

    for (final user in registeredUsers) {
      if (user.username == usernameInput && user.password == passwordInput) {
        matchedUser = user;
        break;
      }
    }

    if (matchedUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Wrong username or password")),
      );
      return;
    }
    currentLoggedInUser = matchedUser;
    Navigator.pushReplacementNamed(context, '/home');
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 14, color: Colors.black),
      filled: true,
      fillColor: const Color(0xFFFFFFFF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDBDBDB), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDBDBDB), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black87, width: 1.2),
      ),
    );
  }

  ButtonStyle get _primaryButtonStyle {
    return ButtonStyle(
      minimumSize: WidgetStateProperty.all(const Size.fromHeight(48)),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return const Color(0xFFB2DFFC);
        }
        return instagramBlue;
      }),
      foregroundColor: WidgetStateProperty.all(Colors.white),
      textStyle: WidgetStateProperty.all(
        const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
      elevation: WidgetStateProperty.all(0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              Image.asset(
                'assets/icons/colorlogo.png',
                height: 80,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),

              Image.asset(
                'assets/icons/logo.png',
                height: 80,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 40),

              TextField(
                controller: usernameController,
                decoration: _inputDecoration("Username or Email"),
                onChanged: (_) => _updateButtonState(),
              ),

              const SizedBox(height: 14),

              TextField(
                controller: passwordController,
                obscureText: !isPasswordVisible,
                decoration: _inputDecoration("Password").copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: Colors.black54,
                    ),
                    onPressed: () {
                      setState(() {
                        isPasswordVisible = !isPasswordVisible;
                      });
                    },
                  ),
                ),
                onChanged: (_) => _updateButtonState(),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Checkbox(
                    value: rememberMe,
                    activeColor: instagramBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (val) {
                      setState(() => rememberMe = val!);
                    },
                  ),
                  const Text("Remember Me", style: TextStyle(fontSize: 14)),
                ],
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: _primaryButtonStyle,
                  onPressed: loginEnabled ? _login : null,
                  child: const Text("Login"),
                ),
              ),

              const SizedBox(height: 16),

              TextButton(
                style: TextButton.styleFrom(foregroundColor: instagramBlue),
                onPressed: () {},
                child: const Text(
                  "Forgot Password?",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),

              const SizedBox(height: 24),

              Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Row(
                  children: const [
                    Expanded(
                      child: Divider(color: Color(0xFFDBDBDB), thickness: 1),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        "OR",
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ),
                    Expanded(
                      child: Divider(color: Color(0xFFDBDBDB), thickness: 1),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Don't have an account? ",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => RegistrationScreen()),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      "Register",
                      style: TextStyle(
                        color: instagramBlue,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isPasswordVisible = false;
  bool agreeToTerms = false;
  bool receiveNotifications = false;
  String selectedCountry = '';
  String selectedGender = '';
  final emailRegex = RegExp(r'^[\w.+-]+@[\w.-]+\.[a-zA-Z]{2,}$');

  bool _isEmailValid(String email) {
    return emailRegex.hasMatch(email);
  }

  bool _isPassValid(String pass) {
    if (pass.length < 6) return false;
    if (!pass.contains(RegExp(r'[A-Z]'))) return false;
    if (!pass.contains(RegExp(r'[a-z]'))) return false;
    if (!pass.contains(RegExp(r'[0-9]'))) return false;
    return true;
  }

  bool get isFormValid {
    return fullNameController.text.trim().isNotEmpty &&
        usernameController.text.trim().isNotEmpty &&
        emailController.text.trim().isNotEmpty &&
        _isEmailValid(emailController.text.trim()) &&
        selectedCountry.isNotEmpty &&
        selectedGender.isNotEmpty &&
        _isPassValid(passwordController.text) &&
        agreeToTerms;
  }

  void _register() {
    if (!isFormValid) return;
    final newUser = User(
      userId: registeredUsers.length + 1,
      name: fullNameController.text.trim(),
      username: usernameController.text.trim(),
      avatar: "https://picsum.photos/200",
      bio: "",
      password: passwordController.text.trim(),
      gender: selectedGender,
      country: selectedCountry,
    );
    registeredUsers.add(newUser);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Account created successfully!")),
    );
    Navigator.pop(context);
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 14, color: Colors.black54),
      filled: true,
      fillColor: const Color(0xFFF9F9F9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDBDBDB), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDBDBDB), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black87, width: 1.2),
      ),
    );
  }

  ButtonStyle get _primaryButtonStyle {
    return ButtonStyle(
      minimumSize: WidgetStateProperty.all(const Size.fromHeight(48)),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return const Color(0xFFB2DFFC);
        }
        return instagramBlue;
      }),
      foregroundColor: WidgetStateProperty.all(Colors.white),
      textStyle: WidgetStateProperty.all(
        const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
      elevation: WidgetStateProperty.all(0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: false,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: const Text(
          "Create Your Account",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 24,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: Column(
          children: [
            TextField(
              controller: fullNameController,
              decoration: _inputDecoration("Full Name"),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: usernameController,
              decoration: _inputDecoration("Username"),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: emailController,
              decoration: _inputDecoration("Email"),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: passwordController,
              obscureText: !isPasswordVisible,
              decoration: _inputDecoration("Password").copyWith(
                suffixIcon: IconButton(
                  icon: Icon(
                    isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                    color: Colors.black54,
                  ),
                  onPressed: () {
                    setState(() => isPasswordVisible = !isPasswordVisible);
                  },
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (!_isPassValid(passwordController.text) &&
                passwordController.text.isNotEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  "Password must be 6+ chars, include upper/lowercase, and a number.",
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              decoration: _inputDecoration("Country/Region"),
              initialValue: selectedCountry.isEmpty ? null : selectedCountry,
              items: const [
                DropdownMenuItem(value: "Bulgaria", child: Text("Bulgaria")),
                DropdownMenuItem(value: "Mongolia", child: Text("Mongolia")),
                DropdownMenuItem(value: "Djibouti", child: Text("Djibouti")),
                DropdownMenuItem(value: "Iran", child: Text("Iran")),
                DropdownMenuItem(value: "France", child: Text("France")),
              ],
              onChanged: (val) {
                setState(() => selectedCountry = val!);
              },
            ),

            const SizedBox(height: 18),
            const Text(
              "Gender",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio<String>(
                      value: "male",
                      groupValue: selectedGender,
                      activeColor: instagramBlue,
                      onChanged: (val) => setState(() => selectedGender = val!),
                    ),
                    const Text("Male"),
                  ],
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio<String>(
                      value: "female",
                      groupValue: selectedGender,
                      activeColor: instagramBlue,
                      onChanged: (val) => setState(() => selectedGender = val!),
                    ),
                    const Text("Female"),
                  ],
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio<String>(
                      value: "other",
                      groupValue: selectedGender,
                      activeColor: instagramBlue,
                      onChanged: (val) => setState(() => selectedGender = val!),
                    ),
                    const Text("Other"),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 14),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 13),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Receive Notifications",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Switch(
                    value: receiveNotifications,
                    activeThumbColor: Colors.white,
                    activeTrackColor: instagramBlue,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: Colors.grey.shade400,
                    onChanged: (val) {
                      setState(() => receiveNotifications = val);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Checkbox(
                  value: agreeToTerms,
                  activeColor: instagramBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  onChanged: (val) {
                    setState(() => agreeToTerms = val!);
                  },
                ),
                const Expanded(
                  child: Text(
                    "I agree to the Terms and Conditions.",
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: _primaryButtonStyle,
                onPressed: isFormValid ? _register : null,
                child: const Text("Register"),
              ),
            ),
            const SizedBox(height: 34),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Already have an account? ",
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    "Login",
                    style: TextStyle(
                      color: instagramBlue,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final User me = _userRepository.getMe();
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(height: 55),
          Container(
            padding: EdgeInsets.only(left: 12, bottom: 0, right: 15, top: 0),
            // jacob_w
            child: ChangeAcc(user: me),
          ),

          Container(
            // posts - followers - following
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            width: double.infinity,
            height: 96.9,
            child: PicAndStats(user: me),
          ),
          SizedBox(
            // bio
            height: 49,
            width: 343,
            child: Bio(user: me),
          ),
          SizedBox(height: 8),
          Container(
            // edit profile
            height: 29,
            width: 343,
            decoration: BoxDecoration(
              border: Border.all(color: Color.fromRGBO(60, 60, 67, 0.18)),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Text('edit profile')],
            ),
          ),
          SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(width: 32),
              newHighlights('New', 'assets/icons/plus.png'),
              SizedBox(width: 15),
              highlights('Friends', 'assets/Images/highlight1.png'),
              SizedBox(width: 15),
              highlights('Sport', 'assets/Images/highlight2.png'),
              SizedBox(width: 15),
              highlights('Design', 'assets/Images/highlight3.png'),
            ],
          ),
          SizedBox(height: 490),
          Container(
            padding: EdgeInsets.only(
              left: 18.21,
              bottom: 13.01,
              right: 18.21,
              top: 10.41,
            ),
            child: BottomNavProfile(),
          ),
        ],
      ),
    );
  }
}

class OtherProfilePage extends StatelessWidget {
  final User user;
  const OtherProfilePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Text(user.username, style: const TextStyle(color: Colors.black)),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: PicAndStats(user: user),
          ),
          SizedBox(height: 49, width: 343, child: Bio(user: user)),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class DMScreen extends StatelessWidget {
  const DMScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final me = _userRepository.getMe();
    final List<Message> messages = _messageRepository.getMessages();
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              me.username,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down,
              color: Colors.black,
              size: 20,
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.add, color: Colors.black, size: 24),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final message = messages[index];
          return DmListItem(message: message);
        },
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(bottom: 10),
        height: 56,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/icons/bcamera.png',
              width: 24,
              height: 22,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Text(
              'Camera',
              style: TextStyle(
                color: Colors.blue,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DmListItem extends StatelessWidget {
  final Message message;
  const DmListItem({super.key, required this.message});
  @override
  Widget build(BuildContext context) {
    final user = message.user;
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25.2,
              backgroundImage: NetworkImage(user.avatar),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.username,
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            Text(
              _formatRelativeTime(message.date),
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(width: 30),
            Image.asset(
              'assets/icons/camera.png',
              width: 24,
              height: 22,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}

String _formatRelativeTime(DateTime date) {
  final now = DateTime.now();
  final diff = now.difference(date);
  if (diff.inSeconds < 60) return 'now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  return '${diff.inDays}d';
}

class Bio extends StatelessWidget {
  final User user;
  const Bio({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          user.name,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        Row(
          children: [
            Text(
              'Digital goodies designer',
              style: TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 11,
                height: 1,
              ),
            ),
            SizedBox(width: 3),
            Text(
              '@${user.username}',
              style: TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 11,
                height: 1,
                color: Colors.blueAccent,
              ),
            ),
          ],
        ),
        Text(
          user.bio,
          style: TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 11,
            height: 1,
          ),
        ),
      ],
    );
  }
}

Widget highlights(String imageText, String imagePath) {
  return SizedBox(
    width: 64,
    height: 83,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            border: Border.all(color: Color.fromARGB(190, 190, 185, 185)),
            shape: BoxShape.circle,
          ),
          child: CircleAvatar(
            radius: 25,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 28,
              backgroundImage: AssetImage(imagePath),
            ),
          ),
        ),
        SizedBox(height: 5),
        Text(style: TextStyle(fontSize: 10), imageText),
      ],
    ),
  );
}

Widget newHighlights(String imageText, String imagePath) {
  return SizedBox(
    width: 64,
    height: 83,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            border: Border.all(color: Color.fromARGB(190, 190, 185, 185)),
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: EdgeInsets.all(2.5),
            child: CircleAvatar(
              radius: 25.2,
              backgroundColor: Colors.white,
              child: SizedBox(
                height: 18,
                width: 18,
                child: Image(image: AssetImage(imagePath)),
              ),
            ),
          ),
        ),
        SizedBox(height: 5),
        Text(style: TextStyle(fontSize: 10), imageText),
      ],
    ),
  );
}

class PicAndStats extends StatelessWidget {
  final User user;
  const PicAndStats({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final stories = _storyRepository.getStories();
    final story = stories.firstWhere(
      (s) => s.user.userId == user.userId,
      orElse: () => Story(user: user, seen: false),
    );
    final bool hasUnseenStory = story != null && story.seen == false;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: hasUnseenStory
                ? const LinearGradient(
                    colors: [
                      Colors.orangeAccent,
                      Colors.pinkAccent,
                      Colors.purpleAccent,
                    ],
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                  )
                : null,
            border: hasUnseenStory
                ? null
                : Border.all(color: Colors.grey, width: 3),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white,
              backgroundImage: NetworkImage(user.avatar),
            ),
          ),
        ),
        const SizedBox(width: 40),
        SizedBox(
          width: 205,
          height: 36,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(width: 5),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  statColumn(user.totalPosts.toString(), 'Posts'),
                  SizedBox(width: 30),
                  statColumn(user.totalFollowers.toString(), 'Followers'),
                  SizedBox(width: 30),
                  statColumn(user.totalFollowings.toString(), 'Following'),
                  /*Text(
                    '54',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      height: 1,
                    ),
                  ),
                  Text(
                    'Posts',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: 12,
                      height: 1,
                    ),
                  ),*/
                  /*],
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '834',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      height: 1,
                    ),
                  ),
                  Text(
                    'Followers',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: 12,
                      height: 1,
                    ),
                  ),
                ],
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '162',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      height: 1,
                    ),
                  ),
                  Text(
                    'Following',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: 12,
                      height: 1,
                    ),
                  ),
                ],
              ),*/
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Widget statColumn(String value, String label) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        value,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          height: 1,
        ),
      ),
      Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 12,
          height: 1,
        ),
      ),
    ],
  );
}

class ChangeAcc extends StatelessWidget {
  final User user;
  const ChangeAcc({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(width: 25),
        Row(
          children: [
            SizedBox(
              width: 8.75,
              height: 11.75,
              child: Image.asset('assets/icons/Private Icon.png'),
            ),
            SizedBox(width: 5),
            SizedBox(
              width: 60,
              height: 21,
              child: Text(
                user.username,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(width: 5),
            SizedBox(
              width: 10.7,
              height: 6.2,
              child: Image.asset('assets/icons/flashdown.png'),
            ),
          ],
        ),
        SizedBox(
          height: 17.5,
          width: 20.5,
          child: Image.asset('assets/icons/Menu.png'),
        ),
      ],
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    final List<Story> stories = _storyRepository.getStories();
    final List<Post> posts = _postRepository.getPosts();
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          SizedBox(height: 40),
          Container(
            padding: EdgeInsets.only(left: 8, bottom: 5, right: 8, top: 5),
            width: double.infinity,
            height: 46,
            child: LogoRow(),
          ),
          Container(
            padding: EdgeInsets.only(left: 8, bottom: 0, right: 8, top: 5),
            width: double.infinity,
            height: 96.9,
            child: StoryRow(stories: stories),
          ),

          Divider(
            color: Colors.grey,
            thickness: 1,
            indent: 0,
            endIndent: 0,
            height: 1,
          ),
          /*Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
            height: 36,
            width: double.infinity,
            child: TopProfile(),
          ),
          SizedBox(height: 4),
          Post(),
          Container(
            padding: EdgeInsets.only(left: 8, bottom: 0, right: 8, top: 8),
            child: Caption(),
          ),*/
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.only(top: 3, left: 0, right: 0, bottom: 0),
              itemCount: posts.length,
              itemBuilder: (context, index) {
                return FeedPostItem(post: posts[index]);
              },
            ),
          ),

          /*SizedBox(height: 50),
          Container(
            padding: EdgeInsets.only(
              left: 18.21,
              bottom: 13.01,
              right: 18.21,
              top: 10.41,
            ),
            child: BottomNavHome(),
          ),*/
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
          if (index == 0) {
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const PlaceHolderScreen(page: 'Search page'),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PlaceHolderScreen(page: 'Reels'),
              ),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PlaceHolderScreen(page: 'shop'),
              ),
            );
          } else if (index == 4) {
            Navigator.pushNamed(context, '/profile');
          }
        },
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/Home.png',
              width: 20.81,
              height: 20.81,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/Search.png',
              width: 20.81,
              height: 20.81,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/Reels.png',
              width: 20.81,
              height: 20.81,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/Shop.png',
              width: 20.81,
              height: 20.81,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/ppic.png',
              width: 20.81,
              height: 20.81,
            ),
            label: '',
          ),
        ],
      ),
    );
  }
}

class PlaceHolderScreen extends StatelessWidget {
  final String page;
  const PlaceHolderScreen({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(page)),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            // Navigate back to the previous screen by popping the current route off the stack
            Navigator.pop(context);
          },
          child: const Text('Go Back!'),
        ),
      ),
    );
  }
}

class FeedPostItem extends StatelessWidget {
  final Post post;
  const FeedPostItem({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8),
          height: 36,
          width: double.infinity,
          child: TopProfile(user: post.user, subtitle: post.subtitle),
        ),
        const SizedBox(height: 4),
        PostImageWidget(imagePath: post.postImage),
        Container(
          padding: EdgeInsets.only(left: 8, bottom: 0, right: 8, top: 8),
          child: Caption(post: post),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class BottomNavHome extends StatelessWidget {
  const BottomNavHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: 20.81,
          height: 20.81,
          child: Image(image: AssetImage('assets/icons/Home.png')),
        ),
        SizedBox(
          width: 20.81,
          height: 20.81,
          child: Image(image: AssetImage('assets/icons/Search.png')),
        ),
        SizedBox(
          width: 20.81,
          height: 20.81,
          child: Image(image: AssetImage('assets/icons/Reels.png')),
        ),
        SizedBox(
          width: 20.81,
          height: 20.81,
          child: Image(image: AssetImage('assets/icons/Shop.png')),
        ),

        InkWell(
          onTap: () {
            Navigator.pushNamed(context, '/profile');
          },
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 20.81,
            height: 20.81,
            child: Image(image: AssetImage('assets/icons/ppic.png')),
          ),
        ),
      ],
    );
  }
}

class BottomNavProfile extends StatelessWidget {
  const BottomNavProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: () {
            Navigator.popUntil(context, ModalRoute.withName('/'));
          },
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 20.81,
            height: 20.81,
            child: Image(image: AssetImage('assets/icons/Home.png')),
          ),
        ),
        SizedBox(
          width: 20.81,
          height: 20.81,
          child: Image(image: AssetImage('assets/icons/Search.png')),
        ),
        SizedBox(
          width: 20.81,
          height: 20.81,
          child: Image(image: AssetImage('assets/icons/Reels.png')),
        ),
        SizedBox(
          width: 20.81,
          height: 20.81,
          child: Image(image: AssetImage('assets/icons/Shop.png')),
        ),

        SizedBox(
          child: SizedBox(
            width: 20.81,
            height: 20.81,
            child: Image(image: AssetImage('assets/icons/ppic.png')),
          ),
        ),
      ],
    );
  }
}

class PostImageWidget extends StatelessWidget {
  const PostImageWidget({super.key, required this.imagePath});
  final String imagePath;
  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: SizedBox(
        width: double.infinity,
        child: Image.network(imagePath, fit: BoxFit.cover),
      ),
    );
  }
}

class Caption extends StatelessWidget {
  final Post post;
  const Caption({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: EdgeInsets.only(bottom: 4),
              width: 96,
              height: 24,
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Image(
                      image: AssetImage('assets/icons/notifications.png'),
                    ),
                  ),
                  SizedBox(width: 12),
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Image(image: AssetImage('assets/icons/Comment.png')),
                  ),
                  SizedBox(width: 12),
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Image(image: AssetImage('assets/icons/direct.png')),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 24,
              height: 24,
              child: Image(image: AssetImage('assets/icons/Bookmark.png')),
            ),
          ],
        ),
        SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(
              width: 17,
              height: 17,
              child: CircleAvatar(
                radius: 8.5,
                backgroundImage: post.likedBy != null
                    ? NetworkImage(post.likedBy!.avatar)
                    : NetworkImage(post.user.avatar),
              ),
            ),
            SizedBox(width: 8),
            SizedBox(
              width: 239,
              height: 17,
              child: Text.rich(
                TextSpan(
                  text: 'Liked by ',
                  style: TextStyle(fontWeight: FontWeight.normal, fontSize: 12),
                  children: [
                    TextSpan(
                      text: post.likedBy?.username ?? post.user.username,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    TextSpan(
                      text: ' and ',
                      style: TextStyle(
                        fontWeight: FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                    TextSpan(
                      text: '${post.totalLikes} others',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 6),
        GestureDetector(
          onTap: () {
            final me = _userRepository.getMe();
            if (post.user.userId == me.userId) {
              Navigator.pushNamed(context, '/profile');
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OtherProfilePage(user: post.user),
                ),
              );
            }
          },
          child: SizedBox(
            width: 345,
            child: Text.rich(
              TextSpan(
                text: post.user.username,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                children: [
                  const TextSpan(text: ' '),
                  TextSpan(
                    text: post.caption,
                    style: const TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 6),
        Row(
          children: [
            Text(
              'View the ${post.totalComments} comments',
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }
}

class TopProfile extends StatelessWidget {
  final User user;
  final String subtitle;

  const TopProfile({super.key, required this.user, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: () {
            final me = _userRepository.getMe();
            if (user.userId == me.userId) {
              Navigator.pushNamed(context, '/profile');
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => OtherProfilePage(user: user)),
              );
            }
          },
          child: SizedBox(
            height: 36,
            width: 107,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 36,
                  height: 36,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundImage: NetworkImage(user.avatar),
                  ),
                ),
                const SizedBox(width: 7),

                SizedBox(
                  width: 64,
                  height: 36,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        user.username,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        softWrap: false,
                      ),
                      SizedBox(height: 1),
                      Text(subtitle, style: TextStyle(fontSize: 10, height: 1)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: 13,
          height: 3,
          child: Image(image: AssetImage('assets/icons/Three dots.png')),
        ),
      ],
    );
  }
}

class CarrierBar extends StatelessWidget {
  const CarrierBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Carrier",
          style: TextStyle(
            fontSize: 12,
            letterSpacing: -0.02,
            fontFamily: 'Roboto-Bold',
          ),
        ),
        const Spacer(),
        Image.asset('assets/icons/signal.png', width: 17, height: 10),
        SizedBox(width: 2),
        Image.asset('assets/icons/wifi.png', width: 15.27, height: 10.97),
        SizedBox(width: 2),
        Image.asset('assets/icons/battery.png', width: 26, height: 11.5),
        SizedBox(width: 2),
      ],
    );
  }
}

class LogoRow extends StatelessWidget {
  const LogoRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Image.asset(
          'assets/icons/logo.png',
          width: 100.8,
          height: 36,
          fit: BoxFit.contain,
        ),
        SizedBox(
          height: 20,
          width: 92,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                Image.asset('assets/icons/addpost.png'),
                SizedBox(width: 20, height: 20),
                Image.asset('assets/icons/notifications.png'),
                SizedBox(width: 20, height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DMScreen()),
                    );
                  },
                  child: Image.asset('assets/icons/direct.png'),
                ),
                SizedBox(width: 17.06, height: 14.92),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class StoryRow extends StatelessWidget {
  final List<Story> stories;

  const StoryRow({super.key, required this.stories});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: 1 + stories.length,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: SizedBox(
              width: 57.6,
              height: 72.9,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 50.4,
                    height: 50.4,
                    child: CircleAvatar(
                      radius: 25.2,
                      backgroundImage: const NetworkImage(
                        'https://picsum.photos/seed/yourstory/100',
                      ),
                      backgroundColor: Colors.transparent,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text("your Story", style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          );
        }
        final story = stories[index - 1];
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: profilePic(
            story.user.username,
            story.user.avatar,
            seen: story.seen,
            onTap: () {
              final me = _userRepository.getMe();
              if (story.user.userId == me.userId) {
                Navigator.pushNamed(context, '/profile');
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OtherProfilePage(user: story.user),
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }

  /*Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        SizedBox(
          width: 57.6,
          height: 72.9,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 50.4,
                height: 50.4,
                child: CircleAvatar(
                  radius: 25.2,
                  backgroundImage: AssetImage('assets/Images/beard.png'),
                  backgroundColor: Colors.transparent,
                ),
              ),
              SizedBox(height: 2),
              Text(style: TextStyle(fontSize: 12), "your story"),
            ],
          ),
        ),
        profilePic('ADfab_Paris', 'assets/Images/adfab.png'),

        profilePic('Nicolas', 'assets/Images/nicolas.png'),

        profilePic('Cam35', 'assets/Images/c.jpg'),

        profilePic('Rodger45', 'assets/Images/r.jpg'),
      ],
    );*/
}

Widget profilePic(
  String imageText,
  String imagePath, {
  bool seen = false,
  VoidCallback? onTap,
}) {
  final bool isNetworkImage = imagePath.startsWith('https');
  return SizedBox(
    width: 57.6,
    height: 72.9,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 54.4,
            height: 54.4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: seen
                  ? null
                  : const LinearGradient(
                      colors: [
                        Colors.orangeAccent,
                        Colors.pinkAccent,
                        Colors.purpleAccent,
                      ],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
              border: seen ? Border.all(color: Colors.grey, width: 2) : null,
            ),
            child: Padding(
              padding: EdgeInsets.all(2.5),
              child: CircleAvatar(
                radius: 25.2,
                backgroundColor: Colors.white,
                backgroundImage: NetworkImage(imagePath),
              ),
            ),
          ),
          SizedBox(height: 2),
          Text(style: TextStyle(fontSize: 10), imageText),
        ],
      ),
    ),
  );
}
