import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/language_provider.dart';

/// Butun ilova uchun ozbek/rus interfeys matnlari.
/// Foydalanish: AppText.t(context, 'navHome')
class AppText {
  static const Map<String, Map<String, String>> _dict = {
    // Umumiy
    'appTitle': {'uz': 'Plaramma Boshqaruvi', 'ru': 'Управление Plaramma'},
    'save': {'uz': 'Saqlash', 'ru': 'Сохранить'},
    'cancel': {'uz': 'Bekor qilish', 'ru': 'Отмена'},
    'add': {'uz': "Qo'shish", 'ru': 'Добавить'},
    'confirm': {'uz': 'Tasdiqlash', 'ru': 'Подтвердить'},
    'delete': {'uz': "O'chirish", 'ru': 'Удалить'},
    'all': {'uz': 'Barchasi', 'ru': 'Все'},
    'dateLabel': {'uz': 'Sana', 'ru': 'Дата'},
    'noteOptional': {'uz': 'Izoh', 'ru': 'Примечание'},
    'phoneNumber': {'uz': 'Telefon raqami', 'ru': 'Номер телефона'},

    // Pastki navigatsiya
    'navHome': {'uz': 'Bosh sahifa', 'ru': 'Главная'},
    'navWorkers': {'uz': 'Ishchilar', 'ru': 'Работники'},
    'workersListTitle': {'uz': 'Ishchilar ro\'yxati', 'ru': 'Список работников'},
    'addWorkerButton': {'uz': "Ishchi qo'shish", 'ru': 'Добавить работника'},
    'newWorkerTitle': {'uz': 'Yangi ishchi', 'ru': 'Новый работник'},
    'editWorkerTitle': {'uz': 'Ishchini tahrirlash', 'ru': 'Редактировать работника'},
    'deleteWorkerConfirmBody': {
      'uz': "Bu ishchi ro'yxatdan o'chiriladi (oldingi ish/to'lov tarixi saqlanib qoladi). Davom etasizmi?",
      'ru': 'Этот работник будет удалён из списка (история работ/выплат сохранится). Продолжить?',
    },
    'noWorkersInList': {'uz': "Hali ishchilar yo'q", 'ru': 'Пока нет работников'},
    'noWorkersHint': {
      'uz': "Avval 'Ishchilar' bo'limidan ishchi qo'shing",
      'ru': "Сначала добавьте работника в разделе 'Работники'",
    },
    'navDailyWork': {'uz': 'Kunlik ishlar', 'ru': 'Дневные работы'},
    'navPayment': {'uz': 'Pul berish', 'ru': 'Выплаты'},
    'navMaterials': {'uz': 'Materiallar', 'ru': 'Материалы'},
    'navExpenses': {'uz': 'Xarajatlar', 'ru': 'Расходы'},

    // Bosh sahifa
    'workersBalance': {'uz': 'Ishchilar balansi', 'ru': 'Баланс работников'},
    'workersBalanceSubtitle': {
      'uz': "Bu summa hali ishchilarga to'lanmagan",
      'ru': 'Эта сумма ещё не выплачена работникам',
    },
    'netProfit': {'uz': 'Sof daromad', 'ru': 'Чистая прибыль'},
    'totalRevenue': {'uz': 'Sotuvdan tushgan', 'ru': 'Выручка от продаж'},
    'stockValue': {'uz': 'Ombordagi materiallar qiymati', 'ru': 'Стоимость материалов на складе'},
    'stockValueSubtitle': {
      'uz': 'Hammasi sotilsa tushadigan pul',
      'ru': 'Сумма при продаже всех материалов',
    },
    'inventoryTitle': {'uz': 'Ombordagi materiallar', 'ru': 'Материалы на складе'},
    'allTeraksOption': {'uz': 'Barchasi', 'ru': 'Все'},
    'terakSelectorLabel': {'uz': 'Terak', 'ru': 'Бревно'},
    'terakCostsLabel': {
      'uz': 'Umumiy xarajatlar',
      'ru': 'Общие расходы',
    },
    'materialPotentialValueLabel': {
      'uz': 'Sotilsa tushadigan pul',
      'ru': 'Сумма при продаже материалов',
    },
    'dispatchRevenueLabel': {
      'uz': 'Yukdan tushgan pul',
      'ru': 'Выручка от отгрузок',
    },
    'profitCalcModeLabel': {
      'uz': 'Sof daromadni hisoblash usuli',
      'ru': 'Способ расчёта чистой прибыли',
    },
    'profitModeEstimated': {'uz': 'Taxminiy', 'ru': 'Примерный'},
    'profitModeEstimatedDesc': {
      'uz': "Sotilsa tushadigan pul (ombordagi mavjud materiallar) bo'yicha",
      'ru': 'По сумме при продаже (материалы на складе)',
    },
    'profitModeActual': {'uz': 'Yuk orqali', 'ru': 'По отгрузкам'},
    'profitModeActualDesc': {
      'uz': "Faqat haqiqatda yuk chiqarilgan (sotilgan) materiallar bo'yicha",
      'ru': 'Только по фактически отгруженным материалам',
    },
    'quantityDisplayModeLabel': {
      'uz': "Materiallarni ko'rish usuli",
      'ru': 'Способ отображения материалов',
    },
    'quantityDisplayModePiece': {'uz': 'Donada', 'ru': 'В штуках'},
    'quantityDisplayModePieceDesc': {
      'uz': "Barcha miqdorlar dona (yoki qator) sifatida ko'rsatiladi",
      'ru': 'Все количества показываются в штуках',
    },
    'quantityDisplayModeCube': {'uz': 'Kubda', 'ru': 'В кубах'},
    'quantityDisplayModeCubeDesc': {
      'uz':
          "O'lchami kiritilgan materiallar kub (m³) da ko'rsatiladi (dona bo'yicha hisoblanadi)",
      'ru': 'Материалы с указанными размерами показываются в м³',
    },
    'materialDimensionsLabel': {
      'uz': "Taxta o'lchamlari (sm) - ixtiyoriy",
      'ru': 'Размеры доски (см) - необязательно',
    },
    'materialDimensionsHint': {
      'uz':
          "Kiritilsa, 1 dona taxtaning kubi avtomatik hisoblanadi va dona/kub aylantirish mumkin bo'ladi",
      'ru': 'Если указано, объём одной доски рассчитывается автоматически',
    },
    'thicknessLabel': {'uz': 'Qalinligi', 'ru': 'Толщина'},
    'widthLabel': {'uz': 'Eni', 'ru': 'Ширина'},
    'lengthLabel': {'uz': 'Uzunligi', 'ru': 'Длина'},
    'pieceVolumeLabel': {'uz': '1 dona hajmi', 'ru': 'Объём 1 шт'},
    'unitPiece': {'uz': 'dona', 'ru': 'шт'},
    'unitCube': {'uz': 'kub (m³)', 'ru': 'куб (м³)'},
    'dispatchUnitLabel': {'uz': 'Qaysi birlikda', 'ru': 'В какой единице'},
    'noCubeConversionWarning': {
      'uz': "Bu materialga o'lcham kiritilmagan, kubda sotib bo'lmaydi",
      'ru': 'У этого материала не указаны размеры, продажа в м³ недоступна',
    },
    'salaryTypeLabel': {'uz': "To'lash usuli", 'ru': 'Способ оплаты'},
    'salaryTypePiecework': {'uz': "Ishiga qarab", 'ru': 'Сдельно'},
    'salaryTypeDaily': {'uz': 'Kunlik maosh', 'ru': 'Дневная зарплата'},
    'salaryTypeWeekly': {'uz': 'Haftalik maosh', 'ru': 'Недельная зарплата'},
    'salaryTypeMonthly': {'uz': 'Oylik maosh', 'ru': 'Месячная зарплата'},
    'fixedWageAmountLabel': {'uz': 'Maosh summasi', 'ru': 'Сумма зарплаты'},
    'fixedWageAmountHint': {
      'uz':
          "Faqat ma'lumot uchun - avtomatik hisoblanmaydi, pul berish orqali qo'lda to'lanadi",
      'ru': 'Только для справки - оплачивается вручную через выплаты',
    },
    'materialPricesTab': {'uz': 'Narxlar', 'ru': 'Цены'},
    'fixedSalaryNoPricesNote': {
      'uz':
          "Bu ishchi belgilangan maosh oladi (kunlik/haftalik/oylik), shuning uchun material narxlari unga tegishli emas",
      'ru': 'Этот работник получает фиксированную зарплату, цены на материалы к нему не относятся',
    },
    'customPriceSet': {'uz': 'Maxsus narx', 'ru': 'Особая цена'},
    'usingDefaultPrice': {'uz': 'Standart narx', 'ru': 'Стандартная цена'},
    'customPriceHint': {
      'uz':
          "Bu ishchi uchun shu materialga maxsus narx. Bo'sh qoldirilsa - terakdagi standart ishchi narxi ishlatiladi",
      'ru': 'Особая цена для этого работника. Если не задано - используется стандартная цена',
    },
    'useDefaultPrice': {'uz': "Standartga qaytarish", 'ru': 'Сбросить к стандартной'},
    'cubeSellingPriceOptional': {
      'uz': '1 m³ narxi (ixtiyoriy)',
      'ru': 'Цена за 1 м³ (необязательно)',
    },
    'cubePriceHint': {
      'uz':
          "Agar kiritilsa, kubda sotishda shu narx ishlatiladi (dona narxidan mustaqil)",
      'ru': 'Если указано, используется при продаже в м³',
    },
    'cubePriceUnit': {'uz': '1 m³ narxi', 'ru': 'Цена за 1 м³'},
    'noCubePriceSetWarning': {
      'uz':
          "Bu material uchun kub narxi belgilanmagan - dona narxidan hosila qilib hisoblanmoqda",
      'ru': 'Цена за м³ не задана - рассчитывается приблизительно из цены за штуку',
    },
    'perCubeOption': {'uz': 'Kub metr', 'ru': 'Кубометр'},
    'cubePricingSectionTitle': {
      'uz': "Kub (m³) narxi - ixtiyoriy",
      'ru': 'Цена за м³ - необязательно',
    },
    'cubePricingSectionHint': {
      'uz':
          "Kiritilsa, ish qo'shishda va yuk chiqarishda 'Kub' birligini ham tanlash mumkin bo'ladi",
      'ru': "Если указано, при добавлении работы и отгрузке можно будет выбрать единицу 'Куб'",
    },
    'unitVolumeLabel': {'uz': '1 dona necha m³', 'ru': 'Объём 1 шт (м³)'},
    'unitVolumeHint': {
      'uz': "Bitta taxta/dona necha kub metr ekanini kiriting",
      'ru': 'Укажите объём одной доски/штуки в кубометрах',
    },
    'cubeDimensionsRequiredHint': {
      'uz':
          "Kub bo'yicha hisoblash uchun taxta o'lchamlarini kiriting (shundan 1 dona hajmi hisoblanadi)",
      'ru': 'Для расчёта по кубометрам укажите размеры доски',
    },
    'workerPricePerCube': {'uz': 'Ishchi narxi (1 m³)', 'ru': 'Цена рабочему (1 м³)'},
    'sellingPricePerCube': {'uz': 'Sotish narxi (1 m³)', 'ru': 'Цена продажи (1 м³)'},
    'workerPricePerRow': {'uz': 'Ishchi narxi (1 qator)', 'ru': 'Цена рабочему (1 ряд)'},
    'sellingPricePerRow': {'uz': 'Sotish narxi (1 qator)', 'ru': 'Цена продажи (1 ряд)'},
    'workerPricePerPiece': {'uz': 'Ishchi narxi (1 dona)', 'ru': 'Цена рабочему (1 шт)'},
    'sellingPricePerPiece': {'uz': 'Sotish narxi (1 dona)', 'ru': 'Цена продажи (1 шт)'},
    'additionalCostsListTitle': {
      'uz': "Xarajatlar",
      'ru': 'Расходы',
    },
    'noAdditionalCostsYet': {
      'uz': "Hali xarajat yo'q",
      'ru': 'Пока нет расходов',
    },
    'deleteConfirmTitle': {'uz': "O'chirishni tasdiqlang", 'ru': 'Подтвердите удаление'},
    'deleteTerakConfirmBody': {
      'uz': "Bu terak va unga bog'liq barcha ombor/yuk/zakaz ma'lumotlari o'chadi. Ishchilar puliga tegmaydi. Davom etasizmi?",
      'ru': 'Это бревно и все связанные данные (склад/отгрузки/заказы) будут удалены. Баланс работников не изменится. Продолжить?',
    },
    'deleteCostConfirmBody': {
      'uz': "Bu xarajat yozuvi o'chiriladi. Davom etasizmi?",
      'ru': 'Эта запись расхода будет удалена. Продолжить?',
    },
    'deleteWorkEntryConfirmBody': {
      'uz': "Bu ish yozuvi o'chiriladi. Davom etasizmi?",
      'ru': 'Эта запись о работе будет удалена. Продолжить?',
    },
    'deleteMaterialConfirmBody': {
      'uz': "Bu material shu terakdan olib tashlanadi (ombor tarixi yo'qoladi). Davom etasizmi?",
      'ru': 'Этот материал будет удалён из данного бревна. Продолжить?',
    },
    'weeklyDispatchTitle': {
      'uz': "So'nggi 7 kunlik yuk chiqarish",
      'ru': 'Отгрузки за последние 7 дней',
    },
    'attentionOrdersTitle': {
      'uz': 'Diqqat talab qiladigan zakazlar',
      'ru': 'Заказы, требующие внимания',
    },
    'materialReady': {'uz': 'materiali tayyor', 'ru': 'материал готов'},
    'dueDateLabel': {'uz': 'Muddat', 'ru': 'Срок'},

    // Kunlik ishlar
    'addWork': {'uz': "Ish qo'shish", 'ru': 'Добавить работу'},
    'generalWorkTitle': {'uz': 'Umumiy ishlar', 'ru': 'Общие работы'},
    'entriesSuffix': {'uz': 'ta yozuv', 'ru': 'записей'},
    'noEntries': {'uz': "Hali ish yozuvlari yo'q", 'ru': 'Записей о работе пока нет'},
    'newWorkTitle': {'uz': "Yangi ish qo'shish", 'ru': 'Новая работа'},
    'singleWork': {'uz': 'Yakka ish', 'ru': 'Индивидуальная'},
    'groupWork': {'uz': 'Guruh ishi', 'ru': 'Групповая'},
    'workerLabel': {'uz': 'Ishchi', 'ru': 'Работник'},
    'selectWorker': {'uz': 'Ishchini tanlang', 'ru': 'Выберите работника'},
    'addNewWorker': {'uz': "Yangi ishchi qo'shish", 'ru': 'Добавить работника'},
    'workerName': {'uz': 'Ishchi ismi', 'ru': 'Имя работника'},
    'chooseFromList': {'uz': "Ro'yxatdan tanlash", 'ru': 'Выбрать из списка'},
    'workTypeLabel': {
      'uz': 'Ish turi',
      'ru': 'Вид работы',
    },
    'customWorkTypeOption': {'uz': "Boshqa (o'zingiz kiriting)", 'ru': 'Другое (введите сами)'},
    'materialWorkTypeOption': {'uz': 'Material', 'ru': 'Материал'},
    'customWorkTypeLabel': {'uz': 'Ish turi nomi', 'ru': 'Название вида работы'},
    'addWorkTypeToListLabel': {
      'uz': "Bu ish turini ro'yxatga qo'shish",
      'ru': 'Добавить этот вид работы в список',
    },
    'enterWorkType': {'uz': 'Ish turini kiriting', 'ru': 'Введите вид работы'},
    'producesMaterialQuestion': {
      'uz': 'Bu ish material chiqardimi?',
      'ru': 'Эта работа произвела материал?',
    },
    'producesMaterialSubtitle': {
      'uz': 'Masalan: vassa, kvadrat, dona',
      'ru': 'Например: доска, плитка, штука',
    },
    'amountLabel': {'uz': "Summasi", 'ru': 'Сумма'},
    'enterAmount': {'uz': 'Summani kiriting', 'ru': 'Введите сумму'},
    'enterValidNumber': {'uz': "To'g'ri son kiriting", 'ru': 'Введите верное число'},
    'materialTypeLabel': {'uz': 'Material turi', 'ru': 'Тип материала'},
    'chooseMaterial': {'uz': 'Materialni tanlang', 'ru': 'Выберите материал'},
    'unitsPerRowLabel': {'uz': '1 qatorda nechta', 'ru': 'Сколько в 1 ряду'},
    'rowsLabel': {'uz': 'Nechta qator', 'ru': 'Сколько рядов'},
    'addedToStock': {'uz': "Omborga qo'shiladi:", 'ru': 'Будет добавлено на склад:'},
    'howManyProduced': {'uz': 'Necha', 'ru': 'Сколько'},
    'howManyM3Produced': {'uz': 'Necha m³ chiqardi', 'ru': 'Сколько м³ произвёл'},
    'cubeCalcModeLabel': {
      'uz': "Kub bo'yicha hisoblash turi",
      'ru': 'Способ расчёта по кубометрам',
    },
    'cubeCalcModeDirect': {'uz': "To'g'ridan-to'g'ri m³", 'ru': 'Напрямую в м³'},
    'cubeCalcModeDirectDesc': {
      'uz':
          "Ish qo'shishda ishchi to'g'ridan-to'g'ri necha m³ ekanini kiritadi (masalan '1' = 1 m³)",
      'ru': 'При добавлении работы вводится сразу количество в м³',
    },
    'cubeCalcModeDerived': {'uz': "Dona sonidan (o'lchamdan)", 'ru': 'Из штук (по размеру)'},
    'cubeCalcModeDerivedDesc': {
      'uz':
          "Ish qo'shishda ishchi necha DONA chiqarganini kiritadi, tizim taxta o'lchamidan kelib chiqib avtomatik m³ga aylantiradi",
      'ru': 'Вводится количество штук, объём считается автоматически по размеру доски',
    },
    'dimensionUnitLabel': {
      'uz': "Taxta o'lchami birligi",
      'ru': 'Единица измерения размера доски',
    },
    'dimensionUnitHint': {
      'uz':
          "Material qo'shishda qalinlik/eni/uzunlik shu birlikda kiritiladi",
      'ru': 'При добавлении материала размеры вводятся в этой единице',
    },
    'languageGroupTitle': {'uz': 'Til', 'ru': 'Язык'},
    'calcGroupTitle': {'uz': 'Hisoblash sozlamalari', 'ru': 'Настройки расчёта'},
    'subscriptionGroupTitle': {'uz': 'Obuna', 'ru': 'Подписка'},
    'subscriptionActiveLabel': {'uz': 'Obuna faol', 'ru': 'Подписка активна'},
    'subscriptionExpiredLabel': {
      'uz': "Obuna muddati tugagan",
      'ru': 'Срок подписки истёк',
    },
    'daysShort': {'uz': 'kun', 'ru': 'дн'},
    'hoursShort': {'uz': 'soat', 'ru': 'ч'},
    'noCardSavedHint': {
      'uz': "Hali karta qo'shilmagan",
      'ru': 'Карта ещё не добавлена',
    },
    'addCardButton': {'uz': "Karta qo'shish", 'ru': 'Добавить карту'},
    'removeCard': {'uz': "Kartani o'chirish", 'ru': 'Удалить карту'},
    'paySubscription': {'uz': "To'lov qilish", 'ru': 'Оплатить'},
    'paySubscriptionConfirmBody': {
      'uz': "1 oylik obuna uchun to'lov amalga oshiriladi, karta:",
      'ru': 'Будет произведена оплата подписки на 1 месяц, карта:',
    },
    'paymentSuccessDemo': {
      'uz': "To'lov muvaffaqiyatli o'tdi (demo) - obuna 1 oyga uzaytirildi",
      'ru': 'Оплата прошла успешно (демо) - подписка продлена на 1 месяц',
    },
    'subscriptionDemoNotice': {
      'uz':
          "Demo rejim: karta ma'lumotlari faqat shu qurilmada saqlanadi, haqiqiy to'lov olinmaydi",
      'ru': 'Демо-режим: данные карты хранятся только на этом устройстве, реальная оплата не производится',
    },
    'cardNumberLabel': {'uz': 'Karta raqami', 'ru': 'Номер карты'},
    'cardExpiryLabel': {'uz': 'Amal qilish muddati', 'ru': 'Срок действия'},
    'cardHolderLabel': {'uz': 'Karta egasi', 'ru': 'Владелец карты'},
    'enterValidCardNumber': {
      'uz': "To'g'ri karta raqamini kiriting",
      'ru': 'Введите корректный номер карты',
    },
    'produced': {'uz': 'chiqardi', 'ru': 'произведено'},
    'computedPay': {'uz': "Hisoblangan to'lov", 'ru': 'Рассчитанная оплата'},
    'workNameLabel': {'uz': 'Ish nomi', 'ru': 'Название работы'},
    'participantsLabel': {'uz': 'Ishtirokchilar', 'ru': 'Участники'},
    'noWorkersYet': {
      'uz': "Hali ishchilar yo'q. Avval 'Yakka ish' orqali ishchi qo'shing.",
      'ru': "Пока нет работников. Сначала добавьте через 'Индивидуальная'.",
    },
    'workCountLabel': {'uz': 'Ish soni', 'ru': 'Количество работ'},
    'pricePerWorkLabel': {'uz': "1 ish narxi", 'ru': 'Цена за 1 работу'},
    'payFullToEachLabel': {
      'uz': "Har biriga to'liq summa to'lansin (bo'linmasin)",
      'ru': 'Каждому выплатить полную сумму (не делить)',
    },
    'totalAmount': {'uz': 'Jami summa', 'ru': 'Общая сумма'},
    'perPersonLabel': {'uz': 'Har bir kishiga', 'ru': 'На каждого'},
    'personsSuffix': {'uz': 'kishi', 'ru': 'чел.'},
    'selectAtLeastOne': {
      'uz': 'Kamida bitta ishchini tanlang',
      'ru': 'Выберите хотя бы одного работника',
    },
    'enterValidWorkCountPrice': {
      'uz': "Ish soni va narxni to'g'ri kiriting",
      'ru': 'Введите верное количество работ и цену',
    },
    'filterByName': {'uz': 'Ism boyicha', 'ru': 'По имени'},
    'filterByDate': {'uz': 'Sana boyicha', 'ru': 'По дате'},
    'groupBadge': {'uz': 'Guruh', 'ru': 'Группа'},
    'clearFilter': {'uz': 'Tozalash', 'ru': 'Сбросить'},

    // Pul berish
    'currentBalance': {'uz': 'Joriy balans', 'ru': 'Текущий баланс'},
    'noWorkFound': {'uz': 'Ish topilmadi', 'ru': 'Работы не найдены'},
    'payButton': {'uz': 'Pul berish', 'ru': 'Выплатить'},
    'workHistoryTab': {'uz': 'Qilgan ishlari', 'ru': 'Выполненные работы'},
    'paymentsHistoryTab': {'uz': "To'langan pullar", 'ru': 'История выплат'},
    'noPaymentsFound': {'uz': "Hali pul berilmagan", 'ru': 'Выплат пока не было'},
    'payToWorker': {'uz': 'ga pul berish', 'ru': ': выплата'},
    'enterValidAmount': {'uz': "To'g'ri summa kiriting", 'ru': 'Введите верную сумму'},

    // Materiallar
    'tabStock': {'uz': 'Ombor', 'ru': 'Склад'},
    'tabDispatch': {'uz': 'Yuk chiqarish', 'ru': 'Отгрузка'},
    'tabOrders': {'uz': 'Zakazlar', 'ru': 'Заказы'},
    'newMaterialType': {'uz': 'Yangi material turi', 'ru': 'Новый тип материала'},
    'nameLabel': {'uz': 'Nomi', 'ru': 'Название'},
    'unitLabel': {
      'uz': "O'lchov birligi",
      'ru': 'Единица измерения',
    },
    'pricingModeLabel': {'uz': 'Hisoblash turi', 'ru': 'Тип расчёта'},
    'perPieceOption': {'uz': "Dona bo'yicha", 'ru': 'По штукам'},
    'perRowOption': {'uz': "Qator bo'yicha", 'ru': 'По рядам'},
    'workerPriceRow': {
      'uz': "Ishchi narxi",
      'ru': 'Цена работнику',
    },
    'workerPriceUnit': {
      'uz': "Ishchi narxi",
      'ru': 'Цена работнику',
    },
    'sellingPriceOptional': {
      'uz': "Sotish narxi",
      'ru': 'Цена продажи',
    },
    'goalFor': {'uz': 'uchun maqsad', 'ru': ': цель'},
    'goalAmount': {'uz': 'Maqsad miqdori', 'ru': 'Целевое количество'},
    'setGoal': {'uz': "Maqsad qo'yish", 'ru': 'Установить цель'},
    'changeGoal': {'uz': "Maqsadni o'zgartirish", 'ru': 'Изменить цель'},
    'goalLabel': {'uz': 'Maqsad', 'ru': 'Цель'},
    'pricesButton': {'uz': 'Narxlar', 'ru': 'Цены'},
    'workerPriceChip': {'uz': 'Ishchi narxi', 'ru': 'Цена работнику'},
    'sellingPriceChip': {'uz': 'Sotish narxi', 'ru': 'Цена продажи'},
    'noSellingPrice': {
      'uz': "Sotish narxi qo'yilmagan",
      'ru': 'Цена продажи не установлена',
    },
    'noDispatchYet': {'uz': "Hali yuk chiqarilmagan", 'ru': 'Отгрузок пока не было'},
    'quantityLabel': {'uz': 'Miqdori', 'ru': 'Количество'},
    'sellingPriceUnit': {
      'uz': "Sotish narxi",
      'ru': 'Цена продажи',
    },
    'totalRevenueLabel': {'uz': 'Jami tushum', 'ru': 'Общая выручка'},
    'addressLabel': {'uz': 'Manzil', 'ru': 'Адрес'},
    'enterValidMaterialQty': {
      'uz': "Material va miqdorni to'g'ri kiriting",
      'ru': 'Верно укажите материал и количество',
    },
    'noOrdersYet': {'uz': "Hali zakazlar yo'q", 'ru': 'Пока нет заказов'},
    'addOrder': {'uz': "Zakaz qo'shish", 'ru': 'Добавить заказ'},
    'newOrderTitle': {'uz': 'Yangi zakaz', 'ru': 'Новый заказ'},
    'customerName': {'uz': 'Mijoz ismi', 'ru': 'Имя клиента'},
    'neededQty': {'uz': 'Kerakli miqdor', 'ru': 'Требуемое количество'},
    'fillAllFieldsCorrectly': {
      'uz': "Barcha maydonlarni to'g'ri to'ldiring",
      'ru': 'Заполните все поля верно',
    },

    // Xarajatlar
    'expenseType': {'uz': 'Xarajat turi', 'ru': 'Тип расхода'},
    'customExpense': {'uz': "Boshqa (o'zingiz kiriting)", 'ru': 'Другое (введите сами)'},
    'customExpenseLabel': {'uz': 'Xarajat nomi', 'ru': 'Название расхода'},
    'groupUnderOtherLabel': {
      'uz': "Bu xarajat umumiy 'Boshqa' turkumiga qo'shilsin",
      'ru': "Отнести этот расход к общей категории 'Другое'",
    },
    'totalExpenses': {'uz': 'Jami xarajatlar', 'ru': 'Общие расходы'},
    'noExpensesYet': {'uz': "Hali xarajatlar yo'q", 'ru': 'Пока нет расходов'},
    'addExpense': {'uz': "Xarajat qo'shish", 'ru': 'Добавить расход'},
    'newExpenseTitle': {'uz': 'Yangi xarajat', 'ru': 'Новый расход'},
    'fromDate': {'uz': 'Sanadan', 'ru': 'С даты'},
    'toDate': {'uz': 'Sanagacha', 'ru': 'По дату'},
    'expenseTransport': {'uz': 'Transport', 'ru': 'Транспорт'},
    'expenseFuel': {'uz': "Yoqilg'i", 'ru': 'Топливо'},
    'expenseRent': {'uz': 'Ijara', 'ru': 'Аренда'},
    'expenseTools': {'uz': 'Asbob-uskuna', 'ru': 'Инструменты'},
    'expenseRepair': {'uz': "Ta'mirlash", 'ru': 'Ремонт'},
    'expenseOther': {'uz': 'Boshqa', 'ru': 'Другое'},

    // Teraklar
    'navTeraklar': {'uz': 'Teraklar', 'ru': 'Бревна'},
    'terakNameLabel': {'uz': 'Terak nomi', 'ru': 'Название бревна'},
    'purchasePriceLabel': {'uz': 'Sotib olish narxi', 'ru': 'Цена покупки'},
    'purchaseDateLabel': {'uz': 'Sotib olingan sana', 'ru': 'Дата покупки'},
    'resCountLabel': {'uz': 'Res soni', 'ru': 'Количество рес'},
    'resUnitLabel': {'uz': 'res', 'ru': 'рес'},
    'addTerak': {'uz': "Terak qo'shish", 'ru': 'Добавить бревно'},
    'newTerakTitle': {'uz': 'Yangi terak', 'ru': 'Новое бревно'},
    'noTeraksYet': {'uz': "Hali teraklar yo'q", 'ru': 'Пока нет бревен'},
    'terakDetailTitle': {'uz': 'Terak tafsilotlari', 'ru': 'Детали бревна'},
    'additionalCosts': {'uz': "Qo'shimcha xarajatlar", 'ru': 'Дополнительные расходы'},
    'addCost': {'uz': "Xarajat qo'shish", 'ru': 'Добавить расход'},
    'noAdditionalCosts': {'uz': "Qo'shimcha xarajat yo'q", 'ru': 'Нет дополнительных расходов'},
    'costTypeTransport': {'uz': 'Tashish', 'ru': 'Транспортировка'},
    'costTypeResDelivery': {'uz': 'Res olib kelish', 'ru': 'Доставка рес'},
    'reysCountLabel': {'uz': 'Reys soni', 'ru': 'Количество рейсов'},
    'recipientNameLabel': {'uz': 'Ism', 'ru': 'Имя'},
    'noResAvailableError': {
      'uz': "Bu terakda bo'sh res yo'q, Sartirofka qo'sha olmaysiz",
      'ru': 'В этом бревне нет свободных рес, нельзя добавить Сартирофку',
    },
    'resRemainingLabel': {'uz': 'Qolgan res', 'ru': 'Осталось рес'},
    'pricePerReysLabel': {'uz': "1 reys narxi", 'ru': 'Цена за 1 рейс'},
    'editDispatchTitle': {'uz': 'Yukni tahrirlash', 'ru': 'Редактировать отгрузку'},
    'editOrderTitle': {'uz': 'Zakazni tahrirlash', 'ru': 'Редактировать заказ'},
    'editWorkEntryTitle': {'uz': 'Ishni tahrirlash', 'ru': 'Редактировать работу'},
    'editCostTitle': {'uz': 'Xarajatni tahrirlash', 'ru': 'Редактировать расход'},
    'totalExpensesLabel': {'uz': 'Umumiy xarajat', 'ru': 'Общие расходы'},
    'materialsProducedLabel': {'uz': 'Chiqqan materiallar', 'ru': 'Полученные материалы'},
    'noMaterialsYet': {'uz': "Hali material chiqmagan", 'ru': 'Материалы пока не получены'},
    'laborCostLabel': {'uz': 'Ishchilar puli', 'ru': 'Оплата работникам'},
    'terakTotalCostLabel': {'uz': 'Umumiy xarajat', 'ru': 'Общие затраты'},
    'terakProfitLabel': {'uz': 'Bu terak foydasi', 'ru': 'Прибыль с бревна'},
    'terakLabel': {'uz': 'Terak', 'ru': 'Бревно'},
    'noneOption': {'uz': "Yo'q", 'ru': 'Нет'},
    'selectTerakOptional': {'uz': "Terak (ixtiyoriy)", 'ru': 'Бревно (необязательно)'},
    'selectTerakRequired': {'uz': 'Terakni tanlang', 'ru': 'Выберите бревно'},
    'noTeraksYetShort': {
      'uz': "Avval 'Materiallar' bo'limidan terak qo'shing",
      'ru': "Сначала добавьте бревно в разделе 'Материалы'",
    },
    'editTerak': {'uz': 'Tahrirlash', 'ru': 'Редактировать'},
    'editTerakTitle': {'uz': 'Terakni tahrirlash', 'ru': 'Редактировать бревно'},
    'addMaterialToTerak': {'uz': "Material qo'shish", 'ru': 'Добавить материал'},
    'existingMaterialLabel': {'uz': 'Mavjud material turi', 'ru': 'Существующий тип материала'},
    'newMaterialOption': {'uz': "+ Yangi material turi", 'ru': '+ Новый тип материала'},
    'noMaterialsInTerak': {
      'uz': "Bu terakda hali material yo'q",
      'ru': 'В этом бревне пока нет материалов',
    },

    // PIN
    'pinTitle': {'uz': 'Ilovani himoyalash', 'ru': 'Защита приложения'},
    'pinPrompt': {
      'uz': "Davom etish uchun bir martalik parolni kiriting",
      'ru': 'Введите одноразовый пароль для продолжения',
    },
    'pinLabel': {'uz': 'Parol', 'ru': 'Пароль'},
    'pinWrong': {'uz': "Parol noto'g'ri", 'ru': 'Неверный пароль'},
    'pinButton': {'uz': 'Kirish', 'ru': 'Войти'},

    // Backup
    'backupTitle': {'uz': 'Zaxira nusxa', 'ru': 'Резервная копия'},
    'backupExport': {
      'uz': "Ma'lumotlarni saqlash (backup)",
      'ru': 'Сохранить данные (бэкап)',
    },
    'backupImport': {'uz': 'Zaxiradan tiklash', 'ru': 'Восстановить из копии'},
    'backupSuccess': {'uz': 'Zaxira nusxa saqlandi', 'ru': 'Резервная копия сохранена'},
    'restoreSuccess': {'uz': "Ma'lumotlar tiklandi", 'ru': 'Данные восстановлены'},
    'restoreConfirmTitle': {'uz': 'Diqqat', 'ru': 'Внимание'},
    'restoreConfirmBody': {
      'uz': "Joriy ma'lumotlar zaxiradagi bilan almashtiriladi. Davom etasizmi?",
      'ru': 'Текущие данные будут заменены данными из копии. Продолжить?',
    },
    'settingsTitle': {'uz': 'Sozlamalar', 'ru': 'Настройки'},
    'languageLabel': {'uz': 'Til / Язык', 'ru': 'Til / Язык'},

    // Ro'yxatdan o'tish / sinov muddati
    'registrationSubtitle': {
      'uz': "Davom etish uchun ma'lumotlaringizni kiriting",
      'ru': 'Введите свои данные для продолжения',
    },
    'yourNameLabel': {'uz': 'Ismingiz', 'ru': 'Ваше имя'},
    'enterYourName': {'uz': 'Ismingizni kiriting', 'ru': 'Введите ваше имя'},
    'enterPhoneNumber': {'uz': 'Telefon raqamingizni kiriting', 'ru': 'Введите номер телефона'},
    'startTrialButton': {'uz': 'Boshlash', 'ru': 'Начать'},
    'trialNoticeText': {
      'uz': "Ro'yxatdan o'tgach 7 kunlik bepul sinov muddati boshlanadi",
      'ru': 'После регистрации начнётся 7-дневный бесплатный пробный период',
    },
    'registrationError': {
      'uz': "Ro'yxatdan o'tishda xatolik. Internetni tekshirib qayta urinib ko'ring",
      'ru': 'Ошибка регистрации. Проверьте интернет и попробуйте снова',
    },
    'trialExpiredTitle': {'uz': 'Sinov muddati tugadi', 'ru': 'Пробный период истёк'},
    'trialExpiredBody': {
      'uz': "7 kunlik bepul sinov muddati tugadi. Davom etish uchun administrator bilan bog'laning.",
      'ru': '7-дневный пробный период истёк. Для продолжения свяжитесь с администратором.',
    },
    'accountBlockedTitle': {'uz': 'Kirish bloklangan', 'ru': 'Доступ заблокирован'},
    'accountBlockedBody': {
      'uz': "Administrator ushbu qurilmani bloklagan. Batafsil uchun administrator bilan bog'laning.",
      'ru': 'Администратор заблокировал это устройство. Свяжитесь с администратором.',
    },
    'recheckButton': {'uz': 'Qayta tekshirish', 'ru': 'Проверить снова'},
    'trialEndingSoonTitle': {'uz': 'Sinov muddati tugayapti', 'ru': 'Пробный период заканчивается'},
    'trialEndingSoonBodyPrefix': {
      'uz': "Sizning sinov muddatingiz tugashiga",
      'ru': 'До окончания пробного периода',
    },
    'trialEndsTodayBody': {
      'uz': "Sinov muddatingiz bugun tugaydi",
      'ru': 'Ваш пробный период истекает сегодня',
    },
    'daysSuffix': {'uz': 'kun qoldi', 'ru': 'дней осталось'},

    // Yangilanish (in-app update)
    'updateAvailableTitle': {'uz': 'Yangilanish mavjud', 'ru': 'Доступно обновление'},
    'newVersionLabel': {'uz': 'Yangi versiya', 'ru': 'Новая версия'},
    'updateButton': {'uz': 'Yangilash', 'ru': 'Обновить'},
    'downloadingLabel': {'uz': 'Yuklab olinmoqda...', 'ru': 'Загрузка...'},
    'updateDownloadError': {
      'uz': "Yuklab olishda xatolik. Internetni tekshirib qayta urinib ko'ring",
      'ru': 'Ошибка загрузки. Проверьте интернет и попробуйте снова',
    },
  };

  static String t(BuildContext context, String key) {
    final lang = context.watch<LanguageProvider>().language;
    return raw(lang, key);
  }

  static String raw(AppLanguage lang, String key) {
    final entry = _dict[key];
    if (entry == null) return key;
    return entry[lang == AppLanguage.ru ? 'ru' : 'uz'] ?? entry['uz'] ?? key;
  }
}
