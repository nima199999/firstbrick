import 'package:flutter/material.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/strings.dart';
import 'package:shamsi_date/shamsi_date.dart';

class AppDate {
  static String _twoDigits(int value) => value.toString().padLeft(2, '0');

  static Jalali? tryJalali(DateTime? date) {
    if (date == null) return null;
    try {
      return Jalali.fromDateTime(date);
    } on DateException {
      return null;
    }
  }

  static String shortDate(DateTime? date) {
    if (date == null) {
      return '';
    }
    try {
      final j = Jalali.fromDateTime(date);
      return '${j.year}/${_twoDigits(j.month)}/${_twoDigits(j.day)}';
    } on DateException {
      // Legacy/server rows can contain a date outside shamsi_date's
      // Gregorian conversion range. Keep the row visible instead of taking
      // down the whole invoice/report screen.
      return '${date.year}/${_twoDigits(date.month)}/${_twoDigits(date.day)}';
    }
  }

  static String shortDateWithTime(DateTime date) {
    final j = Jalali.fromDateTime(date);
    return '${shortDate(date)} ساعت ${_twoDigits(j.hour)} و ${_twoDigits(j.minute)} دقیقه';
  }

  static String timeOnly(DateTime date) {
    final j = Jalali.fromDateTime(date);
    return 'ساعت ${_twoDigits(j.hour)} و ${_twoDigits(j.minute)} دقیقه';
  }

  static String shorDate(DateTime? date) {
    return shortDate(date);
  }

  static String monthAndYear(DateTime? date) {
    if (date == null) return "";
    var j = Jalali.fromDateTime(date);
    return "${AppStrings.months[j.month - 1]} ${j.year}";
  }

  static String dateWithMonthName(DateTime? date) {
    if (date == null) return "";
    var j = Jalali.fromDateTime(date);
    return "${j.day} ${AppStrings.months[j.month - 1]} ${j.year}";
  }

  static String weekdayName(DateTime? date) {
    if (date == null) return "";
    final j = Jalali.fromDateTime(date);
    return AppStrings.days[j.weekDay - 1];
  }

  static String longDate(DateTime date, {bool showDayName = true}) {
    var j = Jalali.fromDateTime(date);
    return "${showDayName ? AppStrings.days[j.weekDay - 1] : ""}  ${j.day}  ${AppStrings.months[j.month - 1]}  ${j.year}";
  }

  static bool isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static int lastDayInMonth(int year, int month) {
    int result = 30;
    if (month < 7) {
      result = 31;
    }
    if (month == 12 && !Jalali(year).isLeapYear()) {
      result = 29;
    }

    return result;
  }
}
