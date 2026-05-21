import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
 const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  bool isDarkMode = false;

  void toggleTheme() {

    setState(() {

      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      debugShowCheckedModeBanner: false,

      title: 'IPL Predictor',

      theme: isDarkMode

          ? ThemeData.dark().copyWith(

              scaffoldBackgroundColor: Color(0xFF0F172A),

              cardColor: Color(0xFF1E293B),

              appBarTheme: AppBarTheme(
                backgroundColor: Color(0xFF1E293B),
              ),

              inputDecorationTheme: InputDecorationTheme(

                filled: true,

                fillColor: Color(0xFF334155),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            )

          : ThemeData(

              primarySwatch: Colors.deepPurple,

              scaffoldBackgroundColor: Color(0xFFF5F5F5),

              inputDecorationTheme: InputDecorationTheme(

                filled: true,

                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

      home: WelcomeScreen(
  toggleTheme: toggleTheme,
  isDarkMode: isDarkMode,
),
    );
  }
}

class WelcomeScreen extends StatelessWidget {

  final VoidCallback toggleTheme;

  final bool isDarkMode;

  const WelcomeScreen({
    super.key,
    required this.toggleTheme,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        width: double.infinity,

        decoration: BoxDecoration(

          gradient: LinearGradient(

            colors: isDarkMode
                ? [
                    Color(0xFF0F172A),
                    Color(0xFF1E293B),
                  ]
                : [
                    Colors.deepPurple.shade200,
                    Colors.white,
                  ],

            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Icon(
              Icons.sports_cricket,
              size: 120,
              color: Colors.orange,
            ),

            SizedBox(height: 20),

            Text(

              "IPL Run Predictor",

              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: isDarkMode
                    ? Colors.white
                    : Colors.black,
              ),
            ),

            SizedBox(height: 15),

            Text(

              "Predict Player Performance with AI",

              style: TextStyle(
                fontSize: 18,
                color: isDarkMode
                    ? Colors.white70
                    : Colors.black54,
              ),
            ),

            SizedBox(height: 50),

            ElevatedButton(

              style: ElevatedButton.styleFrom(

                padding: EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 18,
                ),

                backgroundColor: Colors.orange,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),

              onPressed: () {

                Navigator.push(

                  context,

                  MaterialPageRoute(

                    builder: (context) => HomeScreen(
                      toggleTheme: toggleTheme,
                      isDarkMode: isDarkMode,
                    ),
                  ),
                );
              },

              child: Text(

                "Start Prediction",

                style: TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- HOME SCREEN ----------------
class HomeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;

  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.toggleTheme,
    required this.isDarkMode,
  });

  @override
  State<HomeScreen> createState() => _InputScreenState();
}

// ---------------- INPUT SCREEN ----------------
class InputScreen extends StatefulWidget {
  @override
  _InputScreenState createState() => _InputScreenState();
}

class _InputScreenState extends State<HomeScreen> {
  String playerName = "";

  String selectedTeam = "RCB";
  String selectedOpponent = "MI";
  String selectedVenue = "Wankhede";
  bool isLoading = false;

  TextEditingController meanRunsController = TextEditingController();
  TextEditingController boundaryPctController = TextEditingController();
  TextEditingController strikeRateController = TextEditingController();
  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
    ),
  );
}

  List<String> teams = [
    "RCB", "MI", "CSK", "KKR", "RR", "DC", "PBKS", "GT", "LSG", "SRH"
  ];

  List<String> venues = [
    "Wankhede", "Chinnaswamy", "Eden Gardens", "Chepauk", "Arun Jaitley"
  ];

  Future<Map<String, dynamic>> fetchPrediction() async {

  var url = Uri.parse(
    "http://127.0.0.1:8000/predict",
  );

  final response = await http.post(
    url,

    headers: {
      "Content-Type": "application/json",
    },

    body: jsonEncode({

      "player": playerName,

      "team": selectedTeam,

      "opponent": selectedOpponent,

      "venue": selectedVenue,

      "mean_runs":
          double.tryParse(meanRunsController.text) ?? 0,

      "boundary_pct":
          double.tryParse(boundaryPctController.text) ?? 0,

      "strike_rate":
          double.tryParse(strikeRateController.text) ?? 0,
    }),
  );

  print("Status Code: ${response.statusCode}");
  print("Response Body: ${response.body}");

  final data = jsonDecode(response.body);

  if (data["success"] == true) {

    return {

      "prediction": data["predicted_runs"],

      "player": data["player"],

      "team": selectedTeam,

      "opponent": selectedOpponent,

      "explanation": data["explanation"],
    };
  }

  else {

    throw Exception(data["error"]);
  }
}

  Future<void> getPrediction() async {

  Navigator.push(
    context,

    MaterialPageRoute(

      builder: (context) => LoadingScreen(
        predictionFuture: fetchPrediction(),
      ),
    ),
  );

}

  @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.grey[100],
    appBar: AppBar(

  title: Text("IPL Predictor"),

  actions: [

    IconButton(

      onPressed: widget.toggleTheme,

      icon: Icon(

        widget.isDarkMode
            ? Icons.light_mode
            : Icons.dark_mode,
      ),
    ),
  ],
),
    body: SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [

              // 🔥 HEADER
              Text(
                "🏏 IPL Run Predictor",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),

              SizedBox(height: 8),

              Text(
                "Predict player performance instantly",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),

              SizedBox(height: 20),

              // 🔹 Player Name
              TextField(
                decoration: InputDecoration(
                  labelText: "Player Name",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onChanged: (value) {
                  playerName = value;
                },
              ),

              SizedBox(height: 15),

              // 🔹 Player Team
              DropdownButtonFormField<String>(
                value: selectedTeam,
                decoration: InputDecoration(
                  labelText: "Player Team",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: teams.map((team) {
                  return DropdownMenuItem(
                    value: team,
                    child: Text(team),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedTeam = value!;
                  });
                },
              ),

              SizedBox(height: 15),

              // 🔹 Opponent Team
              DropdownButtonFormField<String>(
                value: selectedOpponent,
                decoration: InputDecoration(
                  labelText: "Opponent Team",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: teams.map((team) {
                  return DropdownMenuItem(
                    value: team,
                    child: Text(team),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedOpponent = value!;
                  });
                },
              ),

              SizedBox(height: 15),

              // 🔹 Venue
              DropdownButtonFormField<String>(
                value: selectedVenue,
                decoration: InputDecoration(
                  labelText: "Venue",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: venues.map((venue) {
                  return DropdownMenuItem(
                    value: venue,
                    child: Text(venue),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedVenue = value!;
                  });
                },
              ),

              SizedBox(height: 20),

              // 🔹 Mean Runs
              TextField(
                controller: meanRunsController,
                decoration: InputDecoration(
                  labelText: "Mean Runs (Last 5 Matches)",
                  prefixIcon: Icon(Icons.bar_chart),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),

              SizedBox(height: 15),

              // 🔹 Boundary %
              TextField(
                controller: boundaryPctController,
                decoration: InputDecoration(
                  labelText: "Boundary Percentage (0 to 1)",
                  prefixIcon: Icon(Icons.sports_cricket),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),

              SizedBox(height: 15),

              // 🔹 Strike Rate
              TextField(
                controller: strikeRateController,
                decoration: InputDecoration(
                  labelText: "Strike Rate",
                  prefixIcon: Icon(Icons.speed),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),

              SizedBox(height: 20),

              // 🔥 Predict Button
              isLoading
                  ? Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: Colors.deepPurple,
                        ),
                        onPressed: () {
                          getPrediction();
                        },
                        child: Text(
                          "Predict Runs",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    ),
  );
}
}

// ---------------- RESULT SCREEN ----------------
class ResultScreen extends StatelessWidget {
  final double prediction;
  final String player;
  final String team;
  final String opponent;
  final List explanation;

  ResultScreen(this.prediction, this.player, this.team, this.opponent, this.explanation);
  // Adding  Image section 
  Future<String?> fetchPlayerImage(String player) async {

  final url =
      "https://en.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(player)}";

  try {

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);

      return data["thumbnail"]?["source"];
    }

  } catch (e) {
    print(e);
  }

  return null;
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Prediction Result")),
      body: Center(
  child: Card(
    elevation: 8,
    margin: EdgeInsets.all(20),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          FutureBuilder<String?>(

            future: fetchPlayerImage(player),
            builder: (context, snapshot) {
    if (snapshot.connectionState ==
        ConnectionState.waiting) {

      return CircularProgressIndicator();
    }

    if (snapshot.hasData && snapshot.data != null) {

      return CircleAvatar(
        radius: 50,
        backgroundImage:
            NetworkImage(snapshot.data!),
      );
    }

    return CircleAvatar(
      radius: 50,
      child: Icon(Icons.person),
    );
  },
),

SizedBox(height: 15),

          // 🔹 Player Name
          Text(
            player,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 8),

          // 🔹 Match Info
          Text(
            "$team vs $opponent",
            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
          ),

          SizedBox(height: 20),

          // 🔹 Label
          Text(
            "Predicted Runs",
            style: TextStyle(fontSize: 16),
          ),

          SizedBox(height: 10),

          // 🔥 BIG NUMBER
          Text(
            prediction.toStringAsFixed(1),
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),

          SizedBox(height: 20),

          // 🔹 Insights Title
          Text(
            "Insights",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 10),

          // 🔹 Explanation List
          ...explanation.map((e) => Padding(
                padding: EdgeInsets.symmetric(vertical: 2),
                child: Text("• $e"),
              )),

        ],
      ),
    ),
  ),
),
    );
  }
}

class LoadingScreen extends StatefulWidget {

  final Future<Map<String, dynamic>> predictionFuture;

  const LoadingScreen({super.key, required this.predictionFuture});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {

  @override
  void initState() {
    super.initState();
    loadPrediction();
  }

  void loadPrediction() async {

   // wait for BOTH:
  // prediction + minimum 10 seconds

  final results = await Future.wait([

    widget.predictionFuture,

    Future.delayed(Duration(seconds: 4)),
  ]);

  final result = results[0] as Map<String, dynamic>;

  Navigator.pushReplacement(
    context,

    MaterialPageRoute(
      builder: (context) => ResultScreen(
        result["prediction"],
        result["player"],
        result["team"],
        result["opponent"],
        result["explanation"],
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {

    return Scaffold(
       body: Container(

      width: double.infinity,

      decoration: BoxDecoration(

        gradient: LinearGradient(

          colors: [
            Color(0xFF0F172A),
            Color(0xFF1E3A8A),
            Color(0xFF312E81),
          ],

          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),

      child: Center(

        child: Container(

          margin: EdgeInsets.all(20),

          padding: EdgeInsets.all(30),

          decoration: BoxDecoration(

            color: Colors.white.withOpacity(0.08),

            borderRadius: BorderRadius.circular(24),

            border: Border.all(
              color: Colors.white24,
            ),
          ),

          child: Column(

            mainAxisSize: MainAxisSize.min,

            children: [

              Image.network(
                "https://cdn-icons-png.flaticon.com/512/857/857455.png",
                height: 140,
              ),

              SizedBox(height: 25),

              Text(

                "Analyzing Match Data",

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),

              SizedBox(height: 12),

              Text(

                "AI is predicting player performance...",

                textAlign: TextAlign.center,

                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),

              SizedBox(height: 35),

              CircularProgressIndicator(
                color: Colors.orange,
                strokeWidth: 5,
              ),

              SizedBox(height: 25),

              Text(

                "Loading Insights...",

                style: TextStyle(
                  color: Colors.orangeAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
}