CREATE TABLE ShipmentRateData (
    ShipmentID VARCHAR(20) PRIMARY KEY,
    OriginHub VARCHAR(15),
    DestHub VARCHAR(15),
    DestZip VARCHAR(10),
    ShippingZone INT,
    ActualWeightLbs DECIMAL(8,2),
    LengthIn DECIMAL(6,2),
    WidthIn DECIMAL(6,2),
    HeightIn DECIMAL(6,2),
    DimDivisor INT, -- Standard 139 for commercial parcel
    BaseParcelRate DECIMAL(10,2),
    FuelSurchargePct DECIMAL(5,3),
    ResidentialFlag BIT,
    OversizeFlag BIT
);

CREATE TABLE ZoneSkipLinehaulRates (
    OriginHub VARCHAR(15),
    DestHub VARCHAR(15),
    LTL_LinehaulCost DECIMAL(10,2),
    LocalInjectionFeePerPkg DECIMAL(10,2),
    PRIMARY KEY (OriginHub, DestHub)
);
