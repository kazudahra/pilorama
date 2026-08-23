import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/database_helper.dart';
import '../models/worker.dart';
import '../models/work_entry.dart';
import '../models/payment.dart';
import '../models/material_item.dart';
import '../models/dispatch.dart';
import '../models/order_item.dart';
import '../models/expense.dart';
import '../models/terak.dart';
import '../models/terak_cost.dart';
import '../models/terak_material_stock.dart';
import '../models/work_type.dart';
import '../models/worker_material_price.dart';
import '../services/notification_service.dart';

class AppDataProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;
  final _uuid = const Uuid();

  List<Worker> workers = [];
  List<WorkEntry> workEntries = [];
  List<Payment> payments = [];
  List<MaterialItem> materials = [];
  List<Dispatch> dispatches = [];
  List<OrderItem> orders = [];
  List<Expense> expenses = [];
  List<Terak> teraks = [];
  List<TerakCost> terakCosts = [];
  List<TerakMaterialStock> terakMaterials = [];
  List<WorkType> workTypes = [];
  List<WorkerMaterialPrice> workerMaterialPrices = [];

  bool isLoading = true;
  bool hasLoadedOnce = false;

  /// Sof daromadni hisoblash usuli: false = taxminiy (ombordagi sotilmagan
  /// materiallar ham "sotilsa tushadigan pul" sifatida hisobga olinadi),
  /// true = faqat haqiqatda yuk chiqarilgan (sotilgan) materiallar puli.
  bool useActualRevenueForProfit = false;
  static const _prefProfitMode = 'useActualRevenueForProfit';

  Future<void> setProfitCalcMode(bool useActual) async {
    useActualRevenueForProfit = useActual;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefProfitMode, useActual);
  }

  Future<void> loadAll() async {
    isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    useActualRevenueForProfit = prefs.getBool(_prefProfitMode) ?? false;
    final workerRows = await _db.getAll('workers');
    final workEntryRows = await _db.getAll('work_entries');
    final paymentRows = await _db.getAll('payments');
    final materialRows = await _db.getAll('materials');
    final dispatchRows = await _db.getAll('dispatches');
    final orderRows = await _db.getAll('orders');
    final expenseRows = await _db.getAll('expenses');
    final terakRows = await _db.getAll('teraks');
    final terakCostRows = await _db.getAll('terak_costs');
    final terakMaterialRows = await _db.getAll('terak_materials');
    final workTypeRows = await _db.getAll('work_types');
    final workerMaterialPriceRows = await _db.getAll('worker_material_prices');

    workers = workerRows.map((e) => Worker.fromMap(e)).toList();
    workEntries = workEntryRows.map((e) => WorkEntry.fromMap(e)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    payments = paymentRows.map((e) => Payment.fromMap(e)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    materials = materialRows.map((e) => MaterialItem.fromMap(e)).toList();
    dispatches = dispatchRows.map((e) => Dispatch.fromMap(e)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    orders = orderRows.map((e) => OrderItem.fromMap(e)).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    expenses = expenseRows.map((e) => Expense.fromMap(e)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    teraks = terakRows.map((e) => Terak.fromMap(e)).toList()
      ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
    terakCosts = terakCostRows.map((e) => TerakCost.fromMap(e)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    terakMaterials =
        terakMaterialRows.map((e) => TerakMaterialStock.fromMap(e)).toList();
    workTypes = workTypeRows.map((e) => WorkType.fromMap(e)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    workerMaterialPrices = workerMaterialPriceRows
        .map((e) => WorkerMaterialPrice.fromMap(e))
        .toList();

    // agar birinchi marta ishga tushayotgan bo'lsa, standart materiallarni qo'shamiz
    if (materials.isEmpty) {
      await _seedDefaultMaterials();
      final materialRows2 = await _db.getAll('materials');
      materials = materialRows2.map((e) => MaterialItem.fromMap(e)).toList();
    }

    // standart ish turlarini (Sartirofka, Terak Kesish) qo'shamiz
    if (workTypes.isEmpty) {
      final defaults = ['Sartirofka', 'Terak Kesish'];
      final created = <WorkType>[];
      for (final name in defaults) {
        final type = WorkType(id: _uuid.v4(), name: name);
        await _db.insert('work_types', type.toMap());
        created.add(type);
      }
      workTypes = created;
    }

    isLoading = false;
    hasLoadedOnce = true;
    notifyListeners();

    await checkNotifications();
  }

  Future<void> _seedDefaultMaterials() async {
    final defaults = [
      {'name': 'Vassa', 'unit': 'dona', 'mode': PricingMode.perPiece},
      {'name': 'Kvadrat', 'unit': 'qator', 'mode': PricingMode.perRow},
      {'name': 'Dona', 'unit': 'dona', 'mode': PricingMode.perPiece},
      {'name': 'Bay', 'unit': 'bay', 'mode': PricingMode.perPiece},
    ];
    for (final d in defaults) {
      final item = MaterialItem(
        id: _uuid.v4(),
        name: d['name'] as String,
        unit: d['unit'] as String,
        pricingMode: d['mode'] as PricingMode,
      );
      await _db.insert('materials', item.toMap());
    }
  }

  // ---------- ISHCHILAR ----------
  Future<void> addWorker(
    String name,
    String phone, {
    WorkerSalaryType salaryType = WorkerSalaryType.piecework,
    double? fixedWageAmount,
  }) async {
    final worker = Worker(
      id: _uuid.v4(),
      name: name,
      phone: phone,
      createdAt: DateTime.now(),
      salaryType: salaryType,
      fixedWageAmount: fixedWageAmount,
    );
    await _db.insert('workers', worker.toMap());
    workers.add(worker);
    notifyListeners();
  }

  Future<void> updateWorker(
    String id, {
    required String name,
    required String phone,
    WorkerSalaryType? salaryType,
    double? fixedWageAmount,
    bool clearFixedWageAmount = false,
  }) async {
    final idx = workers.indexWhere((w) => w.id == id);
    if (idx == -1) return;
    final old = workers[idx];
    final updated = Worker(
      id: id,
      name: name,
      phone: phone,
      createdAt: old.createdAt,
      salaryType: salaryType ?? old.salaryType,
      fixedWageAmount:
          clearFixedWageAmount ? null : (fixedWageAmount ?? old.fixedWageAmount),
    );
    workers[idx] = updated;
    await _db.update('workers', updated.toMap(), id);
    notifyListeners();
  }

  /// Shu ishchi uchun shu materialga MAXSUS belgilangan narx (agar bo'lsa)
  double? workerMaterialPriceOverride(String workerId, String materialId) {
    for (final p in workerMaterialPrices) {
      if (p.workerId == workerId && p.materialId == materialId) return p.price;
    }
    return null;
  }

  Future<void> setWorkerMaterialPrice(
      String workerId, String materialId, double price) async {
    await _db.insert('worker_material_prices', {
      'workerId': workerId,
      'materialId': materialId,
      'price': price,
    });
    workerMaterialPrices
        .removeWhere((p) => p.workerId == workerId && p.materialId == materialId);
    workerMaterialPrices
        .add(WorkerMaterialPrice(workerId: workerId, materialId: materialId, price: price));
    notifyListeners();
  }

  Future<void> removeWorkerMaterialPrice(String workerId, String materialId) async {
    final db = await _db.database;
    await db.delete('worker_material_prices',
        where: 'workerId = ? AND materialId = ?', whereArgs: [workerId, materialId]);
    workerMaterialPrices
        .removeWhere((p) => p.workerId == workerId && p.materialId == materialId);
    notifyListeners();
  }

  /// Shu ishchi shu terakda shu material uchun QANCHA olishi kerak (1 dona/
  /// qator uchun). Maosh bilan ishlaydigan (kunlik/haftalik/oylik) ishchilar
  /// uchun har doim 0 - ular material ishiga qarab emas, belgilangan
  /// maosh bilan to'lanadi.
  double effectiveWorkerPrice(String workerId, String terakId, String materialId) {
    Worker? worker;
    for (final w in workers) {
      if (w.id == workerId) {
        worker = w;
        break;
      }
    }
    if (worker == null || !worker.isPiecework) return 0;
    final override = workerMaterialPriceOverride(workerId, materialId);
    if (override != null) return override;
    for (final s in terakMaterials) {
      if (s.terakId == terakId && s.materialId == materialId) return s.workerPrice;
    }
    return 0;
  }

  /// Shu ishchi shu terakda shu material uchun 1 M³ ga qancha olishi kerak.
  /// Maosh bilan ishlaydigan ishchilar uchun har doim 0. Ishchiga xos
  /// maxsus narx faqat dona narxida qo'llab-quvvatlanadi - kub narxi
  /// material darajasida umumiy.
  double effectiveWorkerCubePrice(String workerId, String terakId, String materialId) {
    Worker? worker;
    for (final w in workers) {
      if (w.id == workerId) {
        worker = w;
        break;
      }
    }
    if (worker == null || !worker.isPiecework) return 0;
    for (final s in terakMaterials) {
      if (s.terakId == terakId && s.materialId == materialId) {
        return s.cubeWorkerPrice ?? 0;
      }
    }
    return 0;
  }

  /// Ishchini o'chiradi. Uning oldingi ish/to'lov tarixi (hisobot va
  /// audit uchun) o'chirilmaydi - faqat ishchilar ro'yxatidan olib
  /// tashlanadi.
  Future<void> deleteWorker(String id) async {
    await _db.delete('workers', id);
    workers.removeWhere((w) => w.id == id);
    notifyListeners();
  }

  /// Ishchining joriy balansi = ishlagan summasi - olingan pul
  double workerBalance(String workerId) {
    final earned = workEntries
        .where((e) => e.workerId == workerId)
        .fold<double>(0, (sum, e) => sum + e.amount);
    final paid = payments
        .where((p) => p.workerId == workerId)
        .fold<double>(0, (sum, p) => sum + p.amount);
    return earned - paid;
  }

  /// Barcha ishchilarning umumiy (kompaniya to'lashi kerak bo'lgan) balansi
  double get totalWorkersBalance =>
      workers.fold<double>(0, (sum, w) => sum + workerBalance(w.id));

  /// Ishchining shu terakdagi ishiga mutanosib ravishda ajratilgan balansi.
  /// MUHIM: to'lovlar (Payment) muayyan terakka bog'lanmagan - ishchiga pul
  /// berilganda u qaysi terak uchun ekani belgilanmaydi, faqat umumiy holda
  /// yoziladi. Shuning uchun bitta terak tanlanganda "shu terak bo'yicha
  /// ishchiga qancha qarzimiz qoldi" degan savolga aniq javob yo'q - biz uni
  /// ishchining shu terakdagi ishlagan puli ulushiga qarab mutanosib
  /// taqsimlab hisoblaymiz (barcha teraklar bo'yicha yig'indisi ishchining
  /// umumiy balansiga teng bo'ladi).
  double workerBalanceForTerak(String workerId, String terakId) {
    final earnedOnTerak = workEntries
        .where((e) => e.workerId == workerId && e.terakId == terakId)
        .fold<double>(0, (sum, e) => sum + e.amount);
    if (earnedOnTerak == 0) return 0;
    final totalEarned = workEntries
        .where((e) => e.workerId == workerId)
        .fold<double>(0, (sum, e) => sum + e.amount);
    if (totalEarned == 0) return 0;
    final balance = workerBalance(workerId);
    return earnedOnTerak * (balance / totalEarned);
  }

  /// Shu terakda ishlagan barcha ishchilarning (mutanosib taqsimlangan)
  /// balansi jami - hali to'lanmagan pul (pul berilsa kamayadi).
  double terakWorkersBalance(String terakId) {
    final workerIds = workEntries
        .where((e) => e.terakId == terakId)
        .map((e) => e.workerId)
        .toSet();
    return workerIds.fold<double>(
        0, (sum, id) => sum + workerBalanceForTerak(id, terakId));
  }

  List<WorkEntry> workEntriesFor(String workerId) =>
      workEntries.where((e) => e.workerId == workerId).toList();

  // ---------- KUNLIK ISHLAR (YAKKA) ----------

  /// Material narxiga qarab to'lov hisoblash: dona bo'yicha yoki qator bo'yicha
  /// (narx endi shu terakning o'ziga tegishli - TerakMaterialStock orqali)
  double computeMaterialPay(MaterialItem material, TerakMaterialStock stock,
      {double? qty, double? rows}) {
    if (material.pricingMode == PricingMode.perRow) {
      return (rows ?? 0) * stock.workerPrice;
    }
    return (qty ?? 0) * stock.workerPrice;
  }

  // ---------- ISH TURLARI RO'YXATI ----------
  Future<void> addWorkType(String name) async {
    if (workTypes.any((w) => w.name.toLowerCase() == name.toLowerCase())) return;
    final type = WorkType(id: _uuid.v4(), name: name);
    await _db.insert('work_types', type.toMap());
    workTypes.add(type);
    workTypes.sort((a, b) => a.name.compareTo(b.name));
    notifyListeners();
  }

  Future<void> addWorkEntry({
    required String workerId,
    required String workType,
    required double amount,
    required DateTime date,
    String? materialId,
    double? materialQty,
    double? rows,
    String? terakId,
    String note = '',
  }) async {
    final entry = WorkEntry(
      id: _uuid.v4(),
      workerId: workerId,
      workType: workType,
      amount: amount,
      date: date,
      materialId: materialId,
      materialQty: materialQty,
      rows: rows,
      terakId: terakId,
      note: note,
    );
    await _db.insert('work_entries', entry.toMap());
    workEntries.insert(0, entry);

    // agar ish natijasida material chiqarilgan bo'lsa - shu terakning omboriga qo'shamiz
    if (materialId != null &&
        materialQty != null &&
        materialQty > 0 &&
        terakId != null) {
      await _addToTerakMaterialStock(terakId, materialId, materialQty);
    }

    notifyListeners();
    await checkNotifications();
  }

  // ---------- GURUH ISHI (masalan: Res-terak kesish) ----------
  /// Bir nechta ishchi birgalikda ishlaganda: umumiy pul (reys soni x reys narxi)
  /// tanlangan ishchilar orasida TENG bo'linadi (yoki har biriga to'liq to'lanadi).
  Future<void> addGroupWorkEntry({
    required List<String> workerIds,
    required String workType,
    required DateTime date,
    int? reysCount,
    double? pricePerReys,
    String? materialId,
    double? materialQty, // omborga qo'shiladigan miqdor - doim DONA/qator
    double? payQty, // to'lov hisoblanadigan miqdor - dona yoki m3 (useCubePricing'ga qarab)
    double? rows,
    bool payFullToEach = false,
    String? terakId,
    bool useCubePricing = false,
  }) async {
    if (workerIds.isEmpty) return;

    double total;
    String note;

    if (materialId != null && materialQty != null && materialQty > 0) {
      double unitPrice = 0;
      final material = materialById(materialId);
      final effectiveQty = rows ?? (payQty ?? materialQty);
      if (terakId != null) {
        final stock = _findStock(terakId, materialId);
        if (useCubePricing && rows == null && stock?.cubeWorkerPrice != null) {
          unitPrice = stock!.cubeWorkerPrice!;
        } else {
          unitPrice = stock?.workerPrice ?? 0;
        }
      }
      total = effectiveQty * unitPrice;
      note = payFullToEach
          ? "Guruh ishi • ${workerIds.length} kishi • ${material?.name ?? ''} • har biriga to'liq"
          : "Guruh ishi • ${workerIds.length} kishi • ${material?.name ?? ''} • jami ${total.toStringAsFixed(0)} so'm";

      if (terakId != null) {
        await _addToTerakMaterialStock(terakId, materialId, materialQty);
      }
    } else {
      final count = reysCount ?? 0;
      final price = pricePerReys ?? 0;
      total = count * price;
      note = payFullToEach
          ? "Guruh ishi • ${workerIds.length} kishi • $count ish • har biriga to'liq"
          : "Guruh ishi • ${workerIds.length} kishi • $count ish • jami ${total.toStringAsFixed(0)} so'm";
    }

    final perWorker = payFullToEach ? total : total / workerIds.length;

    for (final workerId in workerIds) {
      Worker? w;
      for (final x in workers) {
        if (x.id == workerId) {
          w = x;
          break;
        }
      }
      final isPiecework = w?.isPiecework ?? true;
      final entry = WorkEntry(
        id: _uuid.v4(),
        workerId: workerId,
        workType: workType,
        amount: isPiecework ? perWorker : 0,
        date: date,
        materialId: materialId,
        materialQty: materialQty,
        rows: rows,
        isGroupWork: true,
        terakId: terakId,
        note: note,
      );
      await _db.insert('work_entries', entry.toMap());
      workEntries.insert(0, entry);
    }
    notifyListeners();
  }

  /// Kunlik ish yozuvini o'chirish
  Future<void> deleteWorkEntry(String id) async {
    await _db.delete('work_entries', id);
    workEntries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  /// Kunlik ish yozuvini tahrirlash - faqat ish turi, summasi va sanasini
  /// o'zgartiradi (material/terak bog'liqligiga tegmaydi, ombor buzilmasligi
  /// uchun).
  Future<void> updateWorkEntry(
    String id, {
    required String workType,
    required double amount,
    required DateTime date,
  }) async {
    final idx = workEntries.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final old = workEntries[idx];
    final updated = WorkEntry(
      id: id,
      workerId: old.workerId,
      workType: workType,
      amount: amount,
      date: date,
      materialId: old.materialId,
      materialQty: old.materialQty,
      rows: old.rows,
      terakId: old.terakId,
      isGroupWork: old.isGroupWork,
      note: old.note,
    );
    workEntries[idx] = updated;
    await _db.update('work_entries', updated.toMap(), id);
    notifyListeners();
  }

  // ---------- TO'LOVLAR (PUL BERISH) ----------
  Future<void> addPayment({
    required String workerId,
    required double amount,
    String note = '',
  }) async {
    final payment = Payment(
      id: _uuid.v4(),
      workerId: workerId,
      amount: amount,
      date: DateTime.now(),
      note: note,
    );
    await _db.insert('payments', payment.toMap());
    payments.insert(0, payment);
    notifyListeners();
  }

  // ---------- MATERIAL KATALOGI (global: faqat nomi, birligi, hisoblash turi) ----------
  Future<void> addMaterialType(
    String name,
    String unit, {
    PricingMode pricingMode = PricingMode.perPiece,
    double? thicknessCm,
    double? widthCm,
    double? lengthCm,
  }) async {
    final item = MaterialItem(
      id: _uuid.v4(),
      name: name,
      unit: unit,
      pricingMode: pricingMode,
      thicknessCm: thicknessCm,
      widthCm: widthCm,
      lengthCm: lengthCm,
    );
    await _db.insert('materials', item.toMap());
    materials.add(item);
    notifyListeners();
  }

  /// Yangi material turini yaratadi va uni MAVJUD BARCHA teraklarga
  /// (o'sha narxlar bilan) qo'shadi. "Material qo'shish" oynasi shu
  /// metoddan foydalanadi - endi mavjud materialdan tanlash imkoni yo'q,
  /// har doim yangi tur yaratiladi va u hammayoqqa tarqaladi.
  Future<void> addMaterialTypeEverywhere({
    required String name,
    required String unit,
    required PricingMode pricingMode,
    double workerPrice = 0,
    double? sellingPrice,
    double? cubeWorkerPrice,
    double? cubePrice,
    double? thicknessCm,
    double? widthCm,
    double? lengthCm,
  }) async {
    await addMaterialType(
      name,
      unit,
      pricingMode: pricingMode,
      thicknessCm: thicknessCm,
      widthCm: widthCm,
      lengthCm: lengthCm,
    );
    final newMaterial = materials.last;
    for (final t in teraks) {
      await addMaterialToTerak(
        t.id,
        newMaterial.id,
        workerPrice: workerPrice,
        sellingPrice: sellingPrice,
        cubeWorkerPrice: cubeWorkerPrice,
        cubePrice: cubePrice,
      );
    }
    notifyListeners();
  }

  /// Material hisoblash turini (dona/qator) yangilash - bu global xususiyat.
  Future<void> updateMaterialPricingMode(String materialId, PricingMode pricingMode) async {
    final idx = materials.indexWhere((m) => m.id == materialId);
    if (idx == -1) return;
    final updated = materials[idx].copyWith(pricingMode: pricingMode);
    materials[idx] = updated;
    await _db.update('materials', updated.toMap(), materialId);
    notifyListeners();
  }

  /// Material nomi va o'lchov birligini yangilash - bu global xususiyat
  /// (barcha teraklarda bir xil ko'rinadi).
  Future<void> updateMaterialNameUnit(String materialId, {required String name, required String unit}) async {
    final idx = materials.indexWhere((m) => m.id == materialId);
    if (idx == -1) return;
    final updated = materials[idx].copyWith(name: name, unit: unit);
    materials[idx] = updated;
    await _db.update('materials', updated.toMap(), materialId);
    notifyListeners();
  }

  /// Taxta o'lchamlarini (qalinlik/eni/uzunligi, sm) yangilash - shundan
  /// kelib chiqib dona <-> kub aylantiriladi. Bo'sh qiymat - o'chirish.
  Future<void> updateMaterialDimensions(
    String materialId, {
    double? thicknessCm,
    double? widthCm,
    double? lengthCm,
  }) async {
    final idx = materials.indexWhere((m) => m.id == materialId);
    if (idx == -1) return;
    final updated = materials[idx].copyWith(
      thicknessCm: thicknessCm,
      clearThicknessCm: thicknessCm == null,
      widthCm: widthCm,
      clearWidthCm: widthCm == null,
      lengthCm: lengthCm,
      clearLengthCm: lengthCm == null,
    );
    materials[idx] = updated;
    await _db.update('materials', updated.toMap(), materialId);
    notifyListeners();
  }



  /// Materialni shu terakning omboridan butunlay olib tashlash (global
  /// material katalogidan o'chirilmaydi, faqat shu terak bilan bog'liqligi
  /// olinadi).
  Future<void> removeMaterialFromTerak(String terakId, String materialId) async {
    final idx = terakMaterials
        .indexWhere((s) => s.terakId == terakId && s.materialId == materialId);
    if (idx == -1) return;
    await _db.delete('terak_materials', terakMaterials[idx].id);
    terakMaterials.removeAt(idx);
    notifyListeners();
  }

  /// Shu terak uchun material narxlarini (ishchi narxi, sotish narxi) va
  /// hisoblash turini (global) birgalikda yangilash.
  Future<void> updateTerakMaterialPricing(
    String terakId,
    String materialId, {
    required PricingMode pricingMode,
    required double workerPrice,
    double? sellingPrice,
    double? cubeWorkerPrice,
    double? cubePrice,
  }) async {
    await updateMaterialPricingMode(materialId, pricingMode);

    final idx = terakMaterials
        .indexWhere((s) => s.terakId == terakId && s.materialId == materialId);
    if (idx == -1) return;
    final updated = terakMaterials[idx].copyWith(
      workerPrice: workerPrice,
      sellingPrice: sellingPrice,
      clearSellingPrice: sellingPrice == null,
      cubeWorkerPrice: cubeWorkerPrice,
      clearCubeWorkerPrice: cubeWorkerPrice == null,
      cubePrice: cubePrice,
      clearCubePrice: cubePrice == null,
    );
    terakMaterials[idx] = updated;
    await _db.update('terak_materials', updated.toMap(), updated.id);
    notifyListeners();
  }

  MaterialItem? materialById(String id) {
    try {
      return materials.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  Worker? workerById(String id) {
    try {
      return workers.firstWhere((w) => w.id == id);
    } catch (_) {
      return null;
    }
  }

  // ---------- TERAK ICHIDAGI MATERIAL OMBORI ----------

  TerakMaterialStock? _findStock(String terakId, String materialId) {
    try {
      return terakMaterials
          .firstWhere((s) => s.terakId == terakId && s.materialId == materialId);
    } catch (_) {
      return null;
    }
  }

  /// Shu terakda shu material qancha borligi
  double terakMaterialQty(String terakId, String materialId) =>
      _findStock(terakId, materialId)?.quantity ?? 0;

  /// Barcha teraklar bo'yicha shu materialning umumiy miqdori (bosh sahifa uchun)
  double materialTotalQuantity(String materialId) => terakMaterials
      .where((s) => s.materialId == materialId)
      .fold<double>(0, (sum, s) => sum + s.quantity);

  /// Shu terak uchun mavjud barcha material qoldiqlari
  List<TerakMaterialStock> stocksForTerak(String terakId) =>
      terakMaterials.where((s) => s.terakId == terakId).toList();

  Future<void> _addToTerakMaterialStock(
      String terakId, String materialId, double qty) async {
    final idx = terakMaterials
        .indexWhere((s) => s.terakId == terakId && s.materialId == materialId);
    if (idx == -1) {
      final newStock = TerakMaterialStock(
        id: _uuid.v4(),
        terakId: terakId,
        materialId: materialId,
        quantity: qty,
      );
      await _db.insert('terak_materials', newStock.toMap());
      terakMaterials.add(newStock);
    } else {
      final updated =
          terakMaterials[idx].copyWith(quantity: terakMaterials[idx].quantity + qty);
      terakMaterials[idx] = updated;
      await _db.update('terak_materials', updated.toMap(), updated.id);
    }
  }

  /// Shu terakka material turini o'zining narxlari bilan qo'shish -
  /// keyinchalik kunlik ishlar orqali unga miqdor qo'shib boriladi.
  Future<void> addMaterialToTerak(
    String terakId,
    String materialId, {
    double workerPrice = 0,
    double? sellingPrice,
    double? cubeWorkerPrice,
    double? cubePrice,
  }) async {
    final exists =
        terakMaterials.any((s) => s.terakId == terakId && s.materialId == materialId);
    if (exists) return;
    final stock = TerakMaterialStock(
      id: _uuid.v4(),
      terakId: terakId,
      materialId: materialId,
      quantity: 0,
      workerPrice: workerPrice,
      sellingPrice: sellingPrice,
      cubeWorkerPrice: cubeWorkerPrice,
      cubePrice: cubePrice,
    );
    await _db.insert('terak_materials', stock.toMap());
    terakMaterials.add(stock);
    notifyListeners();
  }

  Future<void> setTerakMaterialGoal(String terakId, String materialId, double? goal) async {
    final idx = terakMaterials
        .indexWhere((s) => s.terakId == terakId && s.materialId == materialId);
    if (idx == -1) return;
    final updated = terakMaterials[idx].copyWith(goal: goal, clearGoal: goal == null);
    terakMaterials[idx] = updated;
    await _db.update('terak_materials', updated.toMap(), updated.id);
    notifyListeners();
  }

  double terakMaterialGoalProgress(String terakId, String materialId) {
    final stock = _findStock(terakId, materialId);
    if (stock?.goal == null || stock!.goal == 0) return 0;
    final progress = stock.quantity / stock.goal!;
    return progress.clamp(0.0, 1.0).toDouble();
  }

  /// Yuk chiqarish - shu terakning omboridan material ayiriladi, sotish narxi bilan
  Future<String?> addDispatch({
    required String terakId,
    required String materialId,
    required double quantity,
    required DateTime date,
    required String name,
    required String address,
    required String phone,
    double unitPrice = 0,
  }) async {
    final currentQty = terakMaterialQty(terakId, materialId);
    final material = materialById(materialId);
    if (currentQty <= 0) {
      return "Omborda ${material?.name ?? ''} yo'q, chiqarib bo'lmaydi";
    }
    if (currentQty < quantity) {
      return "Omborda yetarli ${material?.name ?? ''} yo'q (bor: ${currentQty.toStringAsFixed(0)} ${material?.unit ?? ''})";
    }

    final dispatch = Dispatch(
      id: _uuid.v4(),
      terakId: terakId,
      materialId: materialId,
      quantity: quantity,
      date: date,
      name: name,
      address: address,
      phone: phone,
      unitPrice: unitPrice,
    );
    await _db.insert('dispatches', dispatch.toMap());
    dispatches.insert(0, dispatch);

    await _addToTerakMaterialStock(terakId, materialId, -quantity);

    notifyListeners();
    return null; // xatolik yo'q
  }

  List<Dispatch> dispatchesForTerak(String terakId) =>
      dispatches.where((d) => d.terakId == terakId).toList();

  Future<void> deleteDispatch(String id) async {
    final idx = dispatches.indexWhere((d) => d.id == id);
    if (idx == -1) return;
    final d = dispatches[idx];
    // yuk chiqarish o'chirilsa - materialni ombor qoldig'iga qaytaramiz
    await _addToTerakMaterialStock(d.terakId, d.materialId, d.quantity);
    await _db.delete('dispatches', id);
    dispatches.removeAt(idx);
    notifyListeners();
  }

  /// Yuk chiqarish yozuvini tahrirlash - eski miqdor ombor qoldig'iga
  /// qaytariladi, yangi miqdor ayriladi (yetarli bo'lmasa xatolik qaytaradi).
  Future<String?> updateDispatch(
    String id, {
    required double quantity,
    required DateTime date,
    required String name,
    required String address,
    required String phone,
    double unitPrice = 0,
  }) async {
    final idx = dispatches.indexWhere((d) => d.id == id);
    if (idx == -1) return null;
    final old = dispatches[idx];

    // avval eski miqdorni qaytarib, yangisi bilan solishtiramiz
    final availableIfReverted = terakMaterialQty(old.terakId, old.materialId) + old.quantity;
    if (availableIfReverted < quantity) {
      final material = materialById(old.materialId);
      return "Omborda yetarli ${material?.name ?? ''} yo'q (bor: ${availableIfReverted.toStringAsFixed(0)} ${material?.unit ?? ''})";
    }

    await _addToTerakMaterialStock(old.terakId, old.materialId, old.quantity); // qaytarish
    await _addToTerakMaterialStock(old.terakId, old.materialId, -quantity); // yangisini ayirish

    final updated = Dispatch(
      id: id,
      terakId: old.terakId,
      materialId: old.materialId,
      quantity: quantity,
      date: date,
      name: name,
      address: address,
      phone: phone,
      unitPrice: unitPrice,
    );
    dispatches[idx] = updated;
    await _db.update('dispatches', updated.toMap(), id);
    notifyListeners();
    return null;
  }

  List<Dispatch> dispatchesLastNDays(int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return dispatches.where((d) => d.date.isAfter(cutoff)).toList();
  }

  /// So'nggi N kun ichidagi yuk chiqarishlar - agar terakId berilsa faqat
  /// o'sha terak uchun, aks holda barcha teraklar bo'yicha.
  List<Dispatch> dispatchesLastNDaysFor(int days, String? terakId) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return dispatches
        .where((d) => d.date.isAfter(cutoff) && (terakId == null || d.terakId == terakId))
        .toList();
  }

  // ---------- MOLIYAVIY UMUMIY KO'RSATKICHLAR ----------

  /// Ishchilarga umuman ishlagani uchun to'lanishi kerak bo'lgan umumiy pul (xarajat)
  double get totalLaborCost =>
      workEntries.fold<double>(0, (sum, e) => sum + e.amount);

  /// Boshqa (nomateriallik) xarajatlar jami
  double get totalOtherExpenses =>
      expenses.fold<double>(0, (sum, e) => sum + e.amount);

  /// Barcha teraklarni sotib olish narxi + ularning qo'shimcha xarajatlari
  double get totalTerakCosts =>
      teraks.fold<double>(0, (sum, t) => sum + t.purchasePrice) +
      terakCosts.fold<double>(0, (sum, c) => sum + c.amount);

  /// Umumiy xarajatlar: teraklar narxi + qo'shimcha xarajatlar + ishchilar
  /// balansi (hali to'lanmagan pul ham xarajat sifatida hisoblanadi).
  /// Bitta terak tanlanganda ishlatiladigan terakTotalCost() bilan bir xil
  /// mantiq - shu yerda "Barchasi" bo'yicha versiyasi.
  double get totalExpenses => totalTerakCosts + totalWorkersBalance;

  /// Haqiqatda yuk chiqarilgan (sotilgan) barcha materiallardan tushgan pul
  double get totalDispatchRevenue =>
      dispatches.fold<double>(0, (sum, d) => sum + d.totalRevenue);

  /// Sof daromad (taxminiy) = haqiqatda yuk chiqarilgan (sotilgan) pul +
  /// ombordagi sotilmagan materiallar "sotilsa tushadigan" qiymati -
  /// ishchilar balansi - teraklar xarajati
  double get netProfitEstimated =>
      totalDispatchRevenue + potentialStockValue - totalWorkersBalance - totalTerakCosts;

  /// Sof daromad (haqiqiy) = faqat haqiqatda yuk chiqarilgan materiallardan
  /// tushgan pul - ishchilar balansi - teraklar xarajati
  double get netProfitActual => totalDispatchRevenue - totalWorkersBalance - totalTerakCosts;

  /// Sozlamada tanlangan usulga qarab sof daromad
  double get netProfit => useActualRevenueForProfit ? netProfitActual : netProfitEstimated;

  /// Ombordagi barcha materiallar (barcha teraklar bo'yicha) hozir sotilsa
  /// qancha pul tushishi mumkinligi (har birining o'z terak narxi bo'yicha)
  double get potentialStockValue => terakMaterials.fold<double>(
      0, (sum, s) => sum + s.quantity * (s.sellingPrice ?? 0));

  // ---------- XARAJATLAR (eski, umumiy - endi ishlatilmaydi, lekin saqlanadi) ----------
  Future<void> addExpense({
    required String type,
    required double amount,
    required DateTime date,
    String note = '',
  }) async {
    final expense = Expense(
      id: _uuid.v4(),
      type: type,
      amount: amount,
      date: date,
      note: note,
    );
    await _db.insert('expenses', expense.toMap());
    expenses.insert(0, expense);
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    await _db.delete('expenses', id);
    expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  List<Expense> expensesInRange(DateTimeRange? range) {
    if (range == null) return expenses;
    return expenses
        .where((e) =>
            !e.date.isBefore(range.start) &&
            !e.date.isAfter(range.end.add(const Duration(days: 1))))
        .toList();
  }

  // ---------- TERAKLAR ----------
  Future<void> addTerak({
    required String name,
    required DateTime purchaseDate,
    required double purchasePrice,
    double resCount = 0,
    String note = '',
  }) async {
    final terak = Terak(
      id: _uuid.v4(),
      name: name,
      purchaseDate: purchaseDate,
      purchasePrice: purchasePrice,
      resCount: resCount,
      note: note,
      createdAt: DateTime.now(),
    );
    await _db.insert('teraks', terak.toMap());
    teraks.insert(0, terak);

    // standart materiallarni (Vassa, Kvadrat, Dona, Bay) shu terakka qo'shamiz
    const defaultNames = ['Vassa', 'Kvadrat', 'Dona', 'Bay'];
    for (final defName in defaultNames) {
      MaterialItem? match;
      try {
        match = materials.firstWhere((m) => m.name == defName);
      } catch (_) {
        match = null;
      }
      if (match != null) {
        await addMaterialToTerak(terak.id, match.id);
      }
    }

    notifyListeners();
  }

  /// Terakning barcha maydonlarini (nomi, sanasi, narxi, res soni) tahrirlash
  Future<void> updateTerak(
    String terakId, {
    String? name,
    double? resCount,
    double? purchasePrice,
    DateTime? purchaseDate,
  }) async {
    final idx = teraks.indexWhere((t) => t.id == terakId);
    if (idx == -1) return;
    final updated = teraks[idx].copyWith(
      name: name,
      resCount: resCount,
      purchasePrice: purchasePrice,
      purchaseDate: purchaseDate,
    );
    teraks[idx] = updated;
    await _db.update('teraks', updated.toMap(), terakId);
    notifyListeners();
  }

  /// Terakni va u bilan bog'liq barcha ma'lumotlarni (xarajatlar, ombor, yuk,
  /// zakazlar) o'chiradi. Ishchilarning ishlagan puli o'chirilmaydi - faqat
  /// shu terak bilan bog'liqligi olib tashlanadi (ular balansiga tegmaydi).
  Future<void> deleteTerak(String terakId) async {
    for (final e in workEntries.where((e) => e.terakId == terakId).toList()) {
      final idx = workEntries.indexWhere((x) => x.id == e.id);
      if (idx == -1) continue;
      final updated = WorkEntry(
        id: e.id,
        workerId: e.workerId,
        workType: e.workType,
        amount: e.amount,
        date: e.date,
        materialId: e.materialId,
        materialQty: e.materialQty,
        rows: e.rows,
        terakId: null,
        isGroupWork: e.isGroupWork,
        note: e.note,
      );
      workEntries[idx] = updated;
      await _db.update('work_entries', updated.toMap(), updated.id);
    }

    for (final c in terakCostsFor(terakId)) {
      await _db.delete('terak_costs', c.id);
    }
    terakCosts.removeWhere((c) => c.terakId == terakId);

    for (final s in stocksForTerak(terakId)) {
      await _db.delete('terak_materials', s.id);
    }
    terakMaterials.removeWhere((s) => s.terakId == terakId);

    for (final d in dispatchesForTerak(terakId)) {
      await _db.delete('dispatches', d.id);
    }
    dispatches.removeWhere((d) => d.terakId == terakId);

    for (final o in ordersForTerak(terakId)) {
      await _db.delete('orders', o.id);
    }
    orders.removeWhere((o) => o.terakId == terakId);

    await _db.delete('teraks', terakId);
    teraks.removeWhere((t) => t.id == terakId);

    notifyListeners();
  }

  Future<void> addTerakCost({
    required String terakId,
    required String type,
    required double amount,
    required DateTime date,
    String note = '',
    double? reysCount,
    double? pricePerReys,
  }) async {
    final cost = TerakCost(
      id: _uuid.v4(),
      terakId: terakId,
      type: type,
      amount: amount,
      date: date,
      note: note,
      reysCount: reysCount,
      pricePerReys: pricePerReys,
    );
    await _db.insert('terak_costs', cost.toMap());
    terakCosts.insert(0, cost);
    notifyListeners();
  }

  Future<void> updateTerakCost(
    String id, {
    required String type,
    required double amount,
    required DateTime date,
    double? reysCount,
    double? pricePerReys,
  }) async {
    final idx = terakCosts.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    final updated = TerakCost(
      id: id,
      terakId: terakCosts[idx].terakId,
      type: type,
      amount: amount,
      date: date,
      note: terakCosts[idx].note,
      reysCount: reysCount,
      pricePerReys: pricePerReys,
    );
    terakCosts[idx] = updated;
    await _db.update('terak_costs', updated.toMap(), id);
    notifyListeners();
  }

  /// Shu terak uchun "Res olib kelish" xarajatlaridan avtomatik hisoblangan
  /// jami res soni
  double terakResCount(String terakId) => terakCostsFor(terakId)
      .where((c) => c.reysCount != null)
      .fold<double>(0, (sum, c) => sum + c.reysCount!);

  /// Shu terakda "Sartirofka" ish turi bo'yicha allaqachon ishlatilgan res
  /// soni. 1 ta res = 1 ta sartirofka ishi. Guruh ishida bir nechta ishchi
  /// bitta umumiy ishni bajarsa ham - bu FAQAT 1 ta res sifatida sanaladi
  /// (har bir ishchi uchun alohida emas).
  double terakSartirofkaCount(String terakId) {
    final entries =
        workEntriesForTerak(terakId).where((e) => e.workType == 'Sartirofka');
    double count = 0;
    final seenGroups = <String>{};
    for (final e in entries) {
      if (e.isGroupWork) {
        final key = '${e.date.toIso8601String()}_${e.note}';
        if (!seenGroups.contains(key)) {
          seenGroups.add(key);
          count += 1;
        }
      } else {
        count += 1;
      }
    }
    return count;
  }

  /// Shu terakda hali qancha "Sartirofka" qilish mumkinligi (res sonidan
  /// ishlatilganini ayirib)
  double terakAvailableRes(String terakId) {
    final available = terakResCount(terakId) - terakSartirofkaCount(terakId);
    return available < 0 ? 0 : available;
  }

  List<TerakCost> terakCostsFor(String terakId) =>
      terakCosts.where((c) => c.terakId == terakId).toList();

  Future<void> deleteTerakCost(String id) async {
    await _db.delete('terak_costs', id);
    terakCosts.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  List<WorkEntry> workEntriesForTerak(String terakId) =>
      workEntries.where((e) => e.terakId == terakId).toList();

  /// Shu terakdan chiqqan har bir material turi bo'yicha jami miqdor
  /// (hozir omborda bor - endi yuk chiqarilgan qismi ayrilgan holda)
  Map<String, double> terakMaterialsProduced(String terakId) {
    final result = <String, double>{};
    for (final s in stocksForTerak(terakId)) {
      result[s.materialId] = s.quantity;
    }
    return result;
  }

  /// Shu terakdan chiqqan materiallarning sotish narxi bo'yicha umumiy qiymati
  double terakMaterialsValue(String terakId) => stocksForTerak(terakId)
      .fold<double>(0, (sum, s) => sum + s.quantity * (s.sellingPrice ?? 0));

  /// Shu terak uchun ishchilarga to'langan/hisoblangan pul
  double terakLaborCost(String terakId) => workEntriesForTerak(terakId)
      .fold<double>(0, (sum, e) => sum + e.amount);

  /// Shu terakning qo'shimcha xarajatlari jami (tashish va h.k.)
  double terakAdditionalCostsTotal(String terakId) =>
      terakCostsFor(terakId).fold<double>(0, (sum, c) => sum + c.amount);

  /// Shu terak uchun umumiy xarajat: sotib olish narxi + qo'shimcha xarajatlar + ishchilar puli
  double terakTotalCost(String terakId) {
    final terak = teraks.firstWhere((t) => t.id == terakId,
        orElse: () => Terak(
            id: '',
            name: '',
            purchaseDate: DateTime.now(),
            purchasePrice: 0,
            createdAt: DateTime.now()));
    return terak.purchasePrice +
        terakAdditionalCostsTotal(terakId) +
        terakLaborCost(terakId);
  }

  /// Shu terak uchun haqiqatda yuk chiqarilgan (sotilgan) materiallardan
  /// tushgan pul
  double terakDispatchRevenue(String terakId) => dispatchesForTerak(terakId)
      .fold<double>(0, (sum, d) => sum + d.totalRevenue);

  /// Shu terakning foydasi (taxminiy) = yuk chiqarilgan (sotilgan) pul +
  /// omborda turgan materiallar "sotilsa tushadigan" qiymati - umumiy xarajat
  double terakProfitEstimated(String terakId) =>
      terakDispatchRevenue(terakId) + terakMaterialsValue(terakId) - terakTotalCost(terakId);

  /// Shu terakning foydasi (haqiqiy) = faqat haqiqatda yuk chiqarilgan
  /// materiallardan tushgan pul - umumiy xarajat
  double terakProfitActual(String terakId) =>
      terakDispatchRevenue(terakId) - terakTotalCost(terakId);

  /// Sozlamada tanlangan usulga qarab shu terakning foydasi
  double terakProfit(String terakId) => useActualRevenueForProfit
      ? terakProfitActual(terakId)
      : terakProfitEstimated(terakId);

  // ---------- ZAKAZLAR ----------
  Future<void> addOrder({
    required String terakId,
    required String materialId,
    required double quantity,
    required String customerName,
    required String phone,
    String address = '',
    required DateTime dueDate,
  }) async {
    final order = OrderItem(
      id: _uuid.v4(),
      terakId: terakId,
      materialId: materialId,
      quantity: quantity,
      customerName: customerName,
      phone: phone,
      address: address,
      dueDate: dueDate,
      createdAt: DateTime.now(),
    );
    await _db.insert('orders', order.toMap());
    orders.add(order);
    orders.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    notifyListeners();
    await checkNotifications();
  }

  Future<void> updateOrder(
    String id, {
    required String materialId,
    required double quantity,
    required String customerName,
    required String phone,
    String address = '',
    required DateTime dueDate,
  }) async {
    final idx = orders.indexWhere((o) => o.id == id);
    if (idx == -1) return;
    final old = orders[idx];
    final updated = OrderItem(
      id: id,
      terakId: old.terakId,
      materialId: materialId,
      quantity: quantity,
      customerName: customerName,
      phone: phone,
      address: address,
      dueDate: dueDate,
      isCompleted: old.isCompleted,
      createdAt: old.createdAt,
    );
    orders[idx] = updated;
    orders.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    await _db.update('orders', updated.toMap(), id);
    notifyListeners();
    await checkNotifications();
  }

  Future<void> deleteOrder(String id) async {
    await _db.delete('orders', id);
    orders.removeWhere((o) => o.id == id);
    notifyListeners();
  }

  List<OrderItem> ordersForTerak(String terakId) =>
      orders.where((o) => o.terakId == terakId).toList();

  Future<void> toggleOrderCompleted(String orderId) async {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final updated = orders[idx].copyWith(isCompleted: !orders[idx].isCompleted);
    orders[idx] = updated;
    await _db.update('orders', updated.toMap(), orderId);
    notifyListeners();
  }

  // ---------- BILDIRISHNOMALAR ----------
  Future<void> checkNotifications() async {
    bool changed = false;
    for (var i = 0; i < orders.length; i++) {
      final order = orders[i];
      if (order.isCompleted) continue;

      final material = materialById(order.materialId);
      final currentQty = terakMaterialQty(order.terakId, order.materialId);

      // material yetarlicha to'planganmi?
      if (!order.notifiedReady && currentQty >= order.quantity) {
        await NotificationService.instance.show(
          "Zakaz uchun material tayyor",
          "${order.customerName} uchun ${material?.name ?? ''} materiali yetarli miqdorda (${order.quantity.toStringAsFixed(0)} ${material?.unit ?? ''}) to'plandi.",
        );
        orders[i] = order.copyWith(notifiedReady: true);
        await _db.update('orders', orders[i].toMap(), order.id);
        changed = true;
      }

      // muddat 2 kun yoki kamroq qolganmi?
      final daysLeft = order.dueDate.difference(DateTime.now()).inHours / 24;
      if (!order.notifiedDueSoon && daysLeft <= 2 && daysLeft >= 0) {
        await NotificationService.instance.show(
          "Zakaz muddati yaqinlashmoqda",
          "${order.customerName} uchun zakaz muddatiga ${daysLeft.ceil()} kun qoldi.",
        );
        orders[i] = orders[i].copyWith(notifiedDueSoon: true);
        await _db.update('orders', orders[i].toMap(), order.id);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  /// Bosh sahifada ko'rsatish uchun: bajarilmagan va diqqat talab qiladigan zakazlar ro'yxati
  /// (terakId berilsa - faqat shu terak uchun, aks holda barchasi)
  List<OrderItem> attentionOrdersFor(String? terakId) {
    final now = DateTime.now();
    return orders.where((o) {
      if (o.isCompleted) return false;
      if (terakId != null && o.terakId != terakId) return false;
      final ready = terakMaterialQty(o.terakId, o.materialId) >= o.quantity;
      final dueSoon = o.dueDate.difference(now).inHours / 24 <= 2;
      return ready || dueSoon;
    }).toList();
  }

  List<OrderItem> get attentionOrders => attentionOrdersFor(null);

  Terak? terakById(String id) {
    try {
      return teraks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}
