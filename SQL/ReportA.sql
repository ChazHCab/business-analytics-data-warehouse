-- Report A
/*
Gross Value
*/
WITH GrossValue AS (
    SELECT
        ed.EventID,
        ed.EventName AS EventName,
        MONTH(dd.DateValue) AS Month,
        YEAR(dd.DateValue) AS Year,
        td.TicketType AS TicketType,
        td.TicketEvent AS TicketEvent,
        SUM(ef.TicketsSoldPND) AS GrossTicketValue,
        SUM(ef.MerchandiseSoldPND) AS GrossMerchValue,
        SUM(ef.TicketsSoldPND + ef.MerchandiseSoldPND) AS GrossOnsiteValue,
        SUM(ef.TicketsSoldPND) AS TicketsSold,
        SUM(ef.MerchandiseSoldPND) AS MerchandiseSold,
        SUM(ef.MerchandiseStockedPND) AS MerchandiseStocked
    FROM EventFact ef
        JOIN EventDim  ed ON ef.EventID = ed.EventID
        JOIN DateDim   dd ON dd.DateID = ed.EventStartDateID
        JOIN TicketDim td ON td.TicketID = ef.TicketID
    WHERE
        MONTH(dd.DateValue) = 1 OR MONTH(dd.DateValue) = 9 
    GROUP BY
        ed.EventID,
        ed.EventName,
        ed.EventYear,
        MONTH(dd.DateValue),
        YEAR(dd.DateValue),
        td.TicketType,
        td.TicketEvent
),
/*
Refund Value
*/
RefundValue AS(
    SELECT
        ed.EventID,
        td.TicketType AS TicketType,
        td.TicketEvent AS TicketEvent,
        SUM(rf.TicketsRefundedPND) AS TotalTicketRefund,
        SUM(rf.MerchandiseRefundedPND) AS TotalMerchRefund,
        SUM(rf.TicketsRefundedPND + rf.MerchandiseRefundedPND) AS TotalRefundValue
    FROM
        RefundFact rf
        JOIN TicketDim td ON rf.TicketID = td.TicketID
        JOIN EventFact ef ON ef.TicketID = rf.TicketID 
            AND ef.MerchandiseID = rf.MerchandiseID
        JOIN EventDim ed ON ef.EventID = ed.EventID
        JOIN DateDim dd ON ed.EventStartDateID = dd.DateID
    WHERE
        MONTH(dd.DateValue) = 1 OR MONTH(dd.DateValue) = 9
    GROUP BY
        ed.EventID,
        td.TicketType,
        td.TicketEvent
)
/*
Final Query with the first 10
Showing the Net commercial Value, Sell-through percetange and refund rate
*/
SELECT TOP 10
    COALESCE(gv.EventName, 'All events') "Event",
    COALESCE(gv.TicketType, 'All Ticket Types') "Ticket Type",
    COALESCE(gv.TicketEvent, 'All Stages') "Event Type",
    SUM(gv.GrossOnsiteValue) "Gross Onsite Value in £",
    COALESCE(SUM(rv.TotalRefundValue), 0) "Total Refund Value £",
    SUM(gv.GrossOnsiteValue) - COALESCE(SUM(rv.TotalRefundValue), 0) "Net Commercial Value",
    CASE
        WHEN SUM(gv.MerchandiseStocked) > 0
            THEN ROUND(SUM(gv.MerchandiseSold) * 100 / 
            SUM(gv.MerchandiseStocked), 2)
            ELSE 0
    END "Sell-Through %",
    CASE
        WHEN SUM(gv.GrossOnsiteValue) > 0
            THEN ROUND(COALESCE(SUM(rv.TotalRefundValue) * 100 / 
            SUM(gv.GrossOnsiteValue), 0), 2)
        ELSE 0
    END "Refund Rate %",
    RANK() OVER(
        ORDER BY SUM(gv.GrossOnsiteValue) - COALESCE(SUM(rv.TotalRefundValue), 0) DESC
    ) "Ravenue Rank"
FROM
    GrossValue gv
    LEFT JOIN RefundValue rv ON gv.EventID = rv.EventID
        AND gv.TicketType = rv.TicketType
        AND gv.TicketEvent = rv.TicketEvent
GROUP BY
    gv.EventName, 
    gv.TicketType, 
    gv.TicketEvent
ORDER BY
    "Net Commercial Value" DESC;