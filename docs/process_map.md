# Proses xəritəsi: POS-terminalda kartla ödəniş

*Ümumi, sadələşdirilmiş sxemdir. Konkret bankın daxili prosesini əks etdirmir.*

```mermaid
flowchart TD
    A([Müştəri alış edir]) --> B{Mağaza kart<br/>qəbul edir?}
    B -- Xeyr --> N[Nağd ödəniş və ya<br/>kartdan karta köçürmə]
    B -- Bəli --> C[Müştəri kartı<br/>terminala yaxınlaşdırır]
    C --> D[Terminal sorğunu mağazanın<br/>bankına göndərir]
    D --> E[Kart şəbəkəsi sorğunu<br/>kartı buraxan banka ötürür]
    E --> F{Balans və təhlükəsizlik<br/>yoxlaması uğurludur?}
    F -- Bəli --> G[Ödəniş təsdiqlənir]
    F -- Xeyr --> H[Ödəniş rədd edilir]
    H --> N
    G --> I([Vəsait sonradan mağazanın<br/>hesabına köçürülür])
```

## Nağda qayıtma nöqtələri

| Nöqtə | Nəyi yoxlamaq olar |
|---|---|
| Mağaza kart qəbul etmir | Regionda terminalı olan satış nöqtələrinin payı |
| Ödəniş rədd edilir | Rədd edilən əməliyyatların payı və səbəbləri |

Bu iki göstərici Mərkəzi Bankın açıq cədvəllərində yoxdur, onlar üçün bankın daxili məlumatı lazımdır.
