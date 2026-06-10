import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'dart:math';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FitTaskApp());
}

class FitTaskApp extends StatelessWidget {
  const FitTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitTask',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        primaryColor: const Color(0xFF10B981),
      ),
      home: const SplashScreen(),
    );
  }
}

// --- 1. SPLASH SCREEN ---
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    try {
      await Firebase.initializeApp();
      await Future.delayed(const Duration(seconds: 3));
      if (mounted) {
        // Setelah Splash, masuk ke Pintu Gerbang (Login)
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
      }
    } catch (e) {
      debugPrint("Error Init: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(colors: [Color(0xFF064E3B), Colors.black], radius: 1.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bolt, size: 120, color: Color(0xFF10B981)),
            const SizedBox(height: 30),
            const Text("FITTASK", style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold, letterSpacing: 10, color: Colors.white)),
            const SizedBox(height: 15),
            const Text("Level Up Your Life,\nBecome a National Legend", textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Color(0xFF10B981), letterSpacing: 2, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }
}

// --- 2. LOGIN / SIGN UP SCREEN (NEW!) ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isLoginMode = true; // Toggle antara Login dan Sign Up
  bool isPasswordVisible = false;

  void _authenticate() {
    // Nanti di sini kita pasang logika Firebase Auth
    // Untuk sekarang, klik tombol akan langsung simulasi masuk ke Loading Screen
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoadingScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.shield, size: 80, color: Color(0xFF10B981)),
                const SizedBox(height: 20),
                Text(
                  isLoginMode ? "SYSTEM LOGIN" : "HUNTER REGISTRATION",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2),
                ),
                const SizedBox(height: 10),
                Text(
                  isLoginMode ? "Welcome back, Hunter. Enter your credentials." : "Initialize your profile to join the system.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 40),
                
                // Form Nama (Hanya muncul saat Sign Up)
                if (!isLoginMode) ...[
                  _buildTextField(icon: Icons.person, hint: "Hunter Name"),
                  const SizedBox(height: 15),
                ],
                
                // Form Email & Password
                _buildTextField(icon: Icons.email, hint: "Email Address"),
                const SizedBox(height: 15),
                _buildTextField(icon: Icons.lock, hint: "Password", isPassword: true),
                const SizedBox(height: 30),

                // Tombol Utama
                ElevatedButton(
                  onPressed: _authenticate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    isLoginMode ? "ACCESS SYSTEM" : "INITIALIZE SYSTEM",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black, letterSpacing: 2),
                  ),
                ),
                const SizedBox(height: 20),

                // Toggle Login / Sign Up
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(isLoginMode ? "Don't have an account? " : "Already a Hunter? ", style: const TextStyle(color: Colors.grey)),
                    GestureDetector(
                      onTap: () => setState(() => isLoginMode = !isLoginMode),
                      child: Text(
                        isLoginMode ? "Sign Up" : "Log In",
                        style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 40),
                const Row(
                  children: [
                    Expanded(child: Divider(color: Colors.white24)),
                    Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text("OR CONNECT WITH", style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 1))),
                    Expanded(child: Divider(color: Colors.white24)),
                  ],
                ),
                const SizedBox(height: 25),

                // Tombol Social Media
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildSocialButton(icon: Icons.g_mobiledata, title: "Google", color: Colors.white, bgColor: const Color(0xFFdb4437)),
                    const SizedBox(width: 20),
                    _buildSocialButton(icon: Icons.facebook, title: "Facebook", color: Colors.white, bgColor: const Color(0xFF4267B2)),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({required IconData icon, required String hint, bool isPassword = false}) {
    return TextField(
      obscureText: isPassword && !isPasswordVisible,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF111111),
        prefixIcon: Icon(icon, color: const Color(0xFF10B981)),
        suffixIcon: isPassword ? IconButton(
          icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: Colors.grey),
          onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
        ) : null,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white30),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF10B981))),
      ),
    );
  }

  Widget _buildSocialButton({required IconData icon, required String title, required Color color, required Color bgColor}) {
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: () {}, // Logika Social Auth menyusul
        icon: Icon(icon, color: color, size: 28),
        label: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

// --- 3. LOADING SCREEN ---
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  double progress = 0.0;
  String logMessage = "Establishing Neural Link...";
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startHUD();
  }

  void _startHUD() {
    List<String> logs = ["Establishing Neural Link...", "Validating Hunter Credentials...", "Syncing with Cloud...", "System Ready."];
    int logIdx = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (progress < 1.0) {
        setState(() {
          progress += 0.03;
          if (progress >= (logIdx + 1) * 0.25 && logIdx < logs.length - 1) {
            logIdx++;
            logMessage = logs[logIdx];
          }
        });
      } else {
        timer.cancel();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
      }
    });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 50),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("INITIALIZING SYSTEM...", style: TextStyle(color: Color(0xFF10B981), letterSpacing: 4, fontWeight: FontWeight.bold)),
            const SizedBox(height: 25),
            LinearProgressIndicator(value: progress, minHeight: 10, backgroundColor: Colors.white10, color: const Color(0xFF10B981)),
            const SizedBox(height: 20),
            Text(logMessage, style: const TextStyle(color: Colors.white38, fontStyle: FontStyle.italic, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

// --- 4. HOME SCREEN (Restored UI) ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String playerName = "Christian";
  String rank = "E - Awakening";
  int level = 1;
  int currentExp = 0;
  int expToNextLevel = 100;
  
  bool isAiLoading = false;
  bool isDbLoading = true;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadHunterData();
  }

  Future<void> _loadHunterData() async {
    try {
      DocumentSnapshot doc = await _firestore.collection('hunters').doc('christian_profile').get();
      if (doc.exists) {
        setState(() {
          level = doc['level'] ?? 1;
          currentExp = doc['currentExp'] ?? 0;
          expToNextLevel = doc['expToNextLevel'] ?? 100;
          isDbLoading = false;
        });
      } else {
        await _firestore.collection('hunters').doc('christian_profile').set({
          'level': level, 'currentExp': currentExp, 'expToNextLevel': expToNextLevel,
        });
        setState(() => isDbLoading = false);
      }
    } catch (e) {
      setState(() => isDbLoading = false);
    }
  }

  Future<void> _saveHunterDataToCloud() async {
    await _firestore.collection('hunters').doc('christian_profile').set({
      'level': level, 'currentExp': currentExp, 'expToNextLevel': expToNextLevel,
    }, SetOptions(merge: true));
  }

  Future<void> triggerSystemMessage() async {
    setState(() => isAiLoading = true);
    try {
      // TODO: GANTI TEKS DI BAWAH DENGAN API KEY MILIKMU!
      const apiKey = 'TARUH_API_KEY_KAMU_DI_SINI'; 
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
      final prompt = "Kamu adalah 'The System', AI pengawas RPG. Berikan 1 pesan peringatan/motivasi singkat untuk Hunter $playerName. Maks 2 kalimat.";
      final response = await model.generateContent([Content.text(prompt)]);
      setState(() => isAiLoading = false);
      _showSystemDialog(response.text ?? "Sistem gagal merespon.");
    } catch (e) {
      setState(() => isAiLoading = false);
      _showSystemDialog("Koneksi ke Sistem Pusat terputus.");
    }
  }

  void _showSystemDialog(String message) {
    showDialog(context: context, builder: (context) => AlertDialog(
      backgroundColor: Colors.black87,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFF10B981))),
      title: const Text("SYSTEM MESSAGE", style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
      content: Text(message, style: const TextStyle(color: Colors.white, fontStyle: FontStyle.italic)),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Acknowledge", style: TextStyle(color: Colors.grey)))],
    ));
  }

  List<Map<String, dynamic>> dailyQuests = [
    {"title": "Main Quest: Jalan 5000 Langkah", "exp": 50, "isDone": false, "icon": Icons.directions_walk},
    {"title": "Daily Quest: Minum Air 2 Liter", "exp": 20, "isDone": false, "icon": Icons.water_drop},
    {"title": "Plank Quest: Bertahan 1 Menit", "exp": 40, "isDone": false, "icon": Icons.fitness_center},
  ];

  void addExp(int amount) {
    setState(() {
      currentExp += amount;
      if (currentExp >= expToNextLevel) {
        level++;
        currentExp -= expToNextLevel;
        expToNextLevel = (expToNextLevel * 1.5).toInt();
      }
    });
    _saveHunterDataToCloud();
  }

  void completeQuest(int index) {
    if (!dailyQuests[index]["isDone"]) {
      if (index == 2) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => PlankQuestScreen(onSuccess: () {
          setState(() { dailyQuests[index]["isDone"] = true; addExp(dailyQuests[index]["exp"] as int); });
        })));
      } else {
        setState(() { dailyQuests[index]["isDone"] = true; addExp(dailyQuests[index]["exp"] as int); });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FitTask System', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        elevation: 0,
        actions: [
          isAiLoading 
            ? const Padding(padding: EdgeInsets.all(16.0), child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Color(0xFF10B981), strokeWidth: 2)))
            : IconButton(icon: const Icon(Icons.remove_red_eye, color: Color(0xFF10B981), size: 28), onPressed: triggerSystemMessage),
        ],
      ),
      body: isDbLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: const Color(0xFF111111), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3), width: 2)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(playerName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            Text("Lv. $level", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF10B981))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text("Rank: $rank", style: const TextStyle(color: Colors.amber, fontStyle: FontStyle.italic)),
                        const SizedBox(height: 20),
                        ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: currentExp / expToNextLevel, minHeight: 10, backgroundColor: Colors.white10, color: const Color(0xFF10B981))),
                        const SizedBox(height: 8),
                        Text("EXP: $currentExp / $expToNextLevel", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text("Daily Quests", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white70)),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: dailyQuests.length,
                      itemBuilder: (context, index) {
                        final quest = dailyQuests[index];
                        final isDone = quest["isDone"];
                        return Card(
                          color: isDone ? Colors.black : const Color(0xFF111111),
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isDone ? Colors.transparent : const Color(0xFF10B981).withOpacity(0.2))),
                          child: ListTile(
                            leading: Icon(quest["icon"], color: isDone ? Colors.grey : const Color(0xFF10B981)),
                            title: Text(quest["title"], style: TextStyle(decoration: isDone ? TextDecoration.lineThrough : null, color: isDone ? Colors.grey : Colors.white)),
                            trailing: isDone ? const Icon(Icons.check_circle, color: Colors.green) : ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: index == 2 ? Colors.redAccent : const Color(0xFF10B981)),
                              onPressed: () => completeQuest(index),
                              child: Text(index == 2 ? "Mulai Plank" : "Selesaikan", style: TextStyle(color: index == 2 ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// --- 5. PLANK QUEST SCREEN ---
class PlankQuestScreen extends StatefulWidget {
  final VoidCallback onSuccess;
  const PlankQuestScreen({super.key, required this.onSuccess});
  @override
  State<PlankQuestScreen> createState() => _PlankQuestScreenState();
}

class _PlankQuestScreenState extends State<PlankQuestScreen> {
  int plankTimeLeft = 60; 
  int focusTimeLeft = 7; 
  Timer? mainTimer;
  Timer? focusTimer;
  bool isStarted = false;
  bool isFocusCheckActive = false;
  double xPos = 0.0, yPos = 0.0;
  final Random random = Random();

  void startPlank() {
    setState(() => isStarted = true);
    mainTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (plankTimeLeft > 0) {
        setState(() {
          plankTimeLeft--;
          if (!isFocusCheckActive && plankTimeLeft % 12 == 0 && plankTimeLeft > 5) triggerFocusCheck();
        });
      } else { timer.cancel(); showResultDialog(true); }
    });
  }

  void triggerFocusCheck() {
    setState(() {
      isFocusCheckActive = true; focusTimeLeft = 7;
      xPos = (random.nextDouble() * 1.6) - 0.8; yPos = (random.nextDouble() * 1.6) - 0.8;
    });
    focusTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (focusTimeLeft > 0) { setState(() => focusTimeLeft--); } else { timer.cancel(); mainTimer?.cancel(); showResultDialog(false); }
    });
  }

  void onFocusCheckTapped() { setState(() { isFocusCheckActive = false; focusTimer?.cancel(); }); }

  void showResultDialog(bool isSuccess) {
    showDialog(context: context, barrierDismissible: false, builder: (context) => AlertDialog(
      backgroundColor: Colors.black,
      title: Text(isSuccess ? "QUEST CLEAR!" : "QUEST FAILED", style: TextStyle(color: isSuccess ? const Color(0xFF10B981) : Colors.redAccent)),
      content: Text(isSuccess ? "Kamu berhasil bertahan!" : "Gagal fokus!", style: const TextStyle(color: Colors.white)),
      actions: [TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); if (isSuccess) widget.onSuccess(); }, child: const Text("OK", style: TextStyle(color: Color(0xFF10B981))))],
    ));
  }

  @override
  void dispose() { mainTimer?.cancel(); focusTimer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("PLANK QUEST", style: TextStyle(fontSize: 24, letterSpacing: 4, color: Colors.grey)),
                Text("${plankTimeLeft}s", style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold, color: Color(0xFF10B981))),
                const SizedBox(height: 40),
                if (!isStarted) ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
                  onPressed: startPlank, child: const Text("MULAI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          if (isFocusCheckActive) Align(
            alignment: Alignment(xPos, yPos),
            child: GestureDetector(
              onTap: onFocusCheckTapped,
              child: Container(padding: const EdgeInsets.all(20), decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle), child: Text("$focusTimeLeft", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))),
            ),
          ),
        ],
      ),
    );
  }
}