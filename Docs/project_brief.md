# Project Brief: Cart Abandonment Analysis

**Project:** Why do shoppers abandon their carts? A multi-category e-commerce analysis
**Lifecycle phase:** 1 of 6, Ask (Ask → Prepare → Process → Analyze → Share → Act)
**Status:** ✅ Complete
**Author:** Hitarth | **Last updated:** 2026-12-02

---

## 1. Business Context

A large online multi-category store sells across electronics, appliances,
computers, apparel, furniture and more. Every customer action is tracked:
viewing a product, adding it to the cart, and purchasing.

Many shoppers add products to their cart and leave without buying. These are
customers who have already shown clear buying intent, so each abandoned cart
is revenue the store came close to earning. Recovering even a small share is
usually far cheaper than acquiring new customers through paid ads.

## 2. Problem Statement

> The store is losing potential revenue because a large share of carts are
> abandoned, and it does not know **where in the journey, in which categories
> and price ranges, among which customers, or at what times** this happens
> most, so it cannot decide **which fixes and recovery campaigns to prioritise.**

## 3. Stakeholders

| Stakeholder                      | Role                                    | Decision they will make                                 |
| -------------------------------- | --------------------------------------- | ------------------------------------------------------- |
| **Head of E-commerce** (primary) | Requested the analysis                  | Where to focus budget and team effort                   |
| Marketing / CRM                  | Runs reminder emails, push, retargeting | Who to target with cart recovery, and how soon          |
| Category Managers                | Own categories, pricing and brands      | Whether specific categories or price points need action |
| Product / UX                     | Owns the website journey                | Whether parts of the shopping journey need redesign     |

## 4. Key Business Questions

| #   | Question                                                                                                         | Why it matters                              |
| --- | ---------------------------------------------------------------------------------------------------------------- | ------------------------------------------- |
| Q1  | What is the cart abandonment rate overall, and how does it change week by week and between October and November? | Sizes the problem and shows the trend       |
| Q2  | Across view → cart → purchase, where is the biggest drop-off, and does it differ by category?                    | Shows where the journey breaks              |
| Q3  | Which categories, brands and price bands have the highest abandonment rates?                                     | Tells category managers where to act        |
| Q4  | Do new and returning customers abandon at different rates?                                                       | Decides who to target                       |
| Q5  | Does abandonment vary by hour, day of week, or during the Black Friday period?                                   | Decides when to intervene                   |
| Q6  | What share of abandoners come back and buy within 1, 3 or 7 days?                                                | Separates lost sales from delayed purchases |
| Q7  | What is the total value of abandoned carts, and what would a 5% or 10% recovery be worth?                        | Turns the analysis into money               |

## 5. Hypotheses

Stated before looking at the data, then tested in the Analyze phase.

| #   | Hypothesis                                                                                                                     | Tested by |
| --- | ------------------------------------------------------------------------------------------------------------------------------ | --------- |
| H1  | Higher-priced items (e.g. electronics, appliances) are abandoned more often, because shoppers compare prices before committing | Q3        |
| H2  | Abandonment rises during the Black Friday period, as shoppers add items to compare deals                                       | Q5        |
| H3  | Returning customers abandon less than first-time visitors                                                                      | Q4        |
| H4  | A large share of "abandoned" carts are delayed purchases completed within 7 days                                               | Q6        |
| H5  | A small number of categories account for most of the abandoned cart value                                                      | Q3, Q7    |

## 6. KPIs

**Analysis grain:** the raw data is one row per user event. Most KPIs are
calculated at the **session** grain (one `user_session`).

