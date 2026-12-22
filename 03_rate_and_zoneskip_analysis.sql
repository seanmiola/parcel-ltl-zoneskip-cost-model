-- 1. Dimensional Weight, Accessorial & Fuel Surcharge Exposure per Shipment
WITH RatedShipments AS (
    SELECT 
        ShipmentID,
        OriginHub,
        DestHub,
        ShippingZone,
        ActualWeightLbs,
        CEILING((LengthIn * WidthIn * HeightIn) / CAST(DimDivisor AS DECIMAL(10,2))) AS DimWeightLbs,
        CASE 
            WHEN CEILING((LengthIn * WidthIn * HeightIn) / CAST(DimDivisor AS DECIMAL(10,2))) > ActualWeightLbs 
            THEN CEILING((LengthIn * WidthIn * HeightIn) / CAST(DimDivisor AS DECIMAL(10,2)))
            ELSE ActualWeightLbs 
        END AS BillableWeightLbs,
        BaseParcelRate,
        CASE WHEN ResidentialFlag = 1 THEN 5.65 ELSE 0.00 END AS ResidentialFee,
        CASE WHEN OversizeFlag = 1 THEN 24.00 ELSE 0.00 END AS OversizeFee,
        ROUND((BaseParcelRate + (CASE WHEN ResidentialFlag = 1 THEN 5.65 ELSE 0 END) + (CASE WHEN OversizeFlag = 1 THEN 24.00 ELSE 0 END)) * FuelSurchargePct, 2) AS FuelSurchargeAmt
    FROM ShipmentRateData
)
SELECT 
    ShipmentID,
    DestHub,
    ShippingZone,
    ActualWeightLbs,
    DimWeightLbs,
    (BillableWeightLbs - ActualWeightLbs) AS DimWeightPenaltyLbs,
    BaseParcelRate,
    (ResidentialFee + OversizeFee) AS TotalAccessorials,
    FuelSurchargeAmt,
    (BaseParcelRate + ResidentialFee + OversizeFee + FuelSurchargeAmt) AS TotalDirectParcelCost
FROM RatedShipments
ORDER BY DimWeightPenaltyLbs DESC;

-- 2. Direct Parcel vs. LTL Zone-Skip Consolidation Savings Model
WITH LaneSummary AS (
    SELECT 
        s.OriginHub,
        s.DestHub,
        COUNT(*) AS PackageCount,
        SUM(
            s.BaseParcelRate 
            + (CASE WHEN s.ResidentialFlag = 1 THEN 5.65 ELSE 0 END) 
            + (CASE WHEN s.OversizeFlag = 1 THEN 24.00 ELSE 0 END)
            + ROUND((s.BaseParcelRate + (CASE WHEN s.ResidentialFlag = 1 THEN 5.65 ELSE 0 END) + (CASE WHEN s.OversizeFlag = 1 THEN 24.00 ELSE 0 END)) * s.FuelSurchargePct, 2)
        ) AS DirectParcelTotalSpend
    FROM ShipmentRateData s
    GROUP BY s.OriginHub, s.DestHub
)
SELECT 
    l.OriginHub,
    l.DestHub,
    l.PackageCount,
    CAST(l.DirectParcelTotalSpend AS DECIMAL(10,2)) AS DirectParcelSpend,
    CAST((z.LTL_LinehaulCost + (l.PackageCount * z.LocalInjectionFeePerPkg)) AS DECIMAL(10,2)) AS ZoneSkipTotalCost,
    CAST((l.DirectParcelTotalSpend - (z.LTL_LinehaulCost + (l.PackageCount * z.LocalInjectionFeePerPkg))) AS DECIMAL(10,2)) AS NetZoneSkipSavings,
    CASE 
        WHEN l.DirectParcelTotalSpend > (z.LTL_LinehaulCost + (l.PackageCount * z.LocalInjectionFeePerPkg)) 
        THEN 'RECOMMEND ZONE-SKIP'
        ELSE 'KEEP DIRECT PARCEL (BELOW BREAKEVEN VOLUME)'
    END AS RoutingDecision
FROM LaneSummary l
JOIN ZoneSkipLinehaulRates z ON l.OriginHub = z.OriginHub AND l.DestHub = z.DestHub;
