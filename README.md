# AI Arsenal - MySQL Kurulum Rehberi

## 📋 İçindekiler
1. [Gereksinimler](#gereksinimler)
2. [Kurulum Adımları](#kurulum-adımları)
3. [Dosya Yapısı](#dosya-yapısı)
4. [Veritabanı Şeması](#veritabanı-şeması)
5. [API Kullanımı](#api-kullanımı)
6. [Admin Paneli](#admin-paneli)
7. [Sorun Giderme](#sorun-giderme)

---

## 🔧 Gereksinimler

- **PHP:** 7.4 veya üzeri (8.x önerilir)
- **MySQL:** 5.7 veya üzeri (8.x önerilir)
- **Web Server:** Apache veya Nginx
- **PDO Extension:** PHP için PDO ve PDO_MySQL aktif olmalı

---

## 📦 Kurulum Adımları

### 1. Veritabanı Oluşturma

MySQL'e bağlanın ve veritabanını oluşturun:

```sql
CREATE DATABASE ai_arsenal CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

### 2. SQL Schema'yı İçe Aktarma

Komut satırından:
```bash
mysql -u root -p ai_arsenal < database_schema.sql
```

Veya phpMyAdmin üzerinden:
- phpMyAdmin'e giriş yapın
- `ai_arsenal` veritabanını seçin
- "İçe Aktar" (Import) sekmesine gidin
- `database_schema.sql` dosyasını yükleyin

### 3. Dosyaları Web Sunucusuna Yükleme

Tüm dosyaları web sunucunuzun kök dizinine kopyalayın:

```
/var/www/html/ai-arsenal/  (veya htdocs/ai-arsenal/)
├── index.html              # Ana web sayfası
├── config.php             # Veritabanı yapılandırması
├── api.php                # API endpoint'leri
└── README.md              # Bu dosya
```

### 4. Veritabanı Bağlantı Ayarları

`config.php` dosyasını açın ve gerekirse ayarları düzenleyin:

```php
define('DB_HOST', 'localhost');     // MySQL sunucu adresi
define('DB_NAME', 'ai_arsenal');    // Veritabanı adı
define('DB_USER', 'root');          // MySQL kullanıcı adı
define('DB_PASS', '');              // MySQL şifresi (boş olabilir)
```

### 5. HTML Dosyasını API ile Bağlama

`index.html` dosyasının içindeki JavaScript bölümünde, `localStorage` kullanımını API çağrılarıyla değiştirin. Örnek API çağrısı:

```javascript
// Örnek: Araçları API'den çekme
fetch('api.php?action=tools')
  .then(response => response.json())
  .then(data => {
    console.log(data);
    // Araçları render et
  });
```

### 6. Test

Tarayıcınızda projeyi açın:
```
http://localhost/ai-arsenal/
```

---

## 📁 Dosya Yapısı

```
ai-arsenal/
│
├── index.html              # Frontend (React benzeri SPA)
├── config.php             # DB bağlantı ayarları
├── api.php                # RESTful API endpoint'leri
├── database_schema.sql    # MySQL şema ve initial data
└── README.md              # Kurulum kılavuzu
```

---

## 🗄️ Veritabanı Şeması

### Tablolar

#### 1. **categories**
- Araç kategorilerini saklar (Yazı, Resim, Video, vb.)
- Her kategorinin ikonu, sırası ve CSS sınıfı var

#### 2. **tools**
- Tüm yapay zeka araçlarını saklar
- Her araç bir kategoriye bağlı (foreign key)
- Fiyat tipi: free, paid, limited
- Görüntülenme ve tıklanma sayıları takip edilir

#### 3. **prompts**
- Araçlar için hazır prompt'ları saklar
- Her prompt bir araca bağlı

#### 4. **videos**
- Araçlar için video tutorial linklerini saklar

#### 5. **trainings**
- Araçlar için eğitim linklerini saklar (kurslar, dokümantasyon)

#### 6. **site_stats**
- Günlük ziyaretçi istatistikleri
- Toplam ziyaret, unique visitor, online kullanıcı

#### 7. **admin_users**
- Admin kullanıcı bilgileri (şifreler bcrypt ile hash'li)

### View'lar

- **v_tools_with_category:** Araçları kategori bilgisiyle birlikte gösterir
- **v_tools_stats:** Araçların prompt, video, eğitim sayılarını gösterir

### Stored Procedures

- **sp_increment_tool_view:** Araç görüntüleme sayısını artırır
- **sp_increment_tool_click:** Araç tıklama sayısını artırır
- **sp_get_dashboard_stats:** Dashboard için toplu istatistik döner

---

## 🔌 API Kullanımı

### Genel Kullanım

Tüm API çağrıları `api.php?action=<action_name>` formatındadır.

### GET Endpoint'leri

#### Kategorileri Getir
```
GET api.php?action=categories
```
**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "slug": "yazi",
      "name": "Yazı & Metin",
      "icon": "✍️",
      "css_class": "cat-yazi"
    }
  ]
}
```

#### Araçları Getir (Filtrelenmiş)
```
GET api.php?action=tools&category=yazi&price=free&search=chat
```
**Parameters:**
- `category`: Kategori slug'ı (varsayılan: all)
- `price`: free/paid/limited/all (varsayılan: all)
- `search`: Arama terimi

#### Tek Araç Detayı
```
GET api.php?action=tool&id=1
```

#### Prompt'ları Getir
```
GET api.php?action=prompts&tool_id=1
```

#### Video'ları Getir
```
GET api.php?action=videos&tool_id=1
```

#### Eğitimleri Getir
```
GET api.php?action=trainings&tool_id=1
```

#### İstatistikler
```
GET api.php?action=stats
```

#### Dashboard İstatistikleri
```
GET api.php?action=dashboard
```

### POST Endpoint'leri

#### Admin Girişi
```javascript
POST api.php?action=login
Content-Type: application/json

{
  "username": "Admin",
  "password": "Admin123**"
}
```

#### Araç Ekleme
```javascript
POST api.php?action=add_tool
Content-Type: application/json

{
  "name": "New AI Tool",
  "category_id": 1,
  "price_type": "free",
  "url": "https://example.com",
  "icon": "🤖",
  "description": "Tool description"
}
```

#### Kategori Ekleme
```javascript
POST api.php?action=add_category
Content-Type: application/json

{
  "name": "New Category",
  "icon": "🎯",
  "slug": "new-category"
}
```

#### Prompt Ekleme
```javascript
POST api.php?action=add_prompt
Content-Type: application/json

{
  "tool_id": 1,
  "title": "Prompt Title",
  "prompt_text": "Prompt content here..."
}
```

### DELETE Endpoint'leri

#### Araç Silme
```javascript
POST api.php?action=delete_tool
Content-Type: application/json

{
  "id": 1
}
```

### Tracking Endpoint'leri

#### Ziyaret Takibi
```javascript
POST api.php?action=track_visit
```

#### Araç Görüntüleme Takibi
```javascript
POST api.php?action=track_view
Content-Type: application/json

{
  "tool_id": 1
}
```

#### Araç Tıklama Takibi
```javascript
POST api.php?action=track_click
Content-Type: application/json

{
  "tool_id": 1
}
```

---

## 🔐 Admin Paneli

### Varsayılan Giriş Bilgileri

```
Kullanıcı Adı: Admin
Şifre: Admin123**
```

### Özellikler

1. **Araç Yönetimi**
   - Yeni araç ekleme
   - Mevcut araçları listeleme
   - Araç silme

2. **Kategori Yönetimi**
   - Yeni kategori ekleme
   - Kategori silme
   - Kategori düzenleme

3. **Prompt Yönetimi**
   - Araçlara prompt ekleme
   - Video link ekleme
   - Eğitim link ekleme

4. **İstatistikler**
   - Toplam ziyaret sayısı
   - Online kullanıcı sayısı
   - Kategori bazlı araç sayıları
   - Günlük analitik

---

## 🛠️ Sorun Giderme

### Problem: "Database connection failed" hatası

**Çözüm:**
1. MySQL sunucusunun çalıştığından emin olun
2. `config.php` dosyasındaki bağlantı bilgilerini kontrol edin
3. MySQL kullanıcısının `ai_arsenal` veritabanına erişim yetkisi olduğundan emin olun

```sql
GRANT ALL PRIVILEGES ON ai_arsenal.* TO 'root'@'localhost';
FLUSH PRIVILEGES;
```

### Problem: API'den veri gelmiyor

**Çözüm:**
1. `api.php` dosyasının doğru yolda olduğundan emin olun
2. PHP error log'larını kontrol edin: `/var/log/apache2/error.log`
3. Tarayıcı konsolunda network sekmesini kontrol edin

### Problem: Admin paneline giriş yapamıyorum

**Çözüm:**
1. Veritabanında `admin_users` tablosunun dolu olduğundan emin olun
2. Şifre hash'i doğru olmalı (bcrypt)
3. Şifreyi sıfırlamak için:

```sql
UPDATE admin_users 
SET password = '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi' 
WHERE username = 'Admin';
-- Bu hash, "Admin123**" şifresine karşılık gelir
```

### Problem: CORS hatası alıyorum

**Çözüm:**
`api.php` başlangıcındaki header'lar zaten CORS için ayarlı. Eğer sorun devam ederse:

```php
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
```

---

## 📊 Performans İyileştirmeleri

### 1. Index'leme
Veritabanı şemasında zaten gerekli index'ler var:
- `tools` tablosu: category_id, price_type, is_active
- İlişkisel sorgular için foreign key index'leri

### 2. Caching
Production'da Redis veya Memcached kullanarak API response'larını cache'leyin:

```php
// Örnek Redis cache
$redis = new Redis();
$redis->connect('127.0.0.1', 6379);

$cacheKey = 'tools_all';
$cached = $redis->get($cacheKey);

if ($cached) {
    echo $cached;
    exit;
}

// Veritabanından çek ve cache'le
$data = getTools();
$redis->setex($cacheKey, 3600, json_encode($data)); // 1 saat
```

### 3. CDN
Statik dosyalar (CSS, JS, resimler) için CDN kullanın.

---

## 🚀 Production Checklist

- [ ] `config.php` içinde güçlü bir MySQL şifresi ayarlayın
- [ ] Admin kullanıcı şifresini değiştirin
- [ ] PHP error reporting'i kapatın (`error_reporting(0);`)
- [ ] HTTPS sertifikası yükleyin (Let's Encrypt)
- [ ] Düzenli veritabanı yedeklemesi ayarlayın
- [ ] API rate limiting ekleyin
- [ ] SQL injection koruması (PDO prepared statements zaten var)
- [ ] XSS koruması (input sanitization)
- [ ] CSRF token sistemi ekleyin

---

## 📞 Destek

Herhangi bir sorunla karşılaşırsanız:
1. Bu README'yi dikkatlice okuyun
2. PHP error log'larını kontrol edin
3. MySQL slow query log'unu kontrol edin
4. API response'larını Postman ile test edin

---

## 📝 Lisans

Bu proje size özel olarak hazırlanmıştır.

---

**🎉 Kurulum tamamlandı! AI Arsenal artık kullanıma hazır.**
