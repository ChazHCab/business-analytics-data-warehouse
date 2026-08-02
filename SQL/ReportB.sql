-- Report B
/*
Ticket Performance
*/
WITH TicketPerformance AS(
    SELECT
        td.TicketType,
        td.TicketEvent,
        ed.EventYear,
        COUNT(DISTINCT ef.EventID) AS EventCount,
        AVG(ef.SpectatorsNumber) AS AVGSpectators,
        AVG(ef.TicketsSold) AS AVGTicketSold,
        ROUND(
                SUM(CAST(ef.TicketsSold AS FLOAT)) 
                / NULLIF(SUM(ef.SpectatorsNumber), 0), 2
            ) AS ConverstionRate,
        ROUND(
                SUM(ef.PromotionRevenue) 
                / NULLIF(SUM(CAST(ef.PromotionCost AS FLOAT)), 0), 2
            ) AS PromotionROI,
        ROUND(
                SUM(ef.VIPSpectatorsNumber) 
                / SUM(CAST(ef.TicketsSold AS FLOAT)), 2
            ) AS VIPShare,
        SUM(ef.PromotionCost) AS TotalPromotionCost
    FROM 
        TicketDim td
        JOIN EventFact ef ON td.TicketID = ef.TicketID
        JOIN EventDim ed ON ef.EventID = ed.EventID
    GROUP BY
        td.TicketType,
        td.TicketEvent,
        ed.EventYear
),
YearlyAVG AS(
    SELECT
        *,
        AVG(ConverstionRate) OVER(
            PARTITION BY EventYear
        ) AS ChampionShipAVG,
        AVG(TotalPromotionCost) OVER(
            PARTITION BY EventYear
        ) AS AVGYearPromotionCost
    FROM
        TicketPerformance
)
SELECT
    TicketType "Ticket Type",
    TicketEvent "Event",
    EventYear "Year",
    EventCount "No Events",
    AVGSpectators "AVG Spectators",
    AVGTicketSold "AVG Ticket Sold",
    ConverstionRate "Conversion Rate",
    PromotionROI "Promotion ROI",
    VipShare "VIP Share",
    RANK() OVER(
        PARTITION BY EventYear
        ORDER BY PromotionROI ASC
    ) "Rank"
FROM
    YearlyAVG
WHERE
    ConverstionRate < ChampionshipAVG
    AND TotalPromotionCost > AVGYearPromotionCost
ORDER BY PromotionROI ASC