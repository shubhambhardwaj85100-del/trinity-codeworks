import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AgentProfile {
  final String name, role, tagline, emoji;
  final Color color;
  const AgentProfile(this.name, this.role, this.tagline, this.emoji, this.color);
}

class ChatMsg {
  final String sender, emoji, text;
  final bool isCeo;
  ChatMsg(this.sender, this.emoji, this.text, this.isCeo);
}

const List<AgentProfile> kAgents = [
  AgentProfile("Arya", "Chief Orchestrator", "Goal todo aur team coordinate", "🧠", Color(0xFF6C5CE7)),
  AgentProfile("Vikram", "Chief-of-Staff", "Planning, priority aur reports", "📋", Color(0xFF0984E3)),
  AgentProfile("Meera", "Supervisor & Auditor", "Quality aur dedication audit", "🔍", Color(0xFF00B894)),
  AgentProfile("Arjun", "Lead Architect", "Software/website architecture", "🏗️", Color(0xFFE17055)),
  AgentProfile("Kabir", "Backend Engineer", "APIs aur database", "⚙️", Color(0xFF00CEC9)),
  AgentProfile("Rohan", "Frontend Dev", "Responsive UI code", "💻", Color(0xFF74B9FF)),
  AgentProfile("Dev", "Cloning Expert", "Open-source clone & license", "🍴", Color(0xFFA29BFE)),
  AgentProfile("Karan", "DevOps", "Free hosting & deployment", "🚀", Color(0xFFFDCB6E)),
  AgentProfile("Siddharth", "QA & Security", "Testing aur bug fix", "🛡️", Color(0xFFD63031)),
  AgentProfile("Nakul", "AI Builder", "Naye AI assistants design", "🤖", Color(0xFFE84393)),
  AgentProfile("Ishaan", "Automation", "n8n/Telegram/webhook", "🔗", Color(0xFF0984E3)),
  AgentProfile("Rudra", "Prompt Engineer", "Best system prompts", "✍️", Color(0xFF6C5CE7)),
  AgentProfile("Aarav", "Graphic Designer", "Logo, poster, thumbnail", "🎨", Color(0xFFE17055)),
  AgentProfile("Tara", "UI/UX Designer", "Clean wireframe aur UX", "🖌️", Color(0xFFFD79A8)),
  AgentProfile("Zoya", "Video Designer", "Reels/YouTube edits", "🎬", Color(0xFFD63031)),
  AgentProfile("Kavya", "Content Writer", "Blogs, docs, scripts", "📝", Color(0xFF00B894)),
  AgentProfile("Ananya", "Instagram Manager", "Reels, captions, DM", "📸", Color(0xFFE84393)),
  AgentProfile("Priya", "Facebook Manager", "Posts, groups, community", "📘", Color(0xFF0984E3)),
  AgentProfile("Riya", "YouTube Manager", "Titles, SEO, channel growth", "▶️", Color(0xFFD63031)),
  AgentProfile("Sanya", "Copywriter", "Viral hooks aur short copy", "⚡", Color(0xFFFDCB6E)),
  AgentProfile("Yash", "CMO", "100% free marketing strategy", "📢", Color(0xFF00B894)),
  AgentProfile("Neha", "Campaign Manager", "ProductHunt/Reddit launch", "🎯", Color(0xFF6C5CE7)),
  AgentProfile("Amit", "SEO & OSS Marketer", "GitHub README & Google SEO", "🔎", Color(0xFF0984E3)),
  AgentProfile("Pooja", "Partnerships", "Free collabs & shoutouts", "🤝", Color(0xFFE17055)),
  AgentProfile("Rajat", "Sales Head", "Pitch, pricing, deals close", "💼", Color(0xFF00CEC9)),
  AgentProfile("Nisha", "Lead Generation", "Target clients list", "📇", Color(0xFF74B9FF)),
  AgentProfile("Manav", "CRM Manager", "Follow-up & retention", "📞", Color(0xFFA29BFE)),
  AgentProfile("Shreya", "HR Head", "Hiring & onboarding", "👥", Color(0xFFFD79A8)),
  AgentProfile("Deepak", "Back-Office", "Invoices, SOP, audit trail", "🗂️", Color(0xFF636E72)),
  AgentProfile("Gauri", "Market Research", "Competitors & trends", "📊", Color(0xFF0984E3)),
  AgentProfile("Sarthak", "Client Relationship", "Client se baat, order close", "🤝", Color(0xFF00B894)),
  AgentProfile("Vijay", "BDE / Client Hunter", "Naye clients dhoondo & DM", "🎣", Color(0xFFE17055)),
];

