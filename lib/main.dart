import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Impor Firestore
import 'dart:async';
import 'dart:math';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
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
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: Colors.blueAccent,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- STATUS HUNTER ---
  String playerName = "Christian";
  String rank = "E - Awakening";
  int level = 1;
  int currentExp = 0;
  int expToNextLevel = 100;
  
  bool isAiLoading = false;
  bool isDbLoading = true; // Indikator memuat data dari server Google

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    loadHunterData(); // Ambil data dari server saat aplikasi menyala
  }

  // --- LOGIKA DATABASE CLOUD FIRESTORE ---
  Future<void> loadHunterData() async {
    try {
      // Mengambil dokumen profil dummy dari koleksi 'hunters'
      DocumentSnapshot doc = await _firestore.collection('hunters').doc('christian_profile').get();
      
      if (doc.exists) {
        setState(() {
          level = doc['level'] ?? 1;
          currentExp = doc['currentExp'] ?? 0;
          expToNextLevel = doc['expToNextLevel'] ?? 100;
          isDbLoading = false;
        });
      } else {
        // Jika data belum ada di server, buat data awal
        await _firestore.collection('hunters').doc('christian_profile').set({
          'playerName': playerName,
          'rank': rank,
          'level': level,
          'currentExp': currentExp,
          'expToNextLevel': expToNextLevel,
        });
        setState(() { isDbLoading = false; });
      }
    } catch (e) {
      setState(() { isDbLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal terhubung ke Cloud Database.")),
      );
    }
  }

Future<void> saveHunterDataToCloud() async {
    // Memaksa sistem untuk menyimpan, dan membuat ruang baru jika ternyata belum ada
    await _firestore.collection('hunters').doc('christian_profile').set({
      'level': level,
      'currentExp': currentExp,
      'expToNextLevel': expToNextLevel,
    }, SetOptions(merge: true));
  }

  // --- KECERDASAN BUATAN (THE SYSTEM) ---
  Future<void> triggerSystemMessage() async {
    setState(() { isAiLoading = true; });
    try {
      // TODO: GANTI TEKS DI BAWAH DENGAN API KEY MILIKMU!
      const apiKey = 'TARUH_API_KEY_KAMU_DI_SINI'; 
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
      final prompt = "Kamu adalah 'The System', sebuah kecerdasan buatan pengawas berdarah dingin namun suportif ala sistem RPG game. Berikan 1 pesan peringatan atau motivasi singkat (maksimal 2 kalimat) untuk Hunter Rank E bernama $playerName agar dia segera menyelesaikan Daily Quest kebugarannya hari ini. Jangan berikan salam, langsung ke pesannya.";
      final response = await model.generateContent([Content.text(prompt)]);

      setState(() { isAiLoading = false; });
      showSystemDialog(response.text ?? "Sistem gagal merespon. Lanjutkan misimu.");
    } catch (e) {
      setState(() { isAiLoading = false; });
      showSystemDialog("Koneksi ke Sistem Pusat terputus. Selesaikan misi secara manual.");
    }
  }

  void showSystemDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.redAccent, width: 2)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
            const SizedBox(width: 8),
            const Expanded(child: Text("SYSTEM MESSAGE", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, letterSpacing: 2))),
          ],
        ),
        content: Text(message, style: const TextStyle(color: Colors.white, fontSize: 16, fontStyle: FontStyle.italic)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Tutup (Acknowledge)", style: TextStyle(color: Colors.grey)))
        ],
      ),
    );
  }

  // --- DAFTAR MISI ---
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
        currentExp = currentExp - expToNextLevel;
        expToNextLevel = (expToNextLevel * 1.5).toInt();
      }
    });
    saveHunterDataToCloud(); // Pemicu sinkronisasi cloud otomatis
  }

  void completeQuest(int index) {
    if (!dailyQuests[index]["isDone"]) {
      if (index == 2) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PlankQuestScreen(
              onSuccess: () {
                setState(() {
                  dailyQuests[index]["isDone"] = true;
                  addExp(dailyQuests[index]["exp"] as int);
                });
              },
            ),
          ),
        );
      } else {
        setState(() {
          dailyQuests[index]["isDone"] = true;
          addExp(dailyQuests[index]["exp"] as int);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FitTask System', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          isAiLoading 
            ? const Padding(padding: EdgeInsets.all(16.0), child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.redAccent, strokeWidth: 2)))
            : IconButton(icon: const Icon(Icons.remove_red_eye, color: Colors.redAccent, size: 28), onPressed: triggerSystemMessage),
          const SizedBox(width: 8),
        ],
      ),
      body: isDbLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent)) // Tampilan loading database
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HUNTER CARD
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.blueAccent.withOpacity(0.3), width: 2)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(playerName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(20)), child: Text("Lv. $level", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text("Rank: $rank", style: const TextStyle(color: Colors.amber, fontStyle: FontStyle.italic)),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("EXP", style: TextStyle(fontSize: 12, color: Colors.grey)),
                            Text("$currentExp / $expToNextLevel", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: currentExp / expToNextLevel, minHeight: 10, backgroundColor: Colors.grey[800], color: Colors.blueAccent)),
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
                          color: isDone ? Colors.grey[900] : const Color(0xFF1E1E1E),
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isDone ? Colors.transparent : Colors.blueAccent.withOpacity(0.2))),
                          child: ListTile(
                            leading: Icon(quest["icon"], color: isDone ? Colors.grey : Colors.amber),
                            title: Text(quest["title"], style: TextStyle(decoration: isDone ? TextDecoration.lineThrough : null, color: isDone ? Colors.grey : Colors.white, fontWeight: FontWeight.w600)),
                            subtitle: Text("+${quest["exp"]} EXP", style: TextStyle(color: isDone ? Colors.grey : Colors.blueAccent)),
                            trailing: isDone
                                ? const Icon(Icons.check_circle, color: Colors.green)
                                : ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: index == 2 ? Colors.redAccent : Colors.blueAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                                    onPressed: () => completeQuest(index),
                                    child: Text(index == 2 ? "Mulai Plank" : "Selesaikan", style: const TextStyle(color: Colors.white)),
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
  
  double xPos = 0.0;
  double yPos = 0.0;
  final Random random = Random();

  void startPlank() {
    setState(() => isStarted = true);
    mainTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (plankTimeLeft > 0) {
        setState(() {
          plankTimeLeft--;
          if (!isFocusCheckActive && plankTimeLeft % 12 == 0 && plankTimeLeft > 5) {
            triggerFocusCheck();
          }
        });
      } else {
        timer.cancel();
        showResultDialog(true);
      }
    });
  }

  void triggerFocusCheck() {
    setState(() {
      isFocusCheckActive = true;
      focusTimeLeft = 7;
      xPos = (random.nextDouble() * 1.6) - 0.8;
      yPos = (random.nextDouble() * 1.6) - 0.8;
    });

    focusTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (focusTimeLeft > 0) {
        setState(() => focusTimeLeft--);
      } else {
        timer.cancel();
        mainTimer?.cancel();
        showResultDialog(false);
      }
    });
  }

  void onFocusCheckTapped() {
    setState(() {
      isFocusCheckActive = false;
      focusTimer?.cancel();
    });
  }

  void showResultDialog(bool isSuccess) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(isSuccess ? "QUEST CLEAR!" : "QUEST FAILED", style: TextStyle(color: isSuccess ? Colors.green : Colors.redAccent, fontWeight: FontWeight.bold)),
        content: Text(
          isSuccess ? "Kamu berhasil bertahan selama 1 menit tanpa melakukan kecurangan!" : "Kamu melewatkan Focus Check! Sistem mendeteksi anomali. Plank dibatalkan.",
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); 
              Navigator.pop(context); 
              if (isSuccess) widget.onSuccess();
            },
            child: const Text("Kembali ke Markas", style: TextStyle(color: Colors.blueAccent)),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    mainTimer?.cancel();
    focusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("PLANK QUEST", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 3)),
                  const SizedBox(height: 20),
                  Text("00:${plankTimeLeft.toString().padLeft(2, '0')}", style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                  const SizedBox(height: 40),
                  if (!isStarted)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
                      onPressed: startPlank,
                      child: const Text("MULAI PLANK", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ),
            if (isFocusCheckActive)
              Align(
                alignment: Alignment(xPos, yPos),
                child: GestureDetector(
                  onTap: onFocusCheckTapped,
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.redAccent.withOpacity(0.5), blurRadius: 20, spreadRadius: 5)]),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.touch_app, color: Colors.white, size: 30),
                        Text("$focusTimeLeft", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}