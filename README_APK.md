# Portföy Takip - Android APK Projesi

Bu klasör, `portfolio_android.html` uygulamasını Android telefonda bağımsız bir uygulama (APK)
olarak çalıştıran WebView sarmalayıcısının kaynak kodudur. Uygulama dosyaları APK içine gömülüdür;
internet olmadan çalışır, veriler telefonun uygulama deposunda saklanır.

> Bu klasörde derlenmiş APK yoktur; aşağıdaki yollardan biriyle 2-5 dakikada APK üretebilirsiniz.
> Önerilen yol: **Yol 1 (GitHub Actions)** - Android Studio veya bilgisayara araç kurulumu gerekmez.

## Yol 1 (Önerilen): GitHub Actions ile bulutta APK

1. github.com'da ücretsiz bir hesap açın ve **New repository** ile boş bir depo oluşturun
   (ör. ad: `portfoy-takip`).
2. Bu `android-apk` klasörünün içindekileri depoya yükleyin:
   - Depoda **Add file -> Upload files** ile `app` klasörünü ve `build.gradle`, `settings.gradle`,
     `gradle.properties`, `build_apk.sh`, `README_APK.md` dosyalarını sürükleyip bırakın,
     ardından **Commit changes**'e basın.
   - İş akışı dosyası için: **Add file -> Create new file** -> ad alanına
     `.github/workflows/build-apk.yml` yazın -> bu klasördeki `github-workflow-build-apk.yml`
     dosyasının içeriğini kopyalayıp yapıştırın -> **Commit changes**.
   - (GitHub Desktop kullanıyorsanız `.github` klasörü dahil tüm klasörü tek seferde
     sürükleyip gönderebilirsiniz; o zaman bu adımı atlayın.)
3. Depoda **Actions** sekmesine gidin -> soldaki **APK Olustur** iş akışını seçin ->
   **Run workflow** -> **Run workflow**.
4. 2-3 dakika bekleyin. Yeşil tik oluşunca çalışmaya tıklayın; sayfanın altındaki
   **Artifacts** bölümünden **portfoy-takip-apk** dosyasını indirin.
5. İnen zip içindeki `portfoy-takip.apk` dosyasını telefona kopyalayın (USB, Drive, WhatsApp...).
   Telefonda dosyaya dokunup kurun; sorulursa "Bilinmeyen kaynaklara izin ver" seçeneğini açın.

APK, debug anahtarıyla imzalanır; kişisel kullanım için yeterlidir.

## Yol 2: Android Studio ile kendi bilgisayarınızda

1. Android Studio (güncel sürüm) ve JDK 17 kurun.
2. **Open** ile bu `android-apk` klasörünü açın. Android Studio'nun Gradle 8.9'u indirmesine izin verin
   (internet gerekir; Gradle wrapper isterse oluşturulmasını kabul edin).
3. **Build -> Build Bundle(s) / APK(s) -> Build APK(s)**.
4. APK: `app/build/outputs/apk/debug/app-debug.apk`.

## Yol 3: Hazır çevrimiçi araçlar (Android Studio / GitHub istemezseniz)

1. https://app.netlify.com/drop adresine `standalone` klasörünü sürükleyip HTTPS adresi alın.
2. https://www.pwabuilder.com adresine bu adresi girin -> **Package for stores -> Android** ->
   paketi indirin.
   Not: PWABuilder'ın ürettiği TWA'da adres çubuğu görünmemesi için verdiği `assetlinks.json`
   dosyasını sitenize eklemeniz gerekir. Bu yöntemde uygulama sitenizi açar; Yol 1'deki APK ise
   tamamen çevrimdışı çalışır.

## Güncelleme

`standalone/portfolio_android.html` her değiştiğinde bu projedeki
`app/src/main/assets/portfolio_android.html` dosyasını yeni sürümle değiştirin,
`app/build.gradle` içindeki `versionCode` değerini 1 artırın ve iş akışındaki
`--version-code` değerini de güncelleyin.

## Notlar

- Paket adı: `com.portfoy.takip` · Sürüm: 1.0.1 · minSdk 23 (Android 6+) · targetSdk 34
- Uygulama `portfolio_android.html` dosyasını tam ekran WebView içinde açar; veriler uygulamanın
  kendi deposunda tutulur, tarayıcıdaki verilerden ayrıdır.
- "JSON Yedek İndir" düğmesi WebView içinde dosya indirmeyi tetiklemeyebilir; yedekleme için
  tarayıcı/PWA sürümünü kullanın.
- Canlı fiyat için internet gerekir; kaynaklara ulaşılamazsa fiyatlar varlık detayından elle
  güncellenebilir.
