import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/fonts.dart';
import 'package:khesht/utils/responsive.dart';

class AppTheme {

  //تم ها
  static ThemeData lightTheme(BuildContext context) {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: AppColors.primaryColor,
      fontFamily:AppFonts.yekan,
      progressIndicatorTheme: ProgressIndicatorThemeData(
      color: AppColors.primaryColor, // رنگ نوار پیشرفت
      linearTrackColor: AppColors.primaryColor.withOpacity(0.3), // رنگ زمینه نوار
    ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          //foregroundColor: MaterialStateProperty.all<Color>(AppColors.textPrimary), // رنگ متن
        ),
      ),
      textTheme: TextTheme(
        titleLarge: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w900),
        titleMedium: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
        titleSmall: TextStyle(fontSize: 12.sp,fontWeight: FontWeight.w400),

        bodyLarge: TextStyle(fontSize: 12.sp),
        bodyMedium: TextStyle(fontSize: 10.sp),
        bodySmall: TextStyle(fontSize: 10.sp),

        labelLarge: TextStyle(fontSize: 10.sp),
        labelMedium: TextStyle(fontSize: 8.sp),
        labelSmall: TextStyle(fontSize: 6.sp),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: AppColors.primaryColor),
      navigationBarTheme:  NavigationBarThemeData(
        indicatorColor: AppColors.primaryColor.withOpacity(0.4),
        labelTextStyle:  MaterialStateProperty.all(TextStyle(fontSize: 8.sp)),
      ),
      // سایر تنظیمات تم روشن
    );
  }

  static ThemeData darkTheme(BuildContext context) {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.darkPrimaryColor,
      textTheme:  TextTheme(
        bodyLarge: TextStyle(fontSize: 18.sp, color: AppColors.textSecondary),
        displayLarge: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkPrimaryColor),
      ),
      // سایر تنظیمات تم تاریک
    );
  }

  // استایل متن
  static TextStyle titleLarge(BuildContext context) {
    return Theme.of(context)
        .textTheme
        .titleLarge!;
  }
  static TextStyle titleMedium(BuildContext context) {
    return Theme.of(context)
        .textTheme
        .titleMedium!;
  }
  static TextStyle titleSmall(BuildContext context) {
    return Theme.of(context)
        .textTheme
        .titleSmall!;
  }
  static TextStyle bodySmall(BuildContext context) {
    return Theme.of(context)
        .textTheme
        .bodySmall!;
  }
  static TextStyle labelMedium(BuildContext context) {
    return Theme.of(context)
        .textTheme
        .labelMedium!.copyWith(color: AppColors.itemTagLight);
  }
  static TextStyle link(BuildContext context) {
    return Theme.of(context)
        .textTheme
        .labelMedium!.copyWith(color: AppColors.link,decoration: TextDecoration.underline);
  }
  static TextStyle error(BuildContext context) {
    return Theme.of(context)
        .textTheme
        .labelMedium!.copyWith(color: AppColors.errorLight);
  }



  //Button Style
  static ButtonStyle activeTextButton=TextButton.styleFrom(foregroundColor: AppColors.primaryColor);
  static ButtonStyle deActiveTextButton=TextButton.styleFrom(foregroundColor: AppColors.itemTagLight);




  //دیگر استایل ها
  static BoxDecoration thinBorder = BoxDecoration(
      borderRadius: BorderRadius.circular(AppDimensions.normal),
      border: Border.all(
          width: AppDimensions.thin, color: AppColors.textSecondary));

  static BoxDecoration itemDecoration =  BoxDecoration(
      borderRadius: BorderRadius.circular(AppDimensions.medium),
      color:  AppColors.itemLight);

  static BoxDecoration invoiceCardDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(AppDimensions.medium),
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.24),
          blurRadius: 12,
          spreadRadius: 1,
          offset: const Offset(0, 4),
        ),
      ]);

  static BoxDecoration bottomRound =  BoxDecoration(
      borderRadius: BorderRadius.only(bottomLeft: Radius.circular(AppDimensions.large),bottomRight: Radius.circular(AppDimensions.large),),
      color:  AppColors.primaryColor);

  static BoxDecoration itemSmallDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(AppDimensions.small),
      color:  AppColors.itemLight);

  static BoxDecoration invoiceIdDecoration = const BoxDecoration(
      borderRadius: BorderRadius.only(topRight: Radius.circular(AppDimensions.extraLarge),topLeft: Radius.circular(AppDimensions.extraLarge)),
      color:  AppColors.itemTagLight);

  static BoxDecoration invoiceItemBottomDecoration = const BoxDecoration(
      borderRadius: BorderRadius.only(bottomLeft: Radius.circular(AppDimensions.extraLarge),bottomRight: Radius.circular(AppDimensions.extraLarge)),
      color:  AppColors.itemTagLight);


  static BoxDecoration invoiceIconBoxDecoration =  BoxDecoration(
      borderRadius:  BorderRadius.circular(AppDimensions.medium),
      border: Border.all(color: AppColors.primaryColor,width: 0.5),);


  //خط
  static Widget horeizentalLine(
    BuildContext context, {
    Color color = AppColors.itemLight,
  }) => Container(
    width: double.infinity,
    height: 1,
    color: color,
  );


  //فرمت های ورودی متن
  static FilteringTextInputFormatter doubleInputFormat=FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*$'));
}



final NumberFormat _cachedNumberFormat = NumberFormat("#,###");
final NumberFormat _cachedReducedDecimalMoneyFormat = NumberFormat("#,##0.##");
final NumberFormat _cachedDimensionFormat = NumberFormat("#,##0.##", "en_US");

extension NumberFormatter on dynamic {
  String toFormattedString() {
    return _cachedNumberFormat.format(this);
  }

  String toDimensionFormattedString() {
    return _cachedDimensionFormat.format(this);
  }
  String toRoundedMoneyFormattedString() {
    int r=((this~/1000000) as int)*1000000;
    return _cachedNumberFormat.format(r);
  }
  String toReduceZeroMoneyFormattedString() {
    int r=((this~/10000000) as int);
    return _cachedNumberFormat.format(r);
  }
  String toReduceZeroMoneyWithDecimalsFormattedString() {
    final value = (this as num) / 10000000;
    return _cachedReducedDecimalMoneyFormat.format(value);
  }
  int toIntFromFormatted() {
    final normalized = toString()
        .replaceAll('۰', '0')
        .replaceAll('۱', '1')
        .replaceAll('۲', '2')
        .replaceAll('۳', '3')
        .replaceAll('۴', '4')
        .replaceAll('۵', '5')
        .replaceAll('۶', '6')
        .replaceAll('۷', '7')
        .replaceAll('۸', '8')
        .replaceAll('۹', '9')
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9')
        .replaceAll(RegExp(r'[,،٬\s]'), '');
    return int.tryParse(normalized) ?? 0;
  }
  double toDoubleFromFormatted() {
    final normalized = toString()
        .replaceAll('۰', '0')
        .replaceAll('۱', '1')
        .replaceAll('۲', '2')
        .replaceAll('۳', '3')
        .replaceAll('۴', '4')
        .replaceAll('۵', '5')
        .replaceAll('۶', '6')
        .replaceAll('۷', '7')
        .replaceAll('۸', '8')
        .replaceAll('۹', '9')
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9')
        .replaceAll(RegExp(r'[,،٬\s]'), '');
    return double.tryParse(normalized) ?? 0;
  }
}
