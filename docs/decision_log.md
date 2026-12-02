# Decision Log

| # | Date | Decision | Options considered | Why |
|---|---|---|---|---|
| 1 | 2026-12-02 | Primary abandoned-cart definition = session with a `cart` event and no `purchase`; the 7-day user-level rate is reported alongside | Session-level; user-level within 24h; user-level within 7 days | Simple and explainable; the 7-day version separates lost sales from delayed purchases |
| 2 | 2026-12-02 | Scope = multi-category dataset, Oct–Nov 2019 | Cosmetics-only dataset; multi-category dataset | Multi-category allows category and price-band comparisons and includes Black Friday |