void main() => runApp(const MyOfficeApp());

class MyOfficeApp extends StatelessWidget {
  const MyOfficeApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Office',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B1020),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF111827), elevation: 0),
        colorScheme: const ColorScheme.dark(primary: Color(0xFF6C5CE7), secondary: Color(0xFF00B894)),
      ),
      home: const OfficeHome(),
    );
  }
}

class OfficeHome extends StatefulWidget {
  const OfficeHome({super.key});
  @override
  State<OfficeHome> createState() => _OfficeHomeState();
}

class _OfficeHomeState extends State<OfficeHome> {
  int _tab = 0;
  String _apiKey = "", _model = "gemini-3.8-flash";
  String _repo = "shubhambhardwaj85100-del/trinity-codeworks", _pat = "";
  bool _voiceOut = true, _busy = false, _listening = false;
  String _liveWords = "";

  static const List<String> _fallbackModels = [
    "gemini-3.8-flash",
    "gemini-3.7-flash",
    "gemini-3.6-flash",
    "gemini-3.5-flash-lite",
    "gemini-3.1-flash-lite",
    "gemini-2.5-flash",
    "gemini-1.5-flash",
  ];

  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _inputCtrl = TextEditingController();
  final List<ChatMsg> _meeting = [];
  final List<Map<String, String>> _tasks = [];
  final ScrollController _meetScroll = ScrollController();
  final List<AgentProfile> _meetingTeam = [kAgents[0], kAgents[1], kAgents[2], kAgents[30], kAgents[31]];

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    _initSpeechAndTts();
  }

  Future<void> _loadPrefs() async {
    final sp = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _apiKey = sp.getString("apiKey") ?? "";
      _model = sp.getString("model") ?? "gemini-3.8-flash";
      _repo = sp.getString("repo") ?? _repo;
      _pat = sp.getString("pat") ?? "";
      _voiceOut = sp.getBool("voiceOut") ?? true;
      final saved = sp.getString("tasks");
      if (saved != null) {
        _tasks.addAll((jsonDecode(saved) as List).map((e) => Map<String, String>.from(e)));
      }
    });
  }

  Future<void> _savePrefs() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString("apiKey", _apiKey.trim());
    await sp.setString("model", _model.trim());
    await sp.setString("repo", _repo.trim());
    await sp.setString("pat", _pat.trim());
    await sp.setBool("voiceOut", _voiceOut);
    await sp.setString("tasks", jsonEncode(_tasks));
  }

  Future<void> _initSpeechAndTts() async {
    try {
      await _speech.initialize(
        onStatus: (s) {
          if (s == "done" || s == "notListening") {
            if (mounted) setState(() => _listening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _listening = false);
        },
      );
      await _tts.setLanguage("hi-IN");
      await _tts.setSpeechRate(0.48);
    } catch (_) {}
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      return;
    }
    final ok = await _speech.initialize();
    if (!ok) return;
    setState(() {
      _listening = true;
      _liveWords = "";
    });
    await _speech.listen(
      localeId: "hi_IN",
      onResult: (r) {
        setState(() {
          _liveWords = r.recognizedWords;
          _inputCtrl.text = _liveWords;
        });
      },
    );
  }

  Future<void> _speak(String text) async {
    if (!_voiceOut) return;
    try {
      await _tts.stop();
      await _tts.speak(text.replaceAll(RegExp(r'[*#`_]'), ''));
    } catch (_) {}
  }

  Future<String> _callGemini(String prompt) async {
    if (_apiKey.trim().isEmpty) {
      throw Exception("Settings me Gemini API Key daalein.");
    }

    final models = <String>[];
    if (_model.trim().isNotEmpty) models.add(_model.trim());
    for (final m in _fallbackModels) {
      if (!models.contains(m)) models.add(m);
    }

    Exception? lastErr;

    for (final modelName in models) {
      final url = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=${_apiKey.trim()}",
      );
      final body = jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": prompt}
            ]
          }
        ],
        "generationConfig": {"temperature": 0.7}
      });

      for (int attempt = 1; attempt <= 2; attempt++) {
        try {
          final res = await http
              .post(url, headers: {"Content-Type": "application/json"}, body: body)
              .timeout(const Duration(seconds: 45));

          if (res.statusCode == 200) {
            final data = jsonDecode(res.body);
            final text = data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"] as String?;
            if (text != null && text.trim().isNotEmpty) return text.trim();
            throw Exception("Empty response from $modelName");
          }

          lastErr = Exception("HTTP ${res.statusCode} ($modelName): ${res.body}");

          if (res.statusCode == 503 || res.statusCode == 429) {
            await Future.delayed(Duration(seconds: 2 * attempt));
            continue;
          }
          break;
        } catch (e) {
          lastErr = Exception("$modelName failed: $e");
          if (attempt < 2) await Future.delayed(const Duration(seconds: 2));
        }
      }
    }

    throw lastErr ?? Exception("Saare Gemini models busy hain, thodi der baad try karein.");
  }

  Future<void> _runMeeting(String order) async {
    if (order.trim().isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _inputCtrl.clear();
      _liveWords = "";
      _meeting.add(ChatMsg("CEO (Aap)", "👑", order.trim(), true));
      _tasks.insert(0, {
        "task": order.trim(),
        "time": DateTime.now().toString().substring(0, 16),
        "status": "In Progress"
      });
    });
    _savePrefs();
    _scrollMeet();

    final teamDesc = _meetingTeam.map((a) => "${a.name} (${a.role}): ${a.tagline}").join("\n");
    final prompt = """
Tu Trinity Codeworks ki AI team hai. CEO ka order: "$order"
Team:
$teamDesc
Har member apne character me Hinglish me 2-3 lines me report de aur action step batae.
Strictly JSON array format me reply karo bina markdown:
[{"name":"Arya","text":"..."},{"name":"Vijay","text":"..."}]
""";

    try {
      final raw = await _callGemini(prompt);
      final cleaned = raw.replaceAll("```json", "").replaceAll("```", "").trim();
      final s = cleaned.indexOf("["), e = cleaned.lastIndexOf("]");

      List<dynamic> parsed = [];
      if (s != -1 && e != -1) {
        try {
          parsed = jsonDecode(cleaned.substring(s, e + 1)) as List;
        } catch (_) {
          parsed = [];
        }
      }
      if (parsed.isEmpty) {
        parsed = [
          {"name": "Arya", "text": cleaned}
        ];
      }

      for (final item in parsed) {
        final p = kAgents.firstWhere(
          (a) => a.name.toLowerCase() == (item["name"] ?? "").toString().toLowerCase(),
          orElse: () => kAgents[0],
        );
        final txt = (item["text"] ?? "").toString();
        if (txt.trim().isEmpty) continue;

        setState(() => _meeting.add(ChatMsg("${p.name} (${p.role})", p.emoji, txt, false)));
        _scrollMeet();
        await _speak("${p.name} bol raha hai: $txt");
        await Future.delayed(const Duration(milliseconds: 300));
      }
    } catch (err) {
      setState(() => _meeting.add(ChatMsg("System", "⚠️", "Error: $err", false)));
    } finally {
      setState(() => _busy = false);
      _scrollMeet();
    }
  }

  Future<void> _triggerGitHubAction(String goal) async {
    if (_pat.trim().isEmpty || _repo.trim().isEmpty) return;
    final uri = Uri.parse("https://api.github.com/repos/${_repo.trim()}/actions/workflows/daily_meeting.yml/dispatches");
    await http.post(
      uri,
      headers: {
        "Authorization": "Bearer ${_pat.trim()}",
        "Accept": "application/vnd.github+json",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"ref": "main", "inputs": {"ceo_goal": goal}}),
    );
  }

  void _scrollMeet() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (_meetScroll.hasClients) {
        _meetScroll.animateTo(
          _meetScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _bubble(ChatMsg m) {
    return Align(
      alignment: m.isCeo ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 310),
        decoration: BoxDecoration(
          color: m.isCeo ? const Color(0xFF6C5CE7) : const Color(0xFF1A2238),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("${m.emoji} ${m.sender}", style: const TextStyle(fontSize: 11, color: Colors.white70)),
            const SizedBox(height: 4),
            Text(m.text, style: const TextStyle(height: 1.35)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Office • Trinity"),
        actions: [
          IconButton(
            icon: Icon(_voiceOut ? Icons.volume_up : Icons.volume_off),
            onPressed: () {
              setState(() => _voiceOut = !_voiceOut);
              _savePrefs();
            },
          ),
          IconButton(icon: const Icon(Icons.settings), onPressed: _openSettings),
        ],
      ),
      body: _tab == 0 ? _buildMeeting() : (_tab == 1 ? _buildTeam() : _buildTasks()),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.groups), label: "Meeting"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "32 Team"),
          BottomNavigationBarItem(icon: Icon(Icons.task_alt), label: "Tasks"),
        ],
      ),
    );
  }

  Widget _buildMeeting() {
    return Column(
      children: [
        Expanded(
          child: _meeting.isEmpty
              ? const Center(
                  child: Text(
                    "CEO Sir, mic dabakar bolein ya task likhein.\nAgents character ke roop me report denge!",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60),
                  ),
                )
              : ListView.builder(
                  controller: _meetScroll,
                  padding: const EdgeInsets.all(10),
                  itemCount: _meeting.length,
                  itemBuilder: (_, i) => _bubble(_meeting[i]),
                ),
        ),
        if (_busy)
          const Padding(
            padding: EdgeInsets.all(6),
            child: Text("Team meeting chal rahi hai..."),
          ),
        Container(
          padding: const EdgeInsets.all(8),
          color: const Color(0xFF111827),
          child: Row(
            children: [
              FloatingActionButton.small(
                heroTag: "mic",
                backgroundColor: _listening ? Colors.red : const Color(0xFF00B894),
                onPressed: _toggleMic,
                child: Icon(_listening ? Icons.stop : Icons.mic),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  controller: _inputCtrl,
                  decoration: const InputDecoration(hintText: "CEO order likhein/bolen..."),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: Color(0xFF6C5CE7)),
                onPressed: () => _runMeeting(_inputCtrl.text),
              ),
              IconButton(
                icon: const Icon(Icons.cloud_upload, color: Color(0xFFFDCB6E)),
                onPressed: () => _triggerGitHubAction(
                  _inputCtrl.text.trim().isEmpty ? "10 clients lao" : _inputCtrl.text.trim(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTeam() {
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: kAgents.length,
      itemBuilder: (_, i) {
        final a = kAgents[i];
        return InkWell(
          onTap: () => _chatAgent(a),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2238),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: a.color),
            ),
            child: Row(
              children: [
                CircleAvatar(backgroundColor: a.color, child: Text(a.emoji)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        a.role,
                        style: const TextStyle(fontSize: 11, color: Colors.white70),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _chatAgent(AgentProfile a) {
    final ctrl = TextEditingController();
    final msgs = <ChatMsg>[];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF111827),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SizedBox(
            height: 450,
            child: Column(
              children: [
                ListTile(title: Text("${a.emoji} ${a.name}"), subtitle: Text(a.role)),
                const Divider(),
                Expanded(child: ListView(children: msgs.map((m) => _bubble(m)).toList())),
                Row(
                  children: [
                    Expanded(child: TextField(controller: ctrl, decoration: const InputDecoration(hintText: "Poochho..."))),
                    IconButton(
                      icon: const Icon(Icons.send, color: Color(0xFF6C5CE7)),
                      onPressed: () async {
                        final q = ctrl.text.trim();
                        if (q.isEmpty) return;
                        setS(() => msgs.add(ChatMsg("CEO", "👑", q, true)));
                        ctrl.clear();
                        try {
                          final ans = await _callGemini(
                            "Tu ${a.name} (${a.role}) hai. Tagline: ${a.tagline}. CEO ne poocha: '$q'. Hinglish me crisp actionable jawab de.",
                          );
                          setS(() => msgs.add(ChatMsg(a.name, a.emoji, ans, false)));
                          await _speak(ans);
                        } catch (e) {
                          setS(() => msgs.add(ChatMsg("Error", "⚠️", e.toString(), false)));
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

    Widget _buildTasks() {
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: _tasks.length,
      itemBuilder: (_, i) => Card(
        child: ListTile(
          leading: const Icon(Icons.task_alt, color: Color(0xFF00B894)),
          title: Text(_tasks[i]["task"] ?? ""),
          subtitle: Text(_tasks[i]["time"] ?? ""),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              setState(() => _tasks.removeAt(i));
              _savePrefs();
            },
          ),
        ),
      ),
    );
  }

  void _openSettings() {
    final k = TextEditingController(text: _apiKey);
    final m = TextEditingController(text: _model);
    final r = TextEditingController(text: _repo);
    final p = TextEditingController(text: _pat);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text("My Office Settings"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: k, obscureText: true, decoration: const InputDecoration(labelText: "Gemini API Key")),
              TextField(controller: m, decoration: const InputDecoration(labelText: "Model Name")),
              TextField(controller: r, decoration: const InputDecoration(labelText: "GitHub Repo (owner/repo)")),
              TextField(controller: p, obscureText: true, decoration: const InputDecoration(labelText: "GitHub PAT (Optional)")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              setState(() {
                _apiKey = k.text.trim();
                _model = m.text.trim();
                _repo = r.text.trim();
                _pat = p.text.trim();
              });
              await _savePrefs();
              Navigator.pop(ctx);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}
  
  
