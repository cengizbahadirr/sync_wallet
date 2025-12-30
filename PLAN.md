# Sync Wallet - Implementation Plan

## 1. Dosya Yapısı (File Structure)
Bu yapı `agents.md` içerisindeki "Modüler ve Temiz Kod" prensibine uygun olarak tasarlanmıştır.

```
lib/
├── core/
│   ├── constants/      # App constants (Colors, Strings)
│   ├── utils/          # Helper functions (Date formatters, Logic parsers)
│   ├── theme/          # Theme definitions
│   └── models/         # Global models (if any)
├── features/
│   ├── auth/           # Authentication (Login/Register)
│   ├── personal/       # Modül 1: Kişisel Finans
│   │   ├── models/     # Transaction Model
│   │   ├── services/   # Firebase Services for Transactions
│   │   ├── views/      # Dashboard, Add Transaction, Charts
│   │   └── widgets/    # Reusable widgets for Personal module
│   └── social/         # Modül 2: Sosyal Harcama
│       ├── models/     # Friend, SharedExpense Model
│       ├── services/   # Firebase Services for Friends/Expenses
│       ├── views/      # Friends List, Shared Expense Form, Debt Balance
│       └── widgets/    # Reusable widgets for Social module
├── main.dart
```

## 2. Firebase Şeması (Schema)

### Collections

#### `users` (Collection)
Kullanıcı bilgilerini tutar.
- `uid` (string): Firebase Auth ID
- `email` (string)
- `displayName` (string)
- `friends` (array of strings): Arkadaşların UID listesi

#### `transactions` (Sub-collection: `users/{uid}/transactions`)
Kişisel harcamaları tutar (Modül 1).
- `id` (string)
- `amount` (number): Tutar
- `category` (string): Kategori (Yemek, Ulaşım, vb.)
- `date` (timestamp): İşlem tarihi
- `description` (string): Opsiyonel açıklama
- `type` (string): 'income' | 'expense'

#### `shared_expenses` (Collection)
Ortak harcamaları tutar (Modül 2). root-level collection sorgulama kolaylığı için.
- `id` (string)
- `title` (string): Harcama başlığı
- `amount` (number): Toplam tutar
- `payerUid` (string): Ödeyen kişinin UID'si
- `participantUids` (array of strings): Katılımcıların UID listesi (Ödeyen dahil olabilir)
- `date` (timestamp)
- `isSettled` (boolean): Ödendi mi/Kapandı mı?

## 3. İlk Aşama Unit Test Senaryoları
`agents.md` Test Standartları gereği `test/` klasöründe yer alacak testler.

### Model Tests
1. **Transaction Model Parsing:** JSON datasının `Transaction` objesine doğru çevrildiğini doğrula.
2. **SharedExpense Model Parsing:** JSON datasının `SharedExpense` objesine doğru çevrildiğini doğrula.

### Logic Tests
1. **Debt Calculation:**
   - Senaryo: A kişisi 100 TL ödedi, A ve B katıldı.
   - Beklenen: B'nin A'ya 50 TL borcu olmalı.
2. **Balance Calculation:**
   - Senaryo: Gelir listesi ve Gider listesi verilir.
   - Beklenen: (Toplam Gelir - Toplam Gider) işleminin doğru sonucu.

## 4. Ortam Doğrulama (Environment Verification)
- **Gawk:** `gawk --version` -> Başarılı (GNU Awk 5.3.1 - Verified).

## 5. Detaylı Model Tasarımı (Detailed Design)
Gawk analizi sonucu `REQUIREMENTS.md` içinde "zorunlu" olan alanlar: **Tutar**, **Kategori**, **Tarih**.

### Transaction Model (`lib/features/personal/models/transaction_model.dart`)
- **Fields:**
  - `id`: String (required)
  - `amount`: double (required, assert > 0)
  - `category`: String (required, not empty)
  - `date`: DateTime (required)
  - `description`: String (optional)
  - `type`: String (required, 'income' | 'expense')
- **Assertions:**
  - Constructor içinde `amount`, `category`, `date`, `type` null olamaz.

### Shared Expense Model (`lib/features/social/models/shared_expense_model.dart`)
- **Fields:**
  - `id`: String (required)
  - `title`: String (required)
  - `amount`: double (required)
  - `payerUid`: String (required)
  - `participantUids`: List<String> (required, not empty)
  - `date`: DateTime (required)
  - `isSettled`: bool (default false)

### Unit Test Plan
1. **Transaction Tests:**
   - Valid JSON -> Model conversion.
   - Model -> JSON conversion.
   - Missing mandatory fields should throw error (Validation logic).
2. **Shared Expense Tests:**
   - Participant list handling.
   - Date parsing.

## 6. Phase 3: Auth & User Services
### Hedef
Firebase Authentication kullanarak Login/Register akışını yönetmek ve kayıt olan kullanıcıyı Firestore `users` koleksiyonuna kaydetmek.

### Auth Service (`lib/features/auth/services/auth_service.dart`)
- **Methods:**
  - `signIn(email, password)`
  - `signUp(email, password, name, studentNumber)`
  - `signOut()`
- **User Service Integration:** `signUp` başarılı olursa `users` koleksiyonuna döküman yazar.

### User Collection (`users/{uid}`)
- **Fields:**
  - `uid`: String
  - `email`: String
  - `displayName`: String
  - `studentNumber`: String (Ex: 2221032035)
  - `friends`: Array (List<String>) - gawk kontrolü ile doğrulanacak.

