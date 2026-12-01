import 'package:dio/dio.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_section.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/widgets/customer_contact_phones.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_button_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_loader_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_textfield_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/models/signup_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/enums/from_page.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/controllers/profile_contrroller.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/domain/models/profile_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/helper/image_size_checker.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProfileScreen1 extends StatefulWidget {
  final bool formVerification;
  const ProfileScreen1({super.key, this.formVerification = false});

  @override
  State<ProfileScreen1> createState() => _ProfileScreen1State();
}

class _ProfileScreen1State extends State<ProfileScreen1> {
  final FocusNode _fNameFocus = FocusNode();
  final FocusNode _lNameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _addressFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool isMailChanged = false;
  bool isPhoneChanged = false;

  bool _photoLoading = false;
  ProfileModel? _loadedProfile;

  Future<void> _choose() async {
    if (_photoLoading) return;
    final profile = context.read<ProfileController>();
    final auth = context.read<AuthController>();
    final token = auth.getUserToken();
    final ar = Directionality.of(context) == TextDirection.rtl;
    setState(() => _photoLoading = true);
    try {
      final picked = await ImageValidationHelper.validateAndPickImage(
        source: ImageSource.gallery,
        context: context,
        maxHeight: 4096,
        maxWidth: 4096,
      );
      if (!mounted || picked == null || auth.getUserToken() != token) return;
      final bytes = await picked.readAsBytes();
      if (!mounted || auth.getUserToken() != token) return;
      await di.sl<DioClient>().post('/api/v1/customer/profile-image', data: FormData.fromMap({
        'image': MultipartFile.fromBytes(bytes, filename: picked.name),
      }));
      if (!mounted || auth.getUserToken() != token) return;
      await profile.getUserInfo(context);
    } catch (_) {
      if (mounted) {
        showCustomSnackBarWidget(
          ar ? 'تعذّر حفظ الصورة. حاول تاني.' : 'Could not save the photo. Try again.',
          context,
          snackBarType: SnackBarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _photoLoading = false);
    }
  }

  bool _hasPhoto(ProfileModel? info) {
    final path = info?.imageFullUrl?.path;
    return path != null && path.isNotEmpty && !path.endsWith('/def.png') && !path.endsWith('/null');
  }

  final phoneToolTipKey = GlobalKey<State<Tooltip>>();
  final emailToolTipKey = GlobalKey<State<Tooltip>>();

  Future<void> _updateUserAccount() async {
    String firstName = _firstNameController.text.trim();
    String lastName = _lastNameController.text.trim();
    String phoneNumber = _phoneController.text.trim();
    String password = _passwordController.text.trim();
    String confirmPassword = _confirmPasswordController.text.trim();

    if(Provider.of<ProfileController>(context, listen: false).userInfoModel!.fName == _firstNameController.text
       && Provider.of<ProfileController>(context, listen: false).userInfoModel!.lName == _lastNameController.text
       && Provider.of<ProfileController>(context, listen: false).userInfoModel!.phone == _phoneController.text
       && Provider.of<ProfileController>(context, listen: false).userInfoModel!.email == _emailController.text
       && _passwordController.text.isEmpty && _confirmPasswordController.text.isEmpty
    ) {
      showCustomSnackBarWidget(getTranslated('change_something_to_update', context), context, snackBarType: SnackBarType.warning);
    } else if (firstName.isEmpty) {
      showCustomSnackBarWidget(getTranslated('first_name_is_required', context), context, snackBarType: SnackBarType.warning);
    } else if(lastName.isEmpty) {
      showCustomSnackBarWidget(getTranslated('last_name_is_required', context), context, snackBarType: SnackBarType.warning);
    } else if (phoneNumber.isEmpty) {
      showCustomSnackBarWidget(getTranslated('phone_must_be_required', context), context, snackBarType: SnackBarType.warning);
    } else if((password.isNotEmpty && password.length < 8) || (confirmPassword.isNotEmpty && confirmPassword.length < 8)) {
      showCustomSnackBarWidget(getTranslated('minimum_password_is_8_character', context), context, snackBarType: SnackBarType.warning);
    } else if (password.isNotEmpty && _currentPasswordController.text.isEmpty) {
      showCustomSnackBarWidget('أدخل كلمة المرور الحالية لتغييرها.', context, snackBarType: SnackBarType.warning);
    } else if(password != confirmPassword) {
      showCustomSnackBarWidget(getTranslated('confirm_password_not_matched', context), context, snackBarType: SnackBarType.warning);
    }

    else {
      ProfileModel updateUserInfoModel = Provider.of<ProfileController>(context, listen: false).userInfoModel!;
      updateUserInfoModel.method = 'put';
      updateUserInfoModel.fName = _firstNameController.text;
      updateUserInfoModel.lName = _lastNameController.text;
      updateUserInfoModel.phone = _phoneController.text;
      updateUserInfoModel.email = _emailController.text;
      String pass = _passwordController.text;
      updateUserInfoModel.currentPassword = _currentPasswordController.text;

      await Provider.of<ProfileController>(context, listen: false).updateUserInfo(
        updateUserInfoModel, pass, null, Provider.of<AuthController>(context, listen: false).getUserToken(),
      ).then((response) {
        if(response.isSuccess) {
          Provider.of<ProfileController>(Get.context!, listen: false).getUserInfo(Get.context!);
          showCustomSnackBarWidget(getTranslated('profile_info_updated_successfully', Get.context!), Get.context!, snackBarType: SnackBarType.success);
          _passwordController.clear();
          _currentPasswordController.clear();
          _confirmPasswordController.clear();
          setState(() {});
        } else {
          showCustomSnackBarWidget(response.message??'', Get.context!, snackBarType: SnackBarType.error);
        }
      });
    }
  }

  @override
  void dispose() {
    for (final controller in [_firstNameController, _lastNameController,
      _emailController, _phoneController, _passwordController,
      _currentPasswordController, _confirmPasswordController]) {
      controller.dispose();
    }
    for (final focus in [_fNameFocus, _lNameFocus, _emailFocus, _phoneFocus,
      _addressFocus, _passwordFocus, _confirmPasswordFocus]) {
      focus.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final splashProvider = Provider.of<SplashController>(context, listen: false);
    final config = splashProvider.configModel;

    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) async{
        if(widget.formVerification) {
          RouterHelper.getDashboardRoute(action: RouteAction.pushNamedAndRemoveUntil);
        } else {
          return;
        }
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: getTranslated('profile', context),
          onBackPressed: () {
            if(Navigator.of(context).canPop()){
              Navigator.of(context).pop();
            }else{
              RouterHelper.getDashboardRoute(action: RouteAction.pushNamedAndRemoveUntil);
            }
          },
        ),
        body: Consumer<AuthController>(
          builder: (context,authController,_) {
            return Consumer<ProfileController>(
              builder: (context,profile,_) {
                final info = profile.userInfoModel;
                if (!identical(info, _loadedProfile)) {
                  if (_loadedProfile?.fName == _firstNameController.text || _loadedProfile == null) {
                    _firstNameController.text = info?.fName ?? '';
                  }
                  if (_loadedProfile?.lName == _lastNameController.text || _loadedProfile == null) {
                    _lastNameController.text = info?.lName ?? '';
                  }
                  if (_loadedProfile?.email == _emailController.text || _loadedProfile == null) {
                    _emailController.text = info?.email ?? '';
                  }
                  if (_loadedProfile?.phone == _phoneController.text || _loadedProfile == null) {
                    _phoneController.text = info?.phone ?? '';
                  }
                  _loadedProfile = info;
                }
                final ar = Directionality.of(context) == TextDirection.rtl;
                final memberSince = DateTime.tryParse(info?.createdAt ?? '')?.toLocal();
                return profile.userInfoModel != null ?  Column(children: [
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(top: SigmaCare.space16),
                      children: [
                        // Photo, name and customer number, like the account card.
                        Center(
                          child: Semantics(
                            button: true,
                            label: ar ? 'تغيير الصورة الشخصية' : 'Change profile photo',
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: _photoLoading ? null : _choose,
                              child: SizedBox(
                                width: 96, height: 96,
                                child: Stack(clipBehavior: Clip.none, children: [
                                  Container(
                                    width: 96, height: 96,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: SigmaCare.primaryLight,
                                      border: Border.all(color: SigmaCare.primary.withValues(alpha: .25), width: 2),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    alignment: Alignment.center,
                                    child: _hasPhoto(info)
                                        ? CustomImageWidget(
                                            image: info!.imageFullUrl!.path!,
                                            height: 96, width: 96, fit: BoxFit.cover)
                                        : const Icon(Icons.person_rounded, size: 52, color: SigmaCare.primary),
                                  ),
                                  if (_photoLoading)
                                    const Positioned.fill(child: Center(child: CircularProgressIndicator())),
                                  PositionedDirectional(
                                    end: 0, bottom: 0,
                                    child: Container(
                                      width: 30, height: 30,
                                      decoration: BoxDecoration(
                                        color: SigmaCare.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                      child: const Icon(Icons.photo_camera_rounded, size: 15, color: Colors.white),
                                    ),
                                  ),
                                ]),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: SigmaCare.space12),
                        Text('${info?.fName ?? ''} ${info?.lName ?? ''}'.trim(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: SigmaCare.ink)),
                        if (info?.accountNumber != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6, bottom: SigmaCare.space8),
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: SigmaCare.primaryLight,
                                  borderRadius: BorderRadius.circular(SigmaCare.radiusPill),
                                ),
                                child: Text('${getTranslated('customer_number', context)!}  \u2066${info!.accountNumber!}\u2069',
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: SigmaCare.primary)),
                              ),
                            ),
                          ),
                        const SizedBox(height: SigmaCare.space12),
                        SigmaSection(title: ar ? 'الحساب' : 'Account', children: [
                          SigmaMenuTile(
                            icon: authController.accountSuspended ? Icons.pause_circle_outline : SigmaIcons.shieldCheck,
                            color: authController.accountSuspended ? SigmaCare.warning : SigmaCare.success,
                            title: ar ? 'حالة الحساب' : 'Account status',
                            subtitle: authController.accountSuspended ? (ar ? 'معلّق' : 'Suspended') : (ar ? 'نشط' : 'Active'),
                          ),
                          if (memberSince != null)
                            SigmaMenuTile(
                              icon: SigmaIcons.calendarCheck,
                              title: ar ? 'عضو منذ' : 'Member since',
                              subtitle: MaterialLocalizations.of(context).formatShortDate(memberSince),
                            ),
                          SigmaMenuTile(
                            icon: SigmaIcons.geoAlt,
                            title: ar ? 'العناوين المحفوظة' : 'Saved addresses',
                            onTap: () => RouterHelper.getAddressListScreen(action: RouteAction.push),
                          ),
                        ]),
                        SigmaSection(
                          title: ar ? 'البيانات الشخصية' : 'Personal details',
                          padding: const EdgeInsets.all(SigmaCare.space16),
                          children: [
                            CustomTextFieldWidget(
                                labelText: getTranslated('first_name', context),
                                inputType: TextInputType.name,
                                focusNode: _fNameFocus,
                                nextFocus: _lNameFocus,
                                hintText: profile.userInfoModel?.fName ?? '',
                                controller: _firstNameController),
                            const SizedBox(height: Dimensions.paddingSizeLarge),
                            CustomTextFieldWidget(
                                labelText: getTranslated('last_name', context),
                                inputType: TextInputType.name,
                                focusNode: _lNameFocus,
                                nextFocus: _emailFocus,
                                hintText: profile.userInfoModel?.lName,
                                controller: _lastNameController),
                            const SizedBox(height: Dimensions.paddingSizeLarge),
                            // One email per account.
                            CustomTextFieldWidget(
                              isEnabled: config?.customerVerification?.email == 0 || profile.userInfoModel?.emailVerifiedAt == null,
                              labelText: getTranslated('email', context),
                              inputType: TextInputType.emailAddress,
                              focusNode: _emailFocus,
                              nextFocus: _phoneFocus,
                              hintText: profile.userInfoModel?.email ?? '',
                              controller: _emailController,
                              isToolTipSuffix: (isMailChanged || (config?.customerVerification?.email == 0)) ? false : true,
                              suffixIcon: (isMailChanged || (config?.customerVerification?.email == 0)) ? null : (config?.customerVerification?.email == 1 && profile.userInfoModel?.emailVerifiedAt == null) ? Images.notVerifiedSvg : Images.verifiedSvg,
                              toolTipMessage: (config?.customerVerification?.email == 1 && profile.userInfoModel?.emailVerifiedAt == null) ? getTranslated('email_not_verified', context)! : '',
                              toolTipKey: emailToolTipKey,
                              suffixOnTap: () {
                                if(profile.userInfoModel?.emailVerifiedAt == null) {
                                  SignUpModel signUpModel = SignUpModel(
                                    email: _emailController.text.trim(),
                                  );
                                  authController.sendVerificationCode(config!, signUpModel, type: 'email', fromPage: FromPage.profile);
                                }
                              },
                              onChanged: (value) {
                                if(profile.userInfoModel?.email != value) {
                                  setState(() => isMailChanged = true);
                                } else if(isMailChanged && profile.userInfoModel?.email == value){
                                  setState(() => isMailChanged = false);
                                }
                              },
                            ),
                          ],
                        ),
                        SigmaSection(
                          title: ar ? 'أرقام الموبايل' : 'Mobile numbers',
                          padding: const EdgeInsets.fromLTRB(SigmaCare.space16, SigmaCare.space16, SigmaCare.space16, 0),
                          children: [
                            CustomTextFieldWidget(
                              isEnabled: true,
                              labelText: ar ? 'الرقم الأساسي' : 'Main number',
                              inputType: TextInputType.phone,
                              focusNode: _phoneFocus,
                              hintText: profile.userInfoModel?.phone ?? "",
                              nextFocus: _addressFocus,
                              controller: _phoneController,
                              toolTipKey: phoneToolTipKey,
                              isToolTipSuffix: (isPhoneChanged  || (config?.customerVerification?.phone == 0)) ? false : true,
                              toolTipMessage: (profile.userInfoModel?.isPhoneVerified == 0 && config?.customerVerification?.phone == 1) ? getTranslated('phone_number_not_verified', context)! : '',
                              suffixIcon:  (isPhoneChanged   || (config?.customerVerification?.phone == 0)) ? null : config?.customerVerification?.phone == 1 && profile.userInfoModel?.isPhoneVerified == 0 ? Images.notVerifiedSvg : Images.verifiedSvg,
                              suffixOnTap: () {
                                if(profile.userInfoModel?.isPhoneVerified == 0) {
                                  final configModel = Provider.of<SplashController>(context, listen : false).configModel;
                                  SignUpModel signUpModel = SignUpModel(
                                    phone : _phoneController.text.trim(),
                                  );
                                  authController.sendVerificationCode(configModel!, signUpModel, type: 'phone', fromPage: FromPage.profile);
                                }
                              },
                              isAmount: true,
                              onChanged: (value) {
                                if(profile.userInfoModel?.phone != value) {
                                  setState(() => isPhoneChanged = true);
                                } else if(isPhoneChanged && profile.userInfoModel?.phone == value){
                                  setState(() => isPhoneChanged = false);
                                }
                              },
                            ),
                            // Extra contact numbers (login always uses the main one).
                            const CustomerContactPhones(),
                          ],
                        ),
                        SigmaSection(
                          title: ar ? 'تغيير كلمة المرور' : 'Change password',
                          padding: const EdgeInsets.all(SigmaCare.space16),
                          children: [
                            CustomTextFieldWidget(isPassword:true,labelText: ar ? 'كلمة المرور الحالية' : 'Current password',controller:_currentPasswordController),
                            const SizedBox(height: Dimensions.paddingSizeLarge),
                            CustomTextFieldWidget(
                                isPassword: true,
                                labelText: getTranslated('password', context),
                                hintText: getTranslated('enter_7_plus_character', context),
                                controller: _passwordController,
                                focusNode: _passwordFocus,
                                nextFocus: _confirmPasswordFocus,
                                inputAction: TextInputAction.next),
                            const SizedBox(height: Dimensions.paddingSizeLarge),
                            CustomTextFieldWidget(
                                labelText: getTranslated('confirm_password', context),
                                hintText: getTranslated('enter_7_plus_character', context),
                                isPassword: true,
                                controller: _confirmPasswordController,
                                focusNode: _confirmPasswordFocus,
                                inputAction : TextInputAction.done),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.marginSizeLarge, vertical: Dimensions.marginSizeSmall),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      border: const Border(top: BorderSide(color: SigmaCare.subtleBorder)),
                    ),
                    child: SafeArea(
                      top: false,
                      child: !profile.isLoading ?
                      CustomButton(onTap: _updateUserAccount, buttonText: getTranslated('update_profile', context)) :
                      Center(child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                      )),
                    ),
                  ),
                ]) : CustomLoaderWidget(height: MediaQuery.sizeOf(context).height);
              }
            );
          }
        ),
      ),
    );
  }
}
