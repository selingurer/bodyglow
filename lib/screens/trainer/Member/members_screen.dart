import 'package:flutter/material.dart';

import 'package:body_glow/models/app_user.dart';
import 'package:body_glow/services/user_service.dart';
import 'package:body_glow/widgets/app_colors.dart';
import 'package:body_glow/screens/trainer/Member/add_member_screen.dart';
import 'package:body_glow/screens/trainer/Member/member_dashboard_screen.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({
    super.key,
  });

  @override
  State<MembersScreen> createState() =>
      _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {

  final UserService userService = UserService();

  final TextEditingController searchController =
      TextEditingController();

  String search = "";
 bool showSearch = false;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.beige,

      appBar: AppBar(
        backgroundColor: AppColors.brown,
        title: const Text(
          "Üye Yönetimi",
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

Row(
  children: [

    Expanded(
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brown,
        ),

       onPressed: () {

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const AddMemberScreen(),
              ),
            );

            },

        icon: const Icon(
          Icons.person_add,
          color: Colors.white,
        ),

        label: const Text(
          "Üye Ekle",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),
    ),

    const SizedBox(width: 10),

    Expanded(
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
        ),

        onPressed: () {
          setState(() {
            showSearch = !showSearch;
          });
        },

        icon: const Icon(
          Icons.search,
          color: Colors.white,
        ),

        label: const Text(
          "Üye Ara",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),
    ),

  ],
),

const SizedBox(height: 15),

if(showSearch)
  TextField(
    controller: searchController,

    decoration: InputDecoration(
      hintText: "Üye ara...",
      prefixIcon:
          const Icon(Icons.search),

      filled: true,
      fillColor: Colors.white,

      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(15),

        borderSide:
            BorderSide.none,
      ),
    ),

    onChanged: (value) {
      setState(() {
        search =
            value.toLowerCase();
      });
    },
  ),

const SizedBox(height: 15),

            Expanded(
              child: FutureBuilder<AppUser?>(

                future:
                    userService.getCurrentUserOnce(),

                builder:
                    (context,userSnapshot) {

                  if(userSnapshot.connectionState ==
                      ConnectionState.waiting){

                    return const Center(
                      child:
                      CircularProgressIndicator(),
                    );
                  }


                  final currentUser =
                      userSnapshot.data;


                  if(currentUser == null){

                    return const Center(
                      child:
                      Text(
                        "Kullanıcı bulunamadı",
                      ),
                    );
                  }


                  return StreamBuilder<List<AppUser>>(

                    stream:
                        userService
                            .streamTrainerMembers(
                              currentUser.authUid,
                            ),

                    builder:
                        (context,snapshot){


                      if(snapshot.connectionState ==
                          ConnectionState.waiting){

                        return const Center(
                          child:
                          CircularProgressIndicator(),
                        );
                      }


                      if(snapshot.hasError){

                        return Center(
                          child:
                          Text(
                            snapshot.error.toString(),
                          ),
                        );
                      }


                      final members =
                          snapshot.data ?? [];


                      final filtered =
                          members.where((member){

                        final name =
                            "${member.firstName} ${member.lastName}"
                                .toLowerCase();

                        final phone =
                            (member.userPhone ?? "")
                                .toLowerCase();


                        return name.contains(search) ||
                            phone.contains(search);

                      }).toList();


                      if(filtered.isEmpty){

                        return const Center(
                          child:
                          Text(
                            "Üye bulunamadı",
                          ),
                        );
                      }


                      return ListView.builder(

                        itemCount:
                            filtered.length,


                        itemBuilder:
                            (context,index){

                          final member =
                              filtered[index];


                          return Card(

                            color:
                                AppColors.lightBeige,

                            margin:
                                const EdgeInsets.only(
                                  bottom: 10,
                                ),

                            shape:
                                RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(15),
                                ),


                            child: ListTile(

                              leading:
                                  const CircleAvatar(
                                    child:
                                    Icon(
                                      Icons.person,
                                    ),
                                  ),


                              title:
                                  Text(
                                    "${member.firstName} ${member.lastName}",

                                    style:
                                    const TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),


                              subtitle:
                                  Text(
                                    member.userPhone ?? "",
                                  ),


                              trailing:
                                  const Icon(
                                    Icons.arrow_forward_ios,
                                    size: 16,
                                  ),


                              onTap: () {

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MemberDashboardScreen(userId: member.authUid),
                                  ),
                                );

                              },

                            ),

                          );

                        },

                      );

                    },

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