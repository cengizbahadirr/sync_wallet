/// Merkezi metin yönetimi - Clean Code prensibi
/// Tüm UI metinleri bu dosyadan çağrılır
class AppStrings {
  AppStrings._(); // Private constructor - instance oluşturulamaz

  // ========== Uygulama Genel ==========
  static const String appName = 'Sync Wallet';
  static const String currency = '₺';

  // ========== Navigasyon ==========
  static const String personal = 'Kişisel';
  static const String social = 'Sosyal';
  static const String friends = 'Arkadaşlar';
  static const String home = 'Ana Sayfa';

  // ========== Kişisel Finans ==========
  static const String personalFinance = 'Kişisel Finans';
  static const String netBalance = 'Net Bakiye';
  static const String income = 'Gelir';
  static const String expense = 'Gider';
  static const String transaction = 'İşlem';
  static const String transactions = 'İşlemler';
  static const String addTransaction = 'İşlem Ekle';
  static const String saveTransaction = 'İşlemi Kaydet';
  static const String recentTransactions = 'Son İşlemler';
  static const String expenseBreakdown = 'Gider Dağılımı';
  static const String amount = 'Tutar';
  static const String amountRequired = 'Tutar (Zorunlu)';
  static const String category = 'Kategori';
  static const String categoryRequired = 'Kategori (Zorunlu)';
  static const String date = 'Tarih';
  static const String description = 'Açıklama';
  static const String descriptionOptional = 'Açıklama (İsteğe Bağlı)';

  // ========== Kategoriler ==========
  static const String categoryFood = 'Yemek';
  static const String categoryTransport = 'Ulaşım';
  static const String categoryBills = 'Faturalar';
  static const String categorySalary = 'Maaş';
  static const String categoryEntertainment = 'Eğlence';
  static const String categoryShopping = 'Alışveriş';
  static const String categoryEducation = 'Eğitim';
  static const String categoryHealth = 'Sağlık';
  static const String categoryOther = 'Diğer';

  // ========== Sosyal Finans ==========
  static const String socialFinance = 'Sosyal Finans';
  static const String sharedExpense = 'Ortak Gider';
  static const String sharedExpenses = 'Ortak Giderler';
  static const String addSharedExpense = 'Ortak Gider Ekle';
  static const String enterIndividualAmounts = 'Ayrı Tutarlar Gir';
  static const String recentSharedExpenses = 'Son Ortak Giderler';
  static const String balanceSummary = 'Bakiye Özeti';
  static const String split = 'Bölüştür';
  static const String saveExpense = 'Gideri Kaydet';
  static const String title = 'Başlık';
  static const String participants = 'Katılımcılar';
  static const String payer = 'Ödeyen';
  static const String me = 'Ben';
  static const String youPaid = 'Sen ödedin';
  static const String otherPaid = 'Diğeri ödedi';

  // ========== Borç Yönetimi ==========
  static const String owesYou = 'Alacaklısın';
  static const String youOwe = 'Sen borçlusun';
  static const String allSettledUp = 'Hesaplar kapatıldı!';
  static const String debtSettled = 'Borç kapatıldı!';
  static const String paymentReceived = 'Ödeme Alındı';
  static const String paymentMade = 'Ödeme Yapıldı';
  static const String historyWithFriend = 'Arkadaşla Geçmiş';

  // ========== Arkadaşlar ==========
  static const String myFriends = 'Arkadaşlarım';
  static const String friendRequests = 'İstekler';
  static const String search = 'Ara';
  static const String searchByUsername = 'Kullanıcı adı ile ara';
  static const String addFriend = 'Arkadaş Ekle';
  static const String requestSent = 'İstek gönderildi';
  static const String wantsToBeFriends = 'arkadaş olmak istiyor';

  // ========== Kimlik Doğrulama ==========
  static const String login = 'Giriş Yap';
  static const String register = 'Kayıt Ol';
  static const String logout = 'Çıkış Yap';
  static const String email = 'E-posta';
  static const String password = 'Şifre';
  static const String name = 'Ad Soyad';
  static const String username = 'Kullanıcı Adı';
  static const String usernameRequired = 'Kullanıcı adı (Zorunlu)';
  static const String dontHaveAccount = 'Hesabın yok mu? Kayıt ol';
  static const String alreadyHaveAccount = 'Hesabın var mı? Giriş yap';

  // ========== Boş Durumlar (Empty States) ==========
  static const String noTransactionsTitle = 'Henüz İşlem Yok';
  static const String noTransactionsSubtitle =
      'İlk işleminizi ekleyerek finanslarınızı takip etmeye başlayın.';
  static const String noSharedExpensesTitle = 'Ortak Gider Yok';
  static const String noSharedExpensesSubtitle =
      'Arkadaş ekleyin ve faturaları bölüşmeye başlayın!';
  static const String noFriendsTitle = 'Arkadaş Yok';
  static const String noFriendsSubtitle = 'Henüz arkadaşınız yok.';
  static const String noRequestsTitle = 'Yeni İstek Yok';
  static const String noRequestsSubtitle = 'Arkadaşlık isteği bulunmuyor.';

  // ========== Hata Mesajları ==========
  static const String errorOccurred = 'Bir hata oluştu, lütfen tekrar deneyin';
  static const String errorInvalidEmail = 'Geçersiz e-posta adresi';
  static const String errorWeakPassword = 'Şifre çok zayıf';
  static const String errorWrongCredentials = 'E-posta veya şifre hatalı';
  static const String errorNetworkFailed =
      'Bağlantı hatası, internetinizi kontrol edin';
  static const String errorEmptyAmount = 'Lütfen bir tutar girin';
  static const String errorInvalidAmount = 'Lütfen geçerli bir tutar girin';
  static const String errorFillAllFields = 'Lütfen tüm alanları doldurun';
  static const String errorCannotAddYourself = 'Kendinizi ekleyemezsiniz';
  static const String errorAlreadyFriends = 'Zaten arkadaşsınız';
  static const String errorRequestExists = 'İstek zaten gönderildi';
  static const String errorUsernameTaken = 'Bu kullanıcı adı zaten alınmış';
  static const String errorInvalidUsername =
      'Kullanıcı adı geçersiz (Türkçe karakter/boşluk olamaz)';

  // ========== Onay Mesajları ==========
  static const String success = 'Başarılı';
  static const String loading = 'Yükleniyor...';
  static const String notSignedIn = 'Giriş yapılmadı';

  // ========== Butonlar ==========
  static const String add = 'Ekle';
  static const String save = 'Kaydet';
  static const String cancel = 'İptal';
  static const String confirm = 'Onayla';
  static const String delete = 'Sil';
  static const String edit = 'Düzenle';

  // ========== Yardımcı Metotlar ==========
  static String formatCurrency(double amount) {
    return '$currency${amount.toStringAsFixed(2)}';
  }

  static String itemCount(int count) {
    return '$count öğe';
  }
}
