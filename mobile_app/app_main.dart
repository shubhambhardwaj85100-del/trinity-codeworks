import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AgentProfile {
  final String name;
  final String role;
  final String tagline;
  final String emoji;
  final Color color;
  const AgentProfile(this.name, this.role, this.tagline, this.emoji, this.color);
}

const List<AgentProfile> kAgents = [
  AgentProfile("Arya", "Chief Orchestrator", "Goal todo aur team coordinate karo", "🧠", Color(0xFF6C5CE7)),
  AgentProfile("Vikram", "Chief-of-Staff", "Planning, priority aur reports", "📋", Color(0xFF0984E3)),
  AgentProfile("Meera", "Supervisor & Auditor", "Quality aur dedication audit", "🔍", Color(0xFF00B894)),
  AgentProfile("Arjun", "Lead Architect", "Software/website architecture", "🏗️", Color(0xFFE17055)),
  AgentProfile("Kabir", "Backend Engineer", "APIs aur database", "⚙️", Color(0xFF00CEC9)),
  AgentProfile("Rohan", "Frontend Dev", "Responsive UI code", "💻", Color(0xFF74B9FF)),
  AgentProfile("Dev", "Cloning Expert", "Open-source clone & license check", "🍴", Color(0xFFA29BFE)),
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
        cardColor: const Color(0xFF1A2238),
        colorScheme: const ColorScheme.dark(primary: Color(0xFF6C5CE7), secondary: Color(0xFF00B894)),
      ),
      home: const OfficeHome(),
    );
  }
}

class ChatMsg {
  final String sender;
  final String emoji;
  final String text;
  final bool isCeo;
  final DateTime time;
  ChatMsg(this.sender, this.emoji, this.text, this.isCeo) : time = DateTime.now();
}

class OfficeHome extends StatefulWidget {
  const OfficeHome({super.key});
  @override
  State<OfficeHome> createState() => _OfficeHomeState();
}

class _OfficeHomeState extends State<OfficeHome> {
  int _tab = 0;
  String _apiKey = "";
  String _model = "gemini-3.8-flash";
  String _repo = "shubhambhardwaj85100-del/trinity-codeworks";
  String _pat = "";
  bool _voiceOut = true;
  bool _busy = false;

  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _listening = false;
  String _liveWords = "";

  final TextEditingController _inputCtrl = TextEditingController();
  final List<ChatMsg> _meeting = [];
  final List<Map<String, String>> _tasks = [];
  final ScrollController _meetScroll = ScrollController();

