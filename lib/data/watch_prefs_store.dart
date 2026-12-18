import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'mock_store.dart';

class WatchPrefsStore extends GetxController {
  static WatchPrefsStore get to => Get.find();

  static const _key = 'watch_preferences_v1';

  final prefs = <WatchPreference>[].obs;
  bool _ready = false;

  bool get isReady => _ready;

  Future<void> load() async {
    if (_ready) return;
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_key);
    if (raw == null || raw.isEmpty) {
      prefs.assignAll([
        WatchPreference(id: 'w-gle', series: 'GLE', year: 2021, maxPrice: 34, city: '杭州', noAccident: true),
        WatchPreference(id: 'w-camry', series: '凯美瑞', year: 2020, maxPrice: 13, noAccident: true),
      ]);
      await save();
    } else {
      final list = (jsonDecode(raw) as List)
          .map((e) => WatchPreference.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      prefs.assignAll(list);
    }
    _ready = true;
    prefs.refresh();
  }

  Future<void> save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_key, jsonEncode(prefs.map((e) => e.toJson()).toList()));
  }

  Future<void> upsert(WatchPreference item) async {
    final i = prefs.indexWhere((e) => e.id == item.id);
    if (i >= 0) {
      prefs[i] = item;
    } else {
      prefs.insert(0, item);
    }
    prefs.refresh();
    await save();
  }

  Future<void> remove(String id) async {
    prefs.removeWhere((e) => e.id == id);
    await save();
  }

  bool matches(Vehicle car, WatchPreference p) {
    final seriesOk = car.series.contains(p.series) ||
        p.series.contains(car.series) ||
        car.title.contains(p.series);
    if (!seriesOk) return false;
    if (p.year != null && (car.year - p.year!).abs() > 1) return false;
    if (p.maxPrice != null && car.price > p.maxPrice!) return false;
    if (p.city != null && p.city!.isNotEmpty && car.city != p.city) {
      // 城市不强制过滤，仅作弱条件；强匹配留给评分
    }
    if (p.noAccident && car.accident) return false;
    return true;
  }

  int matchScore(Vehicle car, WatchPreference p) {
    var score = 0;
    if (car.series == p.series || car.title.contains(p.series)) score += 40;
    if (p.year != null && car.year == p.year) score += 30;
    if (p.year != null && (car.year - p.year!).abs() == 1) score += 15;
    if (p.city != null && p.city!.isNotEmpty && car.city == p.city) score += 15;
    if (p.maxPrice != null && car.price <= p.maxPrice!) score += 10;
    if (!car.accident) score += 5;
    return score;
  }

  /// 按关注条件从市场车源（含本店）取池
  List<Vehicle> pool() {
    if (prefs.isEmpty) return const [];
    final all = MockStore.to.vehicles.toList();
    final seen = <String>{};
    final out = <Vehicle>[];
    for (final car in all) {
      for (final p in prefs) {
        if (matches(car, p) && seen.add(car.id)) {
          out.add(car);
          break;
        }
      }
    }
    return out;
  }

  int bestScore(Vehicle car) {
    var best = 0;
    for (final p in prefs) {
      if (!matches(car, p)) continue;
      final s = matchScore(car, p);
      if (s > best) best = s;
    }
    return best;
  }

  List<Vehicle> ranked(String bucket, {int limit = 20}) {
    final list = [...pool()];
    if (bucket == 'near') {
      list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    } else if (bucket == 'value') {
      list.sort((a, b) {
        final am = a.market == 0 ? a.price : a.market;
        final bm = b.market == 0 ? b.price : b.market;
        final av = a.landed / (am == 0 ? 1 : am);
        final bv = b.landed / (bm == 0 ? 1 : bm);
        return av.compareTo(bv);
      });
    } else {
      list.sort((a, b) => bestScore(b).compareTo(bestScore(a)));
    }
    if (list.length <= limit) return list;
    return list.sublist(0, limit);
  }

  String digestText({int top = 2}) {
    if (prefs.isEmpty) return '';
    final focus = prefs.map((e) => e.summary).join('；');
    String line(String title, String bucket) {
      final cars = ranked(bucket, limit: top);
      if (cars.isEmpty) return '$title：暂无符合关注条件的车';
      return '$title：\n${cars.map((c) => '· ${c.title} ${c.price}万 · ${c.city} · ${c.distanceKm.toStringAsFixed(0)}km${c.accident ? ' · 事故' : ''}').join('\n')}';
    }

    return '按你的收购关注（$focus）汇总了车源：\n\n'
        '${line('匹配度最高', 'match')}\n\n'
        '${line('性价比最高', 'value')}\n\n'
        '${line('距离最近', 'near')}\n\n'
        '点下面可进车源列表看更多。';
  }
}
