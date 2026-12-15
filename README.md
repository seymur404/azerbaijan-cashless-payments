# Azərbaycanda nağdsız ödənişlər: artım haradan gəlir?

Mərkəzi Bankın açıq məlumatları əsasında SQL və Excel ilə biznes təhlili.

![Dashboard](images/dashboard.png)

## Biznes sualı

Nağdsız ödənişlərin payı sürətlə artıb. Bu artımın nə qədəri ödənişdir, nə qədəri kartdan karta köçürmə? Kartla ödənişi artırmaq üçün hansı regionlara baxmaq lazımdır?

## Əsas nəticələr

**1. Ümumi göstərici kartla ödənişi olduğundan yüksək göstərir.** 2026-nın oktyabrında nağdsız payı 69,3% idi. Kartdan karta köçürmələri çıxanda 46,4% qalır.

**2. Artımın mənbəyi dəyişib.** Yanvar–oktyabr dövründə 2025-ci ildə nağdsız həcmin artımının 88%-i köçürmələrdən gəlirdi. 2026-da artımın 63%-ni ödənişlər yaradıb.

| Yanvar–oktyabr | 2024 | 2025 | 2026 |
|---|---|---|---|
| Ödənişlər, mln ₼ | 25 283 | 27 377 (+8,3%) | 32 775 (+19,7%) |
| Köçürmələr, mln ₼ | 38 175 | 53 681 (+40,6%) | 56 844 (+5,9%) |
| Nağdsız payı | 63,8% | 67,5% | 69,7% |
| Nağdsız payı, köçürmələrsiz | 41,2% | 41,2% | 45,7% |

**3. Regionlarda kartdan daha çox nağd pul çıxarmaq üçün istifadə olunur.** Bankomat həcmi POS həcmindən Bakıda 2,4 dəfə, Mil-Muğanda 10,5 dəfə, Qazax-Tovuzda 9,2 dəfə çoxdur. Bir POS-terminalın aylıq dövriyyəsi Bakıda 9 782 ₼, Mil-Muğanda 4 322 ₼-dir.

**4. POS-terminalların sayı azalıb, istifadəsi artıb.** Bir ildə terminalların sayı 172,9 mindən 137,0 minə düşüb, bir terminala düşən aylıq əməliyyat isə 392-dən 746-ya qalxıb. Azalmanın səbəbi bu məlumatdan görünmür.

## Tövsiyələr

1. **İki KPI-ı ayrı izləmək:** nağdsız payı və köçürmələrsiz nağdsız payı. Birincisi tək başına müştəri davranışını düzgün göstərmir.
2. **Regionlarda yeni terminaldan əvvəl mövcud terminalların istifadəsini artırmaq.** Mil-Muğan, Qazax-Tovuz və Qarabağda kiçik pilot keçirmək, məsələn, POS ödənişinə keşbek. Uğur ölçüsü: bir POS-a düşən dövriyyə.
3. **Köçürmə edən müştəriləri ödənişə yönəltmək.** Köçürmələrin bir hissəsi satıcıya ödəniş ola bilər. Bu, fərziyyədir və əvvəlcə bankın öz əməliyyat məlumatında yoxlanılmalıdır.

## Məlumat

Mənbə: Azərbaycan Respublikasının Mərkəzi Bankı, [ödəniş sistemlərinin göstəriciləri](https://www.cbar.az/page-45/payment-system-indicators), cədvəl 4.3, 4.4 və 4.5. Yüklənmə tarixi: 15.12.2026.

| Cədvəl | Məzmun | Dövr | Sətir |
|---|---|---|---|
| `card_transactions` | Kartlar və kart əməliyyatları | 01.2010 – 10.2026, aylıq | 202 |
| `terminals` | Bankomat, POS və özünəxidmət terminalları | 2007 və 01.2009 – 10.2026, aylıq | 226 |
| `regions_2026_10` | İqtisadi rayonlar üzrə şəbəkə və dövriyyə | 10.2026 | 14 |

## Məhdudiyyətlər

- Rəqəmlər bütün bazara aiddir, ayrı-ayrı bankları və müştəriləri göstərmir.
- Köçürmələr üzrə ayrıca məlumat yalnız 2022-dən var.
- Region məlumatı bir aya aiddir və onlayn ödənişləri əhatə etmir.
- Ödənişlərin aylıq artım tempi 2026-nın martında kəskin dəyişir. Təsnifat dəyişikliyinin təsiri istisna edilmir.

## Qovluqlar

| Qovluq | Məzmun |
|---|---|
| [data/raw](data/raw) | Mərkəzi Bankın orijinal Excel faylları |
| [data/clean](data/clean) | Təmizlənmiş CSV cədvəlləri |
| [sql](sql) | Bazanın yaradılması və 10 təhlil sorğusu |
| [dashboard](dashboard) | Excel dashboard |
| [docs](docs) | [Biznes tələbləri](docs/business_requirements.md), [proses xəritəsi](docs/process_map.md), [sütunların izahı](docs/data_dictionary.md) |
| [scripts](scripts) | Təmizləmə və yoxlama skripti |

## Necə işə salmaq olar

1. [DB Browser for SQLite](https://sqlitebrowser.org) proqramında yeni baza yaradın.
2. "Execute SQL" bölməsində `sql/01_create_and_load.sql` faylını icra edin.
3. `sql/02_analysis.sql` faylında əvvəl `CREATE VIEW` hissəsini, sonra sorğuları bir-bir icra edin.

**Alətlər:** SQL (SQLite), Excel, PowerShell