  final List<AgentProfile> _meetingTeam = [
    kAgents[0], kAgents[1], kAgents[2], kAgents[30], kAgents[31],
  ];

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    _initSpeechAndTts();
  }

  Future<void> _loadPrefs() async {
    final sp = await SharedPreferences.getInstance();
    setState(() {
      _apiKey = sp.getString("apiKey") ?? "";
      _model = sp.getString("model") ?? "gemini-3.8-flash";
      _repo = sp.getString("repo") ?? _repo;
      _pat = sp.getString("pat") ?? "";
      _voiceOut = sp.getBool("voiceOut") ?? true;
      final savedTasks = sp.getString("tasks");
      if (savedTasks != null) {
        final list = jsonDecode(savedTasks) as List;
        _tasks.addAll(list.map((e) => Map<String, String>.from(e)));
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
          if (s == "done" || s == "notListening") setState(() => _listening = false);
        },
        onError: (_) => setState(() => _listening = false),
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
    if (!ok) {
      _snack("Mic permission chahiye. Phone settings se allow karein.");
      return;
    }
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

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  // Gemini API call with 503 retry
  Future<String> _callGemini(String prompt) async {
    if (_apiKey.trim().isEmpty) {
      throw Exception("Pehle Settings me Gemini API Key daalein.");
    }
    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/${_model.trim()}:generateContent?key=${_apiKey.trim()}",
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

    Exception? lastErr;
    for (int i = 1; i <= 4; i++) {
      try {
        final res = await http
            .post(url, headers: {"Content-Type": "application/json"}, body: body)
            .timeout(const Duration(seconds: 60));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          final text = data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"] as String?;
          if (text != null && text.trim().isNotEmpty) return text.trim();
          throw Exception("Empty response from Gemini");
        } else {
          lastErr = Exception("HTTP ${res.statusCode}: ${res.body}");
          if (res.statusCode == 503 || res.statusCode == 429) {
            await Future.delayed(Duration(seconds: 3 * i));
            continue;
          }
          throw lastErr;
        }
      } catch (e) {
        lastErr = Exception(e.toString());
        if (i < 4) await Future.delayed(Duration(seconds: 3 * i));
      }
    }
    throw lastErr ?? Exception("Gemini busy hai, thodi der baad try karein.");
  }

  Future<void> _runMeeting(String ceoOrder) async {
    if (ceoOrder.trim().isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _inputCtrl.clear();
      _liveWords = "";
      _meeting.add(ChatMsg("CEO (Aap)", "👑", ceoOrder.trim(), true));
      _tasks.insert(0, {
        "task": ceoOrder.trim(),
        "time": DateTime.now().toString().substring(0, 16),
        "status": "In Progress"
      });
    });
    _savePrefs();
    _scrollMeet();

    final teamDesc = _meetingTeam
        .map((a) => "${a.name} (${a.role}): ${a.tagline}")
        .join("\n");

    final prompt = """
Tu Trinity Codeworks ki AI team hai. CEO ka order: "$ceoOrder"
Team members:
$teamDesc

Har member apne character me Hinglish me 2-3 crisp lines me apna vichar/report de aur ek useful action step batae.
Aur last me Meera dedication audit kare.
Strictly JSON array format me reply karo, bina markdown:
[{"name":"Arya","text":"..."},{"name":"Vijay","text":"..."}]
""";

    try {
      final raw = await _callGemini(prompt);
      final cleaned = raw.replaceAll("```json", "").replaceAll("```", "").trim();
      final start = cleaned.indexOf("[");
      final end = cleaned.lastIndexOf("]");
      List<dynamic> parsed = [];
      if (start != -1 && end != -1) {
        parsed = jsonDecode(cleaned.substring(start, end + 1)) as List;
      }
      if (parsed.isEmpty) {
        parsed = [
          {
            "name": "Arya",
            "text": cleaned,
          }
        ];
      }
      for (final item in parsed) {
        final name = (item["name"] ?? "Arya").toString();
        final text = (item["text"] ?? "").toString();
        final profile = kAgents.firstWhere(
          (a) => a.name.toLowerCase() == name.toLowerCase(),
          orElse: () => kAgents[0],
        );
        setState(() {
          _meeting.add(ChatMsg("${profile.name} (${profile.role})", profile.emoji, text, false));
        });
        _scrollMeet();
        await _speak("${profile.name} bol raha hai: $text");
        await Future.delayed(const Duration(milliseconds: 400));
      }
    } catch (e) {
      setState(() {
        _meeting.add(ChatMsg("System", "⚠️", "Error: $e", false));
      });
    } finally {
      setState(() => _busy = false);
      _scrollMeet();
    }
  }

  Future<void> _chatWithAgent(AgentProfile agent) async {
    final ctrl = TextEditingController();
    final msgs = <ChatMsg>[];
    setState(() => _busy = false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF111827),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setSheet) {
          Future<void> send(String q) async {
            if (q.trim().isEmpty) return;
            msgs.add(ChatMsg("CEO", "👑", q.trim(), true));
            ctrl.clear();
            setSheet(() {});
            final prompt = """
Tu ${agent.name} hai, Trinity Codeworks me ${agent.role}. Tagline: ${agent.tagline}.
CEO ne poocha: "$q"
Dedication ke saath Hinglish me crisp aur actionable jawab de. Free tools hi suggest kar.
""";
            try {
              final ans = await _callGemini(prompt);
              msgs.add(ChatMsg("${agent.name} (${agent.role})", agent.emoji, ans, false));
              setSheet(() {});
              await _speak(ans);
            } catch (e) {
              msgs.add(ChatMsg("Error", "⚠️", e.toString(), false));
              setSheet(() {});
            }
          }

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 12,
              right: 12,
              top: 12,
            ),
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.72,
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: agent.color,
                        child: Text(agent.emoji, style: const TextStyle(fontSize: 20)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(agent.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                            Text(agent.role, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      )
                    ],
                  ),
                  const Divider(),
                  Expanded(
                    child: ListView.builder(
                      itemCount: msgs.length,
                      itemBuilder: (_, i) => _bubble(msgs[i]),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          decoration: InputDecoration(
                            hintText: "${agent.name} se poochho...",
                            filled: true,
                            fillColor: const Color(0xFF1A2238),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onSubmitted: send,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send, color: Color(0xFF6C5CE7)),
                        onPressed: () => send(ctrl.text),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  Future<void> _triggerGitHubAction(String goal) async {
    if (_pat.trim().isEmpty || _repo.trim().isEmpty) {
      _snack("Settings me GitHub PAT aur Repo daalein.");
      return;
    }
    setState(() => _busy = true);
    try {
      final uri = Uri.parse(
        "https://api.github.com/repos/${_repo.trim()}/actions/workflows/daily_meeting.yml/dispatches",
      );
      final res = await http.post(
        uri,
        headers: {
          "Authorization": "Bearer ${_pat.trim()}",
          "Accept": "application/vnd.github+json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "ref": "main",
          "inputs": {"ceo_goal": goal}
        }),
      );
      if (res.statusCode == 204) {
        _snack("✅ Cloud Team trigger ho gayi! GitHub Actions me report aayegi.");
      } else {
        _snack("GitHub error ${res.statusCode}: ${res.body}");
      }
    } catch (e) {
      _snack("Error: $e");
    } finally {
      setState(() => _busy = false);
    }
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

  void _openSettings() {
    final keyCtrl = TextEditingController(text: _apiKey);
    final modelCtrl = TextEditingController(text: _model);
    final repoCtrl = TextEditingController(text: _repo);
    final patCtrl = TextEditingController(text: _pat);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("My Office Settings"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: keyCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Gemini API Key",
                  hintText: "Google AI Studio ki free key",
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: modelCtrl,
                decoration: const InputDecoration(labelText: "Model Name"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: repoCtrl,
                decoration: const InputDecoration(labelText: "GitHub Repo (owner/repo)"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: patCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "GitHub PAT (Optional cloud trigger ke liye)",
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text("Agents ki awaaz sunai de (TTS)"),
                value: _voiceOut,
                onChanged: (v) => setState(() => _voiceOut = v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _apiKey = keyCtrl.text.trim();
                _model = modelCtrl.text.trim();
                _repo = repoCtrl.text.trim();
                _pat = patCtrl.text.trim();
              });
              _savePrefs();
              Navigator.pop(ctx);
              _snack("Settings save ho gayi ✅");
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget _bubble(ChatMsg m) {
    final align = m.isCeo ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bg = m.isCeo ? const Color(0xFF6C5CE7) : const Color(0xFF1A2238);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Row(
            mainAxisAlignment: m.isCeo ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              Text("${m.emoji} ${m.sender}", style: const TextStyle(fontSize: 11, color: Colors.white60)),
            ],
          ),
          const SizedBox(height: 3),
          Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              col