| KPI                       | Formula                                                                  | Grain   |
| ------------------------- | ------------------------------------------------------------------------ | ------- |
| View-to-Cart Rate         | Sessions with ≥1 cart event ÷ Sessions with ≥1 view event                | Session |
| Cart-to-Purchase Rate     | Sessions with a cart event and a purchase ÷ Sessions with ≥1 cart event  | Session |
| **Cart Abandonment Rate** | Sessions with a cart event and no purchase ÷ Sessions with ≥1 cart event | Session |
| Session Conversion Rate   | Sessions with ≥1 purchase ÷ All sessions                                 | Session |
| 7-Day Recovery Rate       | Abandoning users who purchase within 7 days ÷ All abandoning users       | User    |
| Abandoned Cart Value      | Sum of the prices of items carted in abandoned sessions                  | Session |
| Average Order Value (AOV) | Purchase revenue ÷ Sessions with a purchase                              | Session |

## 7. Definition of an "Abandoned Cart"

There is no single industry standard, so this project uses two definitions
and compares them.

**Primary: session-level.**
A `user_session` with at least one `cart` event and **no** `purchase` event.
_Why:_ simple, easy to explain, and reflects a single shopping visit.

**Secondary: user-level, 7-day window.**
A `cart` event by a user that is **not** followed by a `purchase` by the
same user within 7 days.
_Why:_ many shoppers add to cart, leave and buy later. This separates truly
lost sales from delayed purchases.

The gap between the two rates shows how much "abandonment" is really just
customers taking their time. That decides whether recovery campaigns are
worth running and how soon they should trigger.

See `decision_log.md`, entry #1.

## 8. Scope, Assumptions and Limitations

**In scope**

- Dataset: _eCommerce behavior data from multi category store_ (REES46, via Kaggle)
- Period: 1 October 2019 – 30 November 2019
- Events: `view`, `cart`, `purchase`

**Assumptions**

- `user_id` identifies the same customer across sessions.
- `user_session` correctly groups events into one visit.
- A `purchase` event means a completed order.
- `price` is the product's price at the time of the event. The currency is
  not stated in the source, so values are reported in the dataset's units.

**Limitations: what this data cannot tell us**

- **Why** a shopper abandoned. There is no checkout-step, shipping-cost,
  payment-failure or survey data, so causes are **inferred from patterns, not proven**.
- There is no remove-from-cart event, so a cart emptied before leaving
  cannot be detected. _(To be confirmed in Phase 2.)_
- "New vs. returning" can only be judged **within the two-month window**;
  a customer's history before October 2019 is unknown.
- No device, traffic source, location or demographic data.

## 9. Risks to Check Early (Phase 2–3)

- Purchases with no `cart` event in the same session (e.g. a "buy now" flow).
  These affect the funnel and must be handled consistently.
- Missing `category_code` and `brand` values, which limit category analysis.
- Sessions that span midnight or several days, which affect the timing analysis.
- Zero or unusual prices.

## 10. Success Criteria

The project succeeds if it delivers:

1. A defensible cart abandonment rate under both definitions.
2. A verdict (supported / not supported) on each hypothesis, with evidence.
3. The top 3 segments where abandonment and lost value are highest.
4. An estimate of the revenue at stake and the realistic recovery potential.
5. **3 prioritised, actionable recommendations**, each with an owner and a
   metric to track.
6. A Power BI dashboard that stakeholders can explore themselves.

## 11. Where Each Phase Lives in This Repo

| Phase      | Location                                              |
| ---------- | ----------------------------------------------------- |
| 1. Ask     | `docs/project_brief.md`, `excel/` (metric dictionary) |
| 2. Prepare | `src/`, `sql/01–02`, `docs/data_dictionary.md`        |
| 3. Process | `sql/03–04`, `docs/decision_log.md`                   |
| 4. Analyze | `sql/05–10`, `notebooks/`                             |
| 5. Share   | `dashboards/`, `README.md`                            |
| 6. Act     | `docs/recommendations.md`                             |

## 12. Tools

- **PostgreSQL:** storage, cleaning, modelling and core analysis
- **Python (pandas, SQLAlchemy):** loading, recovery-window analysis, EDA
- **Power BI:** interactive dashboard
- **Excel:** metric dictionary and stakeholder summary
- **Git and GitHub:** version control and documentation

---

_Next phase → Prepare: see [data_dictionary.md](data_dictionary.md)_
