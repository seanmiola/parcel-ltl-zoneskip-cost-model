# Parcel & LTL Zone-Skip, Dimensional Weight & Fuel Surcharge Model (T-SQL)

## Overview
A relational transportation cost and network routing model built in **T-SQL** that calculates dimensional weight penalties, isolates residential and oversize accessorial exposure, tracks multi-carrier fuel surcharge spend, and evaluates breakeven consolidation savings for **LTL zone-skipping** versus direct parcel shipping.

## Business Problem
High-zone parcel shipments suffer from compounding dimensional weight markups, oversize handling fees, and fuel surcharges—yet consolidating into LTL zone-skip linehaul only saves money once lane package density clears fixed linehaul breakeven thresholds.

## Solution Architecture
1. **Dimensional Weight & Accessorial Engine (`01_schema.sql` & `03_rate_and_zoneskip_analysis.sql`):** Computes billable weight (`CEILING((L * W * H) / 139)` vs. actual weight), isolates dimensional weight penalties, and calculates exact residential, oversize, and percentage-based fuel surcharge costs per package.
2. **Zone-Skip Breakeven & Routing Model:** Compares total direct parcel spend against consolidated LTL linehaul plus destination local-injection fees (`LTL_LinehaulCost + PackageCount * LocalInjectionFeePerPkg`) to flag whether a lane has enough density to justify zone-skipping.

## Tools Used
* **T-SQL / Azure SQL Database** (Common Table Expressions, `CEILING()` dimensional math, conditional fee logic, breakeven modeling)
<img width="387" height="137" alt="image" src="https://github.com/user-attachments/assets/4d6d2272-1857-48fd-8536-702d8eea3479" />
<img width="297" height="132" alt="image" src="https://github.com/user-attachments/assets/37a972f8-3c05-46c8-a0fc-20e2e770daac" />
<img width="1330" height="86" alt="image" src="https://github.com/user-attachments/assets/0065d495-9631-4c98-a065-d63a2c4d921e" />



