import 'package:flutter/material.dart';

import 'package:body_glow/widgets/app_colors.dart';
import 'package:body_glow/services/member_service.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({
    super.key,
  });

  @override
  State<AddMemberScreen> createState() =>
      _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final MemberService memberService =
      MemberService();

  bool loading = false;


  Future<void> saveMember() async {

    setState(() {
      loading = true;
    });

    try {

      await memberService.createMember(
        firstName: firstNameController.text,
        lastName: lastNameController.text,
        phone: phoneController.text,
        email: emailController.text,
        password: passwordController.text,
      );


      if(mounted){

        Navigator.pop(context);

        ScaffoldMessenger.of(context)
            .showSnackBar(
              const SnackBar(
                content:
                    Text(
                      "Üye başarıyla eklendi",
                    ),
              ),
            );
      }


    }catch(e){

      if(mounted){

        ScaffoldMessenger.of(context)
            .showSnackBar(
              SnackBar(
                content:
                    Text(
                      e.toString(),
                    ),
              ),
            );

      }

    }


    if(mounted){

      setState(() {
        loading = false;
      });

    }

  }


  Widget input(
    String title,
    TextEditingController controller,
  ){

    return Padding(
      padding:
          const EdgeInsets.only(bottom:12),

      child: TextField(

        controller: controller,

        decoration: InputDecoration(

          labelText: title,

          filled: true,

          fillColor:
              Colors.white,

          border:
              OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(12),

                borderSide:
                    BorderSide.none,
              ),

        ),

      ),
    );

  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          AppColors.beige,

      appBar: AppBar(

        backgroundColor:
            AppColors.brown,

        title:
            const Text(
              "Üye Ekle",
            ),

        centerTitle:
            true,

      ),

      body: SingleChildScrollView(

        padding:
            const EdgeInsets.all(16),

        child: Column(

          children: [

            input(
              "Ad",
              firstNameController,
            ),

            input(
              "Soyad",
              lastNameController,
            ),

            input(
              "Telefon",
              phoneController,
            ),

            input(
              "E-posta",
              emailController,
            ),

            input(
              "Şifre",
              passwordController,
            ),

            const SizedBox(height:20),

            SizedBox(

              width:
                  double.infinity,

              child:
              ElevatedButton(

                style:
                ElevatedButton.styleFrom(

                  backgroundColor:
                      AppColors.brown,

                ),

                onPressed:
                    loading
                    ? null
                    : saveMember,

                child:

                loading

                ? const CircularProgressIndicator(
                    color: Colors.white,
                  )

                : const Text(
                    "Üyeyi Kaydet",
                    style:
                    TextStyle(
                      color:
                          Colors.white,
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