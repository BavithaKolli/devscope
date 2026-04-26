import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: GitHubPage(),
    );
  }
}

class GitHubPage extends StatefulWidget {
  @override
  _GitHubPageState createState() => _GitHubPageState();
}

class _GitHubPageState extends State<GitHubPage> {
  TextEditingController controller = TextEditingController();
  Map user = {};
  List repos = [];
  bool loading = false;

  Future fetchData(String username) async {
    setState(() => loading = true);

    final userRes = await http.get(
      Uri.parse('https://api.github.com/users/$username'),
    );

    final repoRes = await http.get(
      Uri.parse('https://api.github.com/users/$username/repos'),
    );

    if (userRes.statusCode == 200 && repoRes.statusCode == 200) {
      setState(() {
        user = jsonDecode(userRes.body);
        repos = jsonDecode(repoRes.body);
        loading = false;
      });
    } else {
      setState(() {
        user = {};
        repos = [];
        loading = false;
      });
    }
  }

  // 🔹 Compact Stat Card
  Widget statCard(String title, String value) {
    return Card(
      color: Colors.grey[850],
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
            SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 Repo Card
  Widget repoCard(repo) {
    return Card(
      color: Colors.grey[900],
      child: ListTile(
        title: Text(repo['name']),
        subtitle: Text(repo['language'] ?? "Unknown"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, size: 16, color: Colors.amber),
            SizedBox(width: 4),
            Text("${repo['stargazers_count']}"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("DevScope"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            // 🔍 Search
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: "Enter GitHub username",
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),

            ElevatedButton(
              onPressed: () => fetchData(controller.text),
              child: Text("Analyze"),
            ),

            SizedBox(height: 20),

            if (loading) CircularProgressIndicator(),

            if (user.isNotEmpty && !loading) ...[
              // 👤 Profile Card
              Card(
                color: Colors.grey[900],
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage:
                            NetworkImage(user['avatar_url']),
                      ),
                      SizedBox(height: 10),
                      Text(
                        user['name'] ?? "",
                        style: TextStyle(fontSize: 18),
                      ),
                      Text(user['bio'] ?? ""),
                      SizedBox(height: 5),
                      Text(
                        user['location'] ?? "",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20),

              // 📊 Stats Grid (Compact)
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.3,
                children: [
                  statCard("Followers", "${user['followers']}"),
                  statCard("Following", "${user['following']}"),
                  statCard("Repos", "${user['public_repos']}"),
                  statCard("Gists", "${user['public_gists']}"),
                ],
              ),

              SizedBox(height: 20),

              // 📦 Repo Section
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Top Repositories",
                  style: TextStyle(fontSize: 18),
                ),
              ),

              SizedBox(height: 10),

              ListView.builder(
                itemCount: repos.length > 6 ? 6 : repos.length,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return repoCard(repos[index]);
                },
              ),
            ]
          ],
        ),
      ),
    );
  }
}