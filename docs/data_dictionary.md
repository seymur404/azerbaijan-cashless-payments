# Sütunların izahı

Vahidlər: `_k` min ədəd, `_mln` milyon manat. Boş xana "məlumat yoxdur" deməkdir, sıfır deyil.

## card_transactions (cədvəl 4.5)

Azərbaycanda buraxılmış kartlarla **ölkə daxilində** aparılan əməliyyatlar. Ölkə xaricindəki əməliyyatlar daxil edilməyib.

| Sütun | İzah |
|---|---|
| `month` | Ayın ilk günü, məsələn `2026-10-01` |
| `cards_total_k`, `cards_contactless_k` | Kartların ümumi sayı, təmassız kartlar (dövrün sonuna) |
| `cards_social_k`, `cards_salary_k`, `cards_other_debit_k`, `cards_credit_k` | Sosial, əməkhaqqı, digər debet və kredit kartları |
| `cash_atm_*`, `cash_pos_*` | Bankomat və POS vasitəsilə nağd pulun çıxarılması |
| `noncash_atm_*`, `noncash_pos_*`, `noncash_kiosk_*` | Bankomat, POS və özünəxidmət terminalı ilə nağdsız ödəniş |
| `pos_contactless_*` | POS ödənişlərindən təmassız olanlar |
| `online_*` | İnternet səhifə, mobil tətbiq və digər elektron şəbəkələr |
| `online_goods_*`, `online_services_*`, `online_transfer_*` | Onlayn həcmin bölgüsü: mal, iş və xidmət, kartdan karta köçürmə |

`_count_k` əməliyyatların sayı, `_mln` həcmidir.

## terminals (cədvəl 4.3)

`atm` bankomat, `pos` POS-terminal, `kiosk` özünəxidmət terminalı. `_baku` və `_regions` yer üzrə bölgüdür. `pos_retail` ticarət və xidmət müəssisələrindəki POS-terminallardır.

## regions_2026_10 (cədvəl 4.4)

Terminalların sayı və onlar vasitəsilə kart əməliyyatlarının aylıq həcmi. Onlayn ödənişlər regionlar üzrə verilmir.

`data/raw/kart_terminal_gostericileri.xlsx` (cədvəl 4.6) yalnız istinad üçün saxlanılıb, təhlildə istifadə olunmur.

## Məlumatın məhdudiyyətləri

- Orijinalda illik və aylıq sətirlər qarışıqdır. Burada yalnız aylıq sətirlər saxlanılıb.
- `terminals` cədvəlində 2008-ci ilin aylıq məlumatı yoxdur.
- Onlayn həcmin növlər üzrə bölgüsü yalnız 2022-dən var.
- 2016-dan göstəricilərə AzərPoçt də daxildir, ona görə əvvəlki illərlə müqayisədə ehtiyatlı olmaq lazımdır.
- 2016-da onlayn həcmin aylıq cəmi 326,1, dərc olunmuş illik rəqəm 325 mln manatdır.
- 2011-in martında və 2015-in avqustunda Bakı və regionların bankomat sayı ümumi saydan 10 ədəd fərqlənir. Orijinal rəqəmlər dəyişdirilməyib.
- Rəqəmlər bütün bazara aiddir, ayrı-ayrı bankları göstərmir.
