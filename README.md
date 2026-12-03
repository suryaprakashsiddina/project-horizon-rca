# Project Horizon — Orbit SD-WAN Branch Rollout

Project Horizon is a Salesforce Revenue Cloud Advanced (RCA) internship capstone by **Surya Prakash Siddina**. It follows a telecom provider through a two-year software-defined wide area network (SD-WAN) rollout, from configuring a product bundle and pricing a ramp quote to fulfilling the order and managing the resulting assets and contract.

## Business scenario

Orbit Networks is rolling out connectivity for Coastal Bank Group. The customer needs licenses for **12 branches in Year 1** and **30 in Year 2**, with all **30 edge routers shipped up front** and managed service included. After deployment, part of the service moves to the bank's card subsidiary. The project covers how Salesforce handles the original sale and the later changes to service ownership and billing.

## What the project covers

| Module | Salesforce area | What to look for |
| --- | --- | --- |
| 1 | Administration and security | A permission set for the site planner, approval queues, an Opportunity validation rule, and reporting for opportunities and assets. |
| 2 | Product catalog | An SD-WAN Branch Pack with required licenses and edge routers, optional managed service and LTE backup, selling models, and price book entries. |
| 3 | Configuration and qualification | 1 Gbps requires a Premium router, LTE Backup adds Managed Service, router quantity must cover license quantity, and annual revenue must be at least $1 million to qualify. |
| 4 | Pricing | Bandwidth and router-model surcharges, incremental volume discounts on licenses, and pricing simulations around tier boundaries. |
| 5 | Ramp quoting, approvals, and ordering | A 24-month quote with separate license quantities for each year, a one-time router discount, Finance and Network Planning approvals for the scenario, and order activation. |
| 6 | Dynamic Revenue Orchestrator (DRO) | Router shipment, circuit activation, and monitoring onboarding in sequence. Orders with more than 20 routers include a manual logistics approval step. |
| 7 | Asset lifecycle | Reduce Managed Service by five sites, transfer the remaining Managed Service asset to the card subsidiary, and cancel the license before the term ends. |
| 8 | Contracts and document generation | Apply the contracted router discount to a follow-on quote and generate an order form using Data Mappers, with conditional sections for the managed service SLA and bulk deployment. |
| 9 | Apex automation | An account trigger for eligibility changes, a Queueable job for deployment tasks, and a scheduled Batch Apex job for pipeline summaries. |
| 10 | Lightning Web Components (LWC) | A regional site planner that estimates licensing costs using the same pricing tiers and saves the annual estimate to an Opportunity. |
| 11 | Documentation and demo | Module walkthroughs, screenshots, calculations, and a demo outline for the quote, fulfillment, asset change, contract document, and site planner. |

## Validation scenarios

The capstone brief specifies these expected outcomes. See the implementation report for screenshots, calculations, and any differences observed during testing.

| Scenario | Expected outcome |
| --- | --- |
| Annual revenue of $500,000 vs. $1,000,000 | The first account is ineligible for the bundle. The second qualifies at the threshold. |
| 10 vs. 11 sites at 500 Mbps | The monthly license price rises from $800.00 to $872.00 because the 10% volume discount applies only to the 11th site. |
| Site planner estimates | $944.00 per month for 12 sites at 500 Mbps and $2,887.50 per month for 30 sites at 1 Gbps. |
| Two-year ramp quote at 500 Mbps | A total contract value of $78,528.00, routed to Finance and Network Planning. The 5% router discount is exactly at the Sales Manager threshold, so it does not trigger that approval. |
| Follow-on router quote | The contracted 5% discount applies to the revised $850 list price, producing a unit price of $807.50. |

## Review the project

- [Final implementation report](docs/Project-Horizon-Final-Report.pdf) for the configuration walkthrough, calculations, and test evidence.
- [Screenshots](screenshots/) for supporting images organized by module.
