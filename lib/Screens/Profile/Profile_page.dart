import 'package:flutter/material.dart';
import 'package:trendz_merchant/widgets/profile/user_details.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 40,
              ),
              IconButton(
                  onPressed: () => {Navigator.pop(context)},
                  icon: const Icon(Icons.arrow_back_ios_new)),
              const SizedBox(
                height: 30,
              ),
              Column(
                children: [
                  CircleAvatar(
                    radius: 85,
                    child: Image.asset(
                      "lib/assets/images/logo.png",
                      width: 200,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Mohammed Thanis",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Text(
                    "Description ",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  const UserDetails(
                    name: "Name",
                    value: "Mohammed Thanis",
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  const UserDetails(
                    name: "Phone",
                    value: "+94763075074",
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  const UserDetails(
                    name: "Email",
                    value: "thanis@gmail.com",
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
