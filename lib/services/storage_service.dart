import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_data.dart';
import '../models/category_item.dart';
import '../models/record_item.dart';
import '../models/sub_category.dart';

class StorageService {
  static const String saveKey = "jjoddo_record_app_data";

  static AppData defaultData() {
    return AppData(
      categories: [
        CategoryItem(
          name: "노래",
          subCategories: [
            SubCategory(
              "일본곡",
              ["#요네즈켄시", "#바운디"],
              recordsByTag: {
                "#요네즈켄시": [
                  RecordItem(
                    title: "레몬 분석",
                    content: "가사 의미 정리",
                    tags: ["#요네즈켄시", "JPOP"],
                  ),
                  RecordItem(
                    title: "라이브 영상",
                    content: "도쿄 공연",
                    tags: ["#요네즈켄시", "LIVE"],
                  ),
                  RecordItem(
                    title: "커버곡",
                    content: "유튜브 커버",
                    tags: ["#요네즈켄시", "커버"],
                  ),
                ],
                "#바운디": [],
              },
            ),
            SubCategory(
              "한국곡",
              ["#아이유"],
              recordsByTag: {
                "#아이유": [],
              },
            ),
            SubCategory(
              "보컬로이드",
              ["#Deco 27"],
              recordsByTag: {
                "#Deco 27": [],
              },
            ),
          ],
        ),
        CategoryItem(
          name: "애니",
          subCategories: [],
        ),
        CategoryItem(
          name: "웹툰",
          subCategories: [],
        ),
      ],
    );
  }

  static Future<AppData> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(saveKey);

    if (saved == null) {
      return defaultData();
    }

    return AppData.fromJson(jsonDecode(saved));
  }

  static Future<void> saveData(AppData appData) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(appData.toJson());
    await prefs.setString(saveKey, jsonString);
  }
}