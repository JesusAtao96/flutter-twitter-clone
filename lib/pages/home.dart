import 'package:demo/models/tweet.dart';
import 'package:demo/pages/create.dart';
import 'package:demo/pages/settings.dart';
import 'package:demo/providers/tweet_provider.dart';
import 'package:demo/providers/user_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Home extends ConsumerWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    LocalUser currentUser = ref.watch(userProvider);
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(4.0),
          child: Container(color: Colors.black12, height: 1),
        ),
        title: const Image(
          image: AssetImage('assets/twitter_blue.png'),
          height: 30,
        ),
        leading: Builder(
          builder: (context) {
            return GestureDetector(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: CircleAvatar(
                  backgroundImage: NetworkImage(currentUser.user.profilePic),
                ),
              ),
            );
          },
        ),
      ),
      body: ref
          .watch(feedProvider)
          .when(
            data: (List<Tweet> tweets) {
              return ListView.separated(
                separatorBuilder: (context, index) =>
                    const Divider(color: Colors.black, thickness: 0.1),
                itemCount: tweets.length,
                itemBuilder: (context, index) {
                  Tweet tweet = tweets[index];
                  return ListTile(
                    leading: CircleAvatar(
                      foregroundImage: NetworkImage(tweet.profilePic),
                    ),
                    title: Text(
                      tweet.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      tweet.tweet,
                      style: const TextStyle(fontSize: 16, color: Colors.black),
                    ),
                  );
                },
              );
            },
            error: (err, stackTrace) => Center(child: Text("Error: $err")),
            loading: () {
              return const Center(child: CircularProgressIndicator());
            },
          ),
      drawer: Drawer(
        child: Column(
          children: [
            Image.network(currentUser.user.profilePic),
            ListTile(
              title: Text(
                "Hello, ${currentUser.user.name}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            ListTile(
              title: Text("Settings"),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (context) => Settings()));
              },
            ),
            ListTile(
              title: Text("Sign Out"),
              onTap: () {
                FirebaseAuth.instance.signOut();
                ref.read(userProvider.notifier).logout();
              },
            ),
            /* UserAccountsDrawerHeader(
              accountName: Text(currentUser.user.name),
              accountEmail: Text(currentUser.user.email),
              currentAccountPicture: CircleAvatar(
                backgroundImage: NetworkImage(currentUser.user.profilePic),
              ),
            ), */
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => CreateTweet()));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
