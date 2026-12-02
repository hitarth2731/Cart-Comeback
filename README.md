# 🛒 Cart Comeback

**Why do shoppers abandon their carts, and how can a multi-category online
store win them back?**

An end-to-end analysis of ~2 months of e-commerce clickstream data
(Oct–Nov 2019), from defining the problem to sizing the revenue at stake
and recommending what to fix first.

## Status

🚧 In progress: Phase 1 (Ask) ✅ complete · Phase 2 (Prepare) next

## Business problem

A large share of shoppers add products to their cart and leave without buying.
These are customers who already showed clear buying intent. This project finds
**where in the journey, in which categories and price ranges, among which
customers and at what times** carts are abandoned, estimates the revenue at
stake, and recommends what to fix first.

## Stakeholder

Head of E-commerce at a multi-category online retailer, supported by the
Marketing/CRM, Category Management and Product/UX teams.

## Key questions

1. How big is the cart abandonment problem, and how does it change over time?
2. Where in the view → cart → purchase journey do shoppers drop off?
3. Which categories, brands and price bands are abandoned most?
4. Do new and returning customers behave differently?
5. Does abandonment change by time of day, day of week, or during Black Friday?
6. How many abandoners come back and buy within 7 days?
7. How much revenue is at stake, and how much could be recovered?

## Data

- _eCommerce behavior data from multi category store_ (REES46, via Kaggle):
  October–November 2019 clickstream events (view, cart, purchase)
- Raw data is not stored in this repo because of its size.

## Approach

This project follows the Data Analysis Lifecycle:
**Ask → Prepare → Process → Analyze → Share → Act**

| Phase      | Status | Output                                                                        |
| ---------- | ------ | ----------------------------------------------------------------------------- |
| 1. Ask     | ✅     | [Project brief](docs/project_brief.md) · [Decision log](docs/decision_log.md) |
| 2. Prepare | ⏳     | Data loaded into PostgreSQL, data dictionary                                  |
| 3. Process | ⏳     | Data quality checks, cleaned tables                                           |
| 4. Analyze | ⏳     | SQL analysis, Python notebooks                                                |
| 5. Share   | ⏳     | Power BI dashboard                                                            |
| 6. Act     | ⏳     | Recommendations memo                                                          |

## Tools

PostgreSQL (cleaning, modelling, analysis) · Python (loading, EDA) ·
Power BI (dashboard) · Excel (metric dictionary)

## Key findings

_Coming after Phase 4._

## License

MIT