### UI Components (`lib/features/auth/views/`)
- `LoginView`: Email/Pass input.
- `RegisterView`: Email, Password, Name, Student Number input.
- **Widgets (`lib/features/auth/widgets/`):**
  - `AuthTextField`
  - `AuthButton`

### Validation
- **Email:** `@ogr.sdu.edu.tr` domain kontrolü (Custom Validator).
- **Student Number:** Boş olamaz.

### Testing
- **Auth Service Tests (Mock):** `features/auth/auth_service_test.dart`
- **Validation Tests:** Email regex testleri.
- **Gawk Check:** `REQUIREMENTS.md` içinde "arkadaş" kelimesi ile `friends` array uyumluluğu.

## 7. Phase 4: Personal Finance Module (Modül 1)
### Hedef
Kullanıcının gelir/gider ekleyebileceği, bakiye durumunu ve harcama dağılımını görebileceği Dashboard.

### UI Components (`lib/features/personal/views/`)
- `PersonalDashboard`:
  - **Net Balance:** Toplam Gelir - Toplam Gider.
  - **PieChart (`fl_chart`):** Kategorilere göre gider dağılımı.
  - **Recent Transactions:** Son 5-10 işlem listesi.
- `AddTransactionView` (Form):
  - Fields: Amount, Category (Dropdown), Date (DatePicker), Description, Type (Radio/Switch).
  - Validation: Mandatory fields (Amount, Category, Date).

### Widgets (`lib/features/personal/widgets/`)
- `BalanceCard`: Net bakiye gösterimi.
- `ExpensePieChart`: `fl_chart` implementasyonu.
- `TransactionListToken`: Tekil işlem satırı.

### Logic (`lib/features/personal/services/` & `utils`)
- `BalanceCalculator`:
  - `calculateNetBalance(List<TransactionModel>)`
  - `calculateCategoryTotals(List<TransactionModel>)`
- `TransactionService`: Firestore CRUD işlemleri.

### Testing
- **Unit Tests:** `BalanceCalculator` mantığı.
- **Gawk Check:** `REQUIREMENTS.md` içinde "zorunlu" alanların form validasyonunda olduğunu doğrula.
- **Integration:** `main.dart` yönlendirmesi.

## 8. Phase 5: Social Module (Modül 2)
### Hedef
Arkadaş ekleme, ortak harcama girme ve borç dengesini görüntüleme.

### Services
- **FriendService (`lib/features/social/services/friend_service.dart`):**
  - `searchUsers(query)`: Email/Name ile arama.
  - `sendFriendRequest(toUid)`: İstek gönderme.
  - `acceptFriendRequest(requestId)`: İsteği kabul etme ve `users` koleksiyonunda `friends` listesini güncelleme.
  - `getFriendRequests()`: Gelen istekleri listeleme.
  - `getFriends()`: Arkadaş listesini getirme.
- **SharedExpenseService (`lib/features/social/services/shared_expense_service.dart`):**
  - `createExpense(SharedExpenseModel)`: Harcama oluşturma.
  - `getExpenses()`: Kullanıcının dahil olduğu harcamaları getirme.

### Logic (`lib/features/social/utils/debt_calculator.dart`)
- **DebtCalculator:**
  - `calculateDebts(List<SharedExpenseModel>, String myUid)`
  - Borç mantığı:
    - Harcama Tutarı / Katılımcı Sayısı = Kişi Başı Pay.
    - Ödeyen != Katılımcı ise borç/alacak oluşur.
    - A kişisi 300 TL ödedi, A, B, C katıldı. Kişi başı 100.
    - A'nın bakiyesi +200 (B'den 100, C'den 100 alacaklı).
    - B'nin bakiyesi -100 (A'ya borçlu).
    - C'nin bakiyesi -100 (A'ya borçlu).

### UI Components (`lib/features/social/views/`)
- **FriendsView:** Arkadaş listesi, Arama, İstekler.
- **AddSharedExpenseView:** Harcama formu (Multi-select friend list).
- **SocialDashboard:** Borç durumu (Debt Balance) ve Geçmiş harcamalar.

### Testing
- **Unit Tests:** `DebtCalculator` için karmaşık senaryolar (Split bill).
- **Gawk Check:** `REQUIREMENTS.md` içinde "arkadaşlık isteği", "onay mekanizması".

## 9. Phase 6: Debt Settlement & Analysis
### Hedef
Kullanıcıların birbirlerine olan borçlarını "Sıfırlama" (Settlement) özelliği ve kod kalitesi analizi.

### Services
- **SharedExpenseService Updates:**
  - `settleDebt(String myUid, String friendUid)`: İki kullanıcı arasındaki tüm unsettled harcamaları bulup `isSettled: true` yapar. Transaction/Batch kullanılmalı.

### UI Components (`lib/features/social/views/`)
- **FriendDetailView:**
  - Seçilen arkadaşla olan Bakiye durumu.
  - "Settle Up" (Hesaplaş) butonları.
  - Geçmiş ortak harcamalar listesi (Filtreli).

### Analysis (`ANALYSIS.md`)
- Kod yapısını inceleyip "Industry Standard" olmayan noktaları raporlama.
- Konular: Error Handling, Firestore Reads, State Management.

### Testing
- **Unit Tests:** `DebtCalculator` reset after settlement.
- **Gawk Check:** `REQUIREMENTS.md` içinde "sıfırlama", "hesap görme".
