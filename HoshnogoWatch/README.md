# Хошного Watch 🍑⌚

Apple Watch-ийн нүүрэн дээр Claude Code-ийн usage хувийг харуулдаг widget (complication).

## Хэрхэн ажилладаг

```
Mac (mn-usage-fetch.sh, минут тутам)
  → Anthropic usage API (OAuth токен Mac-аас гардаггүй)
  → зөвхөн хувь хэмжээг нууц gist руу push
       → Apple Watch widget gist-ээс уншина (~15 мин тутам)
```

Өгөгдөл: `https://gist.github.com/Bold322/1cc37953896c0cc0ae4570cb9940b62c` (нууц, зөвхөн %-ууд)

## Суулгах заавар

1. `HoshnogoWatch.xcodeproj`-ыг Xcode-оор нээнэ
2. Project → **Hoshnogo** target → *Signing & Capabilities* → **Team** дээр өөрийн Apple ID-гаа сонго
   (мөн **HoshnogoWidgets** target-д давт)
3. iPhone-оо Mac-даа кабелаар залгаж, итгэх эсэхийг асуувал Trust дар
4. Xcode-ийн дээд хэсгээс destination болгож **өөрийн цагаа** сонго (iPhone-оор дамжиж харагдана)
5. **⌘R** (Run) — эхний удаад iPhone дээр *Settings → General → VPN & Device Management* руу орж
   өөрийн сертификатад Trust өгөх шаардлагатай байж магадгүй
6. Цагны нүүрээ удаан дараад → Edit → Complication сонгох хэсгээс **Хошного 🍑**-ыг нэмнэ

## Анхаарах

- Үнэгүй Apple ID бол апп **7 хоног** тутам дахин Run хийж сэргээх хэрэгтэй
- watchOS widget-үүд батерей хэмнэлтийн үүднээс ~15 минут тутам л шинэчлэгддэг
- Апп дотроос «Шинэчлэх» дарвал widget шууд шинэчлэгдэнэ

## Дахин generate хийх

Файлуудыг өөрчилсний дараа:

```sh
xcodegen generate   # project.yml-ээс .xcodeproj үүсгэнэ
```
