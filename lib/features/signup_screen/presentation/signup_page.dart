import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mask_input_formatter/mask_input_formatter.dart';
import 'package:tempogo/core/routes/routes.dart';
import 'package:tempogo/core/routes/routes_generator.dart';
import 'package:tempogo/core/utils/color.dart';
import 'package:tempogo/core/utils/helper.dart';
import 'package:tempogo/core/utils/path.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/core/utils/string.dart';
import 'package:tempogo/features/signup_screen/bloc/signup_bloc.dart';
import 'package:tempogo/features/signup_screen/bloc/signup_event.dart';
import 'package:tempogo/features/signup_screen/bloc/signup_state.dart';
import 'package:tempogo/features/signup_screen/model/signup_request_model.dart';
import 'package:tempogo/shared_widgets/custom_button.dart';
import 'package:tempogo/shared_widgets/custom_text.dart';
import 'package:tempogo/shared_widgets/custom_textformfield.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final CustomController customController = CustomController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          color: white,
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          child: SingleChildScrollView(
            child: BlocConsumer<SignupBloc, SignupState>(
              builder: (context, state) {
                if (state.page == 0) {
                  return chooseUser(context);
                } else if (state.page == 1 && state.userType == "PASSENGER") {
                  return PassengerSignup(context, customController, _formKey);
                } else if (state.page == 1 && state.userType == "RIDER") {
                  return RiderSignup(context, customController, _formKey);
                }
                return SizedBox();
              },
              listener: (context, state) {
                if (state.status == StatusUtil.success) {
                  displaySnackBar(state.message!, context);
                  RoutesGenerator.navigateToPageWithoutStack(
                    context,
                    Routes.loginRoutes,
                  );
                } else if (state.imgUploadStatus == StatusUtil.success) {
                  displaySnackBar(state.message!, context);
                } else if (state.status == StatusUtil.error ||
                    state.imgUploadStatus == StatusUtil.error) {
                  displayErrorSnackBar(state.message!, context);
                } else if (state.status == StatusUtil.loading ||
                    state.imgUploadStatus == StatusUtil.loading) {
                  backdropfilter(context, MediaQuery.of(context).size.height);
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}

Widget chooseUser(BuildContext context) {
  List<String> userTypeList = ["PASSENGER", "RIDER"];
  List<String> paraList = ["I want to ride.", "I want to drive."];
  List<IconData> iconList = [Icons.person_outline, Icons.local_taxi_outlined];
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
    child: Column(
      children: [
        AppName(),
        CustomText(
          text: "Join TempoGo",
          fontFamily: subHead,
          fontSize: 24,
          letterSpacing: 1.5,
          fontWeight: FontWeight.bold,
          color: primary,
        ),
        SizedBox(height: 10),
        CustomText(
          text: "Select how you'd like to use the app to get started.",
          fontFamily: subHead,
          fontSize: 16,
          letterSpacing: 1.5,
          wordSpacing: 1,
          fontWeight: FontWeight.bold,
          color: secondary,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 20),
        BlocBuilder<SignupBloc, SignupState>(
          builder: (context, state) => SizedBox(
            height: MediaQuery.of(context).size.height * 0.4,
            child: ListView.builder(
              itemCount: userTypeList.length,
              itemBuilder: (context, index) => GestureDetector(
                onTap: () {
                  context.read<SignupBloc>().add(
                    ChooseUserTypeEvent(selectedIndex: index),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: state.selectedIndex == index
                        ? const Color.fromARGB(28, 54, 37, 205)
                        : white,
                    border: Border.all(
                      width: 2,
                      color: state.selectedIndex == index ? primary : neutral,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: state.selectedIndex == index
                              ? primary
                              : const Color.fromARGB(105, 158, 158, 158),
                          child: Icon(
                            iconList[index],
                            color: state.selectedIndex == index
                                ? white
                                : primary,
                            size: 35,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: userTypeList[index],
                                fontFamily: para,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                              const SizedBox(height: 10),
                              CustomText(
                                text: paraList[index],
                                fontFamily: para,
                                color: secondary,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ],
                          ),
                        ),
                        Visibility(
                          visible: state.selectedIndex == index,
                          child: Icon(Icons.verified, color: primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        SizedBox(height: 25),
        BlocBuilder<SignupBloc, SignupState>(
          builder: (context, state) => CustomButton(
            onPressed: () {
              context.read<SignupBloc>().add(
                ChooseUserTypeEvent(
                  userType: userTypeList[state.selectedIndex!],
                ),
              );
              context.read<SignupBloc>().add(UpdateUiEvent(page: state.page));
            },
            btnName: continuebtn,
            textColor: white,
            fontSize: 22,
            height: 60,
            width: MediaQuery.of(context).size.width,
            backgroundColor: primary,
            radius: 30,
          ),
        ),
        SizedBox(height: 35),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomText(
              text: alreadyHaveAcc,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: neutral,
              fontFamily: 'Oxygen',
            ),
            SizedBox(width: 10),
            GestureDetector(
              onTap: () {
                RoutesGenerator.navigateToPage(context, Routes.loginRoutes);
              },
              child: CustomText(
                text: loginbtn,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primary,
                fontFamily: 'Oxygen',
              ),
            ),
          ],
        ),
        SizedBox(height: 100),
      ],
    ),
  );
}

// Passenger Signup
Widget PassengerSignup(
  BuildContext context,
  CustomController customController,
  GlobalKey<FormState> _formKey,
) {
  return Column(
    children: [
      HeroSection(context),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              SizedBox(height: 15),
              CustomTextFormField(
                controller: customController.nameController,
                prefixIcon: Icon(Icons.person_outline, color: secondary),
                labelText: "Full Name",
                validator: (name) {
                  if (name!.isEmpty) {
                    return "Please provide full name.";
                  }
                  return null;
                },
                fillColor: Color.fromARGB(76, 120, 118, 129),
                filled: true,
              ),
              SizedBox(height: 15),
              CustomTextFormField(
                controller: customController.addressController,
                prefixIcon: Icon(Icons.location_on_outlined, color: secondary),
                labelText: "Home Address",
                validator: (address) {
                  if (address!.isEmpty) {
                    return "Please provide address.";
                  }
                  return null;
                },
                fillColor: Color.fromARGB(76, 120, 118, 129),
                filled: true,
              ),
              SizedBox(height: 15),
              CustomTextFormField(
                controller: customController.phoneController,
                inputFormatters: [InputFormatter.phoneFormatter],
                prefixIcon: Icon(Icons.call_outlined, color: secondary),
                labelText: "Phone Number",
                validator: (phone) {
                  if (phone!.isEmpty) {
                    return "Please phone number.";
                  }
                  return null;
                },
                fillColor: Color.fromARGB(76, 120, 118, 129),
                filled: true,
              ),
              SizedBox(height: 15),
              CustomTextFormField(
                controller: customController.emailController,
                prefixIcon: Icon(Icons.email_outlined, color: secondary),
                labelText: "Email Address",
                validator: (email) {
                  if (email!.isEmpty) {
                    return "Please provide email address.";
                  }
                  return null;
                },
                fillColor: Color.fromARGB(76, 120, 118, 129),
                filled: true,
              ),
              SizedBox(height: 15),
              BlocBuilder<SignupBloc, SignupState>(
                builder: (context, state) => CustomTextFormField(
                  controller: customController.passwordController,
                  obscureText: state.isVisible!,
                  labelText: passwordField,
                  prefixIcon: Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () {
                      context.read<SignupBloc>().add(
                        PasswordVisibilityEventButton(
                          state.isVisible! ? false : true,
                        ),
                      );
                    },
                    icon: Icon(
                      state.isVisible == false
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                  fillColor: Color.fromARGB(76, 120, 118, 129),
                  filled: true,
                  validator: (password) {
                    if (password!.isEmpty) {
                      return passwordErr;
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(height: 15),
              BlocBuilder<SignupBloc, SignupState>(
                builder: (context, state) {
                  return CustomTextFormField(
                    controller: customController.confirmPasswordController,
                    obscureText: state.isVisible!,
                    labelText: confirmPasswordField,
                    prefixIcon: Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        context.read<SignupBloc>().add(
                          PasswordVisibilityEventButton(
                            state.isVisible! ? false : true,
                          ),
                        );
                      },
                      icon: Icon(
                        state.isVisible == false
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                    validator: (confirmPassword) {
                      if (confirmPassword == null || confirmPassword.isEmpty) {
                        return "Please confirm your password.";
                      }
                      if (customController.passwordController.text !=
                          confirmPassword) {
                        return "Passwords do not match";
                      }
                      return null;
                    },

                    fillColor: Color.fromARGB(76, 120, 118, 129),
                    filled: true,
                  );
                },
              ),
              SizedBox(height: 15),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  BlocBuilder<SignupBloc, SignupState>(
                    builder: (context, state) => Checkbox(
                      value: state.isChecked,
                      onChanged: (bool? check) {
                        context.read<SignupBloc>().add(CheckBoxEvent(check));
                      },
                    ),
                  ),
                  Expanded(
                    child: RichText(
                      textAlign: TextAlign.left,
                      text: TextSpan(
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                        ),
                        children: [
                          const TextSpan(
                            text:
                                "By creating an account, you agree to Tempo's ",
                          ),
                          WidgetSpan(
                            child: GestureDetector(
                              onTap: () {
                                // Navigate to Terms page
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text("Terms of Service"),
                                      content: const Text(
                                        "Here you can show your Terms of Service details...",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          child: const Text("Close"),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              child: Text(
                                "Terms of Service",
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const TextSpan(text: " and "),
                          WidgetSpan(
                            child: GestureDetector(
                              onTap: () {
                                // Navigate to Privacy page
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text("Terms of Service"),
                                      content: const Text(
                                        "Here you can show your Terms of Service details...",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          child: const Text("Close"),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              child: Text(
                                "Privacy Policy",
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const TextSpan(text: "."),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15),
              BlocBuilder<SignupBloc, SignupState>(
                builder: (context, state) => CustomButton(
                  onPressed: state.isChecked!
                      ? () {
                          if (_formKey.currentState!.validate()) {
                            context.read<SignupBloc>().add(
                              CreateAccountButton(
                                SignupRequestModel(
                                  fullName:
                                      customController.nameController.text,
                                  address:
                                      customController.addressController.text,
                                  phoneNumber: int.parse(
                                    customController.phoneController.text,
                                  ),
                                  email: customController.emailController.text,
                                  password:
                                      customController.passwordController.text,
                                  role: "PASSENGER",
                                ),
                              ),
                            );
                          }
                        }
                      : null,
                  btnName: "Create Account",
                  backgroundColor: state.isChecked! ? primary : secondary,
                  textColor: state.isChecked! ? white : neutral,
                  radius: 30,
                  height: 60,
                  width: MediaQuery.of(context).size.width,
                  fontSize: 20,
                ),
              ),

              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomText(text: alreadyHaveAcc),
                  SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      RoutesGenerator.navigateToPage(
                        context,
                        Routes.loginRoutes,
                      );
                    },
                    child: CustomText(
                      text: loginbtn,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

// Rider Signup
Widget RiderSignup(
  BuildContext context,
  CustomController customController,
  GlobalKey<FormState> _formKey,
) {
  return Column(
    children: [
      HeroSection(context),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              SizedBox(height: 15),
              Align(
                alignment: Alignment.centerLeft,
                child: CustomText(
                  text: "Personal Details",
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
              SizedBox(height: 10),
              CustomTextFormField(
                controller: customController.nameController,
                prefixIcon: Icon(Icons.person_outline, color: secondary),
                labelText: "Full Name",
                validator: (name) {
                  if (name!.isEmpty) {
                    return "Please provide full name.";
                  }
                  return null;
                },
                fillColor: Color.fromARGB(76, 120, 118, 129),
                filled: true,
              ),
              SizedBox(height: 15),
              CustomTextFormField(
                controller: customController.addressController,
                prefixIcon: Icon(Icons.location_on_outlined, color: secondary),
                labelText: "Home Address",
                validator: (address) {
                  if (address!.isEmpty) {
                    return "Please provide address.";
                  }
                  return null;
                },
                fillColor: Color.fromARGB(76, 120, 118, 129),
                filled: true,
              ),
              SizedBox(height: 15),
              CustomTextFormField(
                controller: customController.phoneController,
                inputFormatters: [InputFormatter.phoneFormatter],
                prefixIcon: Icon(Icons.call_outlined, color: secondary),
                labelText: "Phone Number",
                validator: (phone) {
                  if (phone!.isEmpty) {
                    return "Please phone number.";
                  }
                  return null;
                },
                fillColor: Color.fromARGB(76, 120, 118, 129),
                filled: true,
              ),
              SizedBox(height: 15),
              CustomTextFormField(
                controller: customController.emailController,
                prefixIcon: Icon(Icons.email_outlined, color: secondary),
                labelText: "Email Address",
                validator: (email) {
                  if (email!.isEmpty) {
                    return "Please provide email address.";
                  }
                  return null;
                },
                fillColor: Color.fromARGB(76, 120, 118, 129),
                filled: true,
              ),
              SizedBox(height: 15),
              BlocBuilder<SignupBloc, SignupState>(
                builder: (context, state) => CustomTextFormField(
                  controller: customController.passwordController,
                  obscureText: state.isVisible!,
                  labelText: passwordField,
                  prefixIcon: Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () {
                      context.read<SignupBloc>().add(
                        PasswordVisibilityEventButton(
                          state.isVisible! ? false : true,
                        ),
                      );
                    },
                    icon: Icon(
                      state.isVisible == false
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                  validator: (password) {
                    if (password!.isEmpty) {
                      return passwordErr;
                    }
                    return null;
                  },
                  fillColor: Color.fromARGB(76, 120, 118, 129),
                  filled: true,
                ),
              ),
              SizedBox(height: 15),
              BlocBuilder<SignupBloc, SignupState>(
                builder: (context, state) {
                  return CustomTextFormField(
                    controller: customController.confirmPasswordController,
                    obscureText: state.isVisible!,
                    labelText: confirmPasswordField,
                    prefixIcon: Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        context.read<SignupBloc>().add(
                          PasswordVisibilityEventButton(
                            state.isVisible! ? false : true,
                          ),
                        );
                      },
                      icon: Icon(
                        state.isVisible == false
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                    validator: (confirmPassword) {
                      if (confirmPassword == null || confirmPassword.isEmpty) {
                        return "Please confirm your password.";
                      }
                      if (customController.passwordController.text !=
                          confirmPassword) {
                        return "Passwords do not match";
                      }
                      return null;
                    },

                    fillColor: Color.fromARGB(76, 120, 118, 129),
                    filled: true,
                  );
                },
              ),
              SizedBox(height: 15),
              Align(
                alignment: Alignment.centerLeft,
                child: CustomText(
                  text: "Vehicle & Identity",
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
              SizedBox(height: 10),
              CustomTextFormField(
                controller: customController.govIdController,
                inputFormatters: [InputFormatter.citizenFormatter],
                prefixIcon: Icon(Icons.badge_outlined, color: secondary),
                labelText: "Government ID Number",
                validator: (govId) {
                  if (govId!.isEmpty) {
                    return "Please provide Government ID number.";
                  }
                  return null;
                },
                fillColor: Color.fromARGB(76, 120, 118, 129),
                filled: true,
              ),
              SizedBox(height: 15),
              CustomTextFormField(
                controller: customController.plateNoController,
                inputFormatters: [InputFormatter.plateFormatter],
                prefixIcon: Icon(
                  Icons.confirmation_num_outlined,
                  color: secondary,
                ),
                labelText: "Tempo Plate Number",
                validator: (plateNo) {
                  if (plateNo!.isEmpty) {
                    return "Please provide Tempo Plate Number.";
                  }
                  return null;
                },
                fillColor: Color.fromARGB(76, 120, 118, 129),
                filled: true,
              ),
              SizedBox(height: 15),
              Align(
                alignment: Alignment.centerLeft,
                child: CustomText(
                  text: "Required Documnets",
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
              SizedBox(height: 10),
              Container(
                width: MediaQuery.of(context).size.width,
                height: 150,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(76, 120, 118, 129),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: BlocBuilder<SignupBloc, SignupState>(
                  builder: (context, state) {
                    if (state.imgUrl == null) {
                      return Center(
                        // centers the avatar
                        child: GestureDetector(
                          onTap: () {
                            context.read<SignupBloc>().add(AddImageButton());
                          },
                          child: CircleAvatar(
                            radius: 40, // controls size directly
                            backgroundColor: const Color.fromARGB(
                              70,
                              158,
                              158,
                              158,
                            ),
                            child: Icon(
                              Icons.add_a_photo_outlined,
                              color: primary,
                              fontWeight: FontWeight.w500,
                              size: 30,
                            ),
                          ),
                        ),
                      );
                    } else if (state.imgUrl!.isNotEmpty) {
                      SignupRequestModel(govIdUrl: state.imgUrl!);
                      return Image.network(state.imgUrl!, fit: BoxFit.contain);
                    } else {
                      return SizedBox();
                    }
                  },
                ),
              ),
              SizedBox(height: 15),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  BlocBuilder<SignupBloc, SignupState>(
                    builder: (context, state) => Checkbox(
                      value: state.isChecked,
                      onChanged: (bool? check) {
                        context.read<SignupBloc>().add(CheckBoxEvent(check));
                      },
                    ),
                  ),
                  Expanded(
                    child: RichText(
                      textAlign: TextAlign.left,
                      text: TextSpan(
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                        ),
                        children: [
                          const TextSpan(
                            text:
                                "By creating an account, you agree to Tempo's ",
                          ),
                          WidgetSpan(
                            child: GestureDetector(
                              onTap: () {
                                // Navigate to Terms page
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text("Terms of Service"),
                                      content: const Text(
                                        "Here you can show your Terms of Service details...",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          child: const Text("Close"),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              child: Text(
                                "Terms of Service",
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const TextSpan(text: " and "),
                          WidgetSpan(
                            child: GestureDetector(
                              onTap: () {
                                // Navigate to Privacy page
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text("Terms of Service"),
                                      content: const Text(
                                        "Here you can show your Terms of Service details...",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          child: const Text("Close"),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              child: Text(
                                "Privacy Policy",
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const TextSpan(text: "."),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15),
              BlocBuilder<SignupBloc, SignupState>(
                builder: (context, state) => CustomButton(
                  onPressed: state.isChecked!
                      ? () {
                          if (_formKey.currentState!.validate()) {
                            context.read<SignupBloc>().add(
                              CreateAccountButton(
                                SignupRequestModel(
                                  fullName:
                                      customController.nameController.text,
                                  address:
                                      customController.addressController.text,
                                  phoneNumber: int.parse(
                                    customController.phoneController.text,
                                  ),
                                  email: customController.emailController.text,
                                  password:
                                      customController.passwordController.text,
                                  governmentIdNumber:
                                      customController.govIdController.text,
                                  tempoPlateNumber:
                                      customController.plateNoController.text,
                                  role: "RIDER",
                                ),
                              ),
                            );
                          }
                        }
                      : null,
                  btnName: "Create Account",
                  backgroundColor: state.isChecked! ? primary : secondary,
                  textColor: state.isChecked! ? white : neutral,
                  radius: 30,
                  height: 60,
                  width: MediaQuery.of(context).size.width,
                  fontSize: 20,
                ),
              ),
              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomText(text: alreadyHaveAcc),
                  SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      RoutesGenerator.navigateToPage(
                        context,
                        Routes.loginRoutes,
                      );
                    },
                    child: CustomText(
                      text: loginbtn,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

Widget HeroSection(BuildContext context) {
  return Stack(
    children: [
      Image.asset(
        heroImg,
        fit: BoxFit.contain,
        width: MediaQuery.of(context).size.width,
      ),
      Positioned(
        bottom: 0,
        child: Container(
          height: 80,
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.4),
                blurRadius: 15,
                spreadRadius: 5,
                offset: Offset(5, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomText(
                  text: "Join TempoGo",
                  fontFamily: para,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  letterSpacing: 1,
                ),
                CustomText(
                  text: "Your reliable ride, ready when you are.",
                  fontFamily: para,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  letterSpacing: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class CustomController {
  final TextEditingController nameController;
  final TextEditingController addressController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final TextEditingController govIdController;
  final TextEditingController plateNoController;

  CustomController({
    TextEditingController? nameController,
    TextEditingController? addressController,
    TextEditingController? phoneController,
    TextEditingController? emailController,
    TextEditingController? passwordController,
    TextEditingController? confirmPasswordController,
    TextEditingController? govIdController,
    TextEditingController? plateNoController,
  }) : nameController = nameController ?? TextEditingController(),
       addressController = addressController ?? TextEditingController(),
       phoneController = phoneController ?? TextEditingController(),
       emailController = emailController ?? TextEditingController(),
       passwordController = passwordController ?? TextEditingController(),
       confirmPasswordController =
           confirmPasswordController ?? TextEditingController(),
       govIdController = govIdController ?? TextEditingController(),
       plateNoController = plateNoController ?? TextEditingController();
}

class InputFormatter {
  static final MaskInputFormatter citizenFormatter = MaskInputFormatter(
    mask: '##-##-##-#####',
  );
  static final MaskInputFormatter phoneFormatter = MaskInputFormatter(
    mask: '##########',
  );
  static final MaskInputFormatter plateFormatter = MaskInputFormatter(
    mask: '',
    textAllCaps: true,
  );
}
