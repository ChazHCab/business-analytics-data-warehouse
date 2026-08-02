-- Query 1
/*
OLAP
Goal:
This query compare all the venues where the events have taken plaece grouped by month and year to identify which venue
provided the highest profit.
This will help the business to dexide where to host the future events in order to maxismise their profits
*/
SELECT
    COALESCE(CONCAT(sd.StadiumName, ', ', ld.LocationCity), 'All Venue') "Venue Event",
    COALESCE(CAST(MONTH(dd.DateValue) AS CHAR ), 'All Month') "Month",
    COALESCE(CAST(YEAR(dd.DateValue) AS CHAR), 'All Year') "Year",
    SUM(ef.TicketsSold) "Ticket Sold",
    SUM(ef.PromotionCost) "Promotion Cost",
    SUM(ef.PromotionRevenue) "Promotion Ravenue",
    SUM(ef.PromotionRevenue - ef.PromotionCost) "Profit"
FROM
    EventFact ef
    JOIN EventDim ed ON ef.EventID = ed.EventID
    JOIN GameFact gf ON ed.EventID = gf.EventID
    JOIN StadiumDim sd ON gf.StadiumID = sd.StadiumID 
    JOIN LocationDim ld ON sd.StadiumLocationID = ld.LocationID
    JOIN DateDim dd ON ed.EventStartDateID = dd.DateID
GROUP BY CUBE(
    CONCAT(sd.StadiumName, ', ', ld.LocationCity),
    MONTH(dd.DateValue),
    YEAR(dd.DateValue)
)

-- Query 2
/*
OLAP
Goal:
This query compare how much merchandise each provider sold this year and during the previous year to understand if the selling are increasing or decreassing and which
provider are performing well.
The business can check which provider perform better so they can provide more stock to them and or also offer them a partnership
*/
SELECT
    COALESCE(p.ProviderName, 'All Providers') "Provider",
    COALESCE(CAST(YEAR(dd.DateValue) AS CHAR), 'All Years') "Year",
    SUM(os.MerchandiseSold)  "Total Merch Sold",
    COALESCE(LAG(SUM(os.MerchandiseSold)) OVER (
        PARTITION BY p.ProviderName
        ORDER BY YEAR(dd.DateValue)
    ), 0) "Previous Year Sales"
FROM 
    OnlineSalesFact os
    JOIN MerchandiseDim m ON os.MerchandiseID = m.MerchandiseID
    JOIN ProviderDim p ON m.MerchandiseProviderID = p.ProviderID
    JOIN DateDim dd ON os.DateID = dd.DateID
GROUP BY ROLLUP(
    p.ProviderName, 
    YEAR(dd.DateValue)
)
ORDER BY 
    p.ProviderName, 
    YEAR(dd.DateValue) DESC

-- Query 3
/*
Goal:
This query shows which ticket type produce more profit yearly and will sort them according to the profit earned and it also 
check wheter the type of tickets are above or below the average.
This will help the business to check which type of ticket provide more profit so they can understand where to spend their money in the future
*/
SELECT
    td.TicketType "Ticket Type",
    YEAR(dd.DateValue) "Year",
    SUM(ef.TicketsSold) "Quantity",
    SUM(ef.TicketsSoldPND) "Ticket Ravenue",
    DENSE_RANK() OVER(
        PARTITION BY YEAR(dd.DateValue)
        ORDER BY
            SUM(ef.TicketsSoldPND) DESC
    ) "Profit Rank",
    IIF(
        SUM(ef.TicketsSoldPND) >= AVG(SUM(ef.TicketsSoldPND)) 
        OVER(PARTITION BY YEAR(dd.DateValue)), 
        'Above Yearly AVG', 'Below Yearly AVG'
        ) "Ravenue Status"
FROM
    TicketDim td
    JOIN EventFact ef ON td.TicketID = ef.TicketID
    JOIN EventDim ed ON ef.EventID = ed.EventID
    JOIN DateDim dd ON ed.EventStartDateID = dd.DateID
GROUP BY
    td.TicketType,
    YEAR(dd.DateValue)
ORDER BY
    YEAR(dd.DateValue) DESC,
    td.TicketType

-- Query 4
/*
Goal:
This query evaluate if the refunded tickets, the previous year ticket or the first refund of the year are increasing or decreasing through the year
and this will help the business to understand if there is any problem on the refunded ticket and to check if the refund are getting better or worse, this will help 
the business to minimise the lost and make a good decisions for the next events
*/
SELECT
    YEAR(dd.DateValue) "Year",
    rd.RefundType "Refund Type",
    SUM(rf.TicketsRefunded) "Refunded Tickets",
    COALESCE(LAG(SUM(rf.TicketsRefunded))OVER(
        PARTITION BY rd.RefundType
        ORDER BY YEAR(dd.DateValue)
    ), 0) "Previous Year Refunds",
    FIRST_VALUE(SUM(rf.TicketsRefunded))OVER(
        PARTITION BY rd.RefundType
        ORDER BY YEAR(dd.DateValue)
    ) "First Record of Refund total"
FROM
    DateDim dd
    JOIN RefundFact rf ON dd.DateID = rf.DateID
    JOIN RefundDim rd ON rf.RefundID = rd.RefundID
GROUP BY
    YEAR(dd.DateValue),
    rd.RefundType

-- Query 5
/*
Goal:
In this query evaluate which champion is the most used accross all the events helping the developers to know which champion need to be balanced or patched and
it also help the business to decide which champion to focus on to release new merchandises.
*/
SELECT
    COALESCE(cd.ChampionName, 'All Champions') "Champion",
    COALESCE(CAST(YEAR(dd.DateValue) AS CHAR), 'All year') "Year",
    COUNT(pigd.GameID) "Games Played",
    CONCAT(ROUND(CUME_DIST()OVER(
        ORDER BY COUNT(pigd.GameID)
    )*100, 2),'%') "Popularity Percentile"
FROM
    PlayerInGameDim pigd
    JOIN ChampionDim cd ON pigd.ChampionID = cd.ChampionID
    JOIN GameDim gd ON pigd.GameID = gd.GameID
    JOIN GameFact gf ON gd.GameID = gf.GameID
    JOIN DateDim dd ON gf.DateID = dd.DateID
GROUP BY ROLLUP(
    cd.ChampionName,
    YEAR(dd.DateValue)
)
ORDER BY cd.ChampionName

-- Query 6
/*
Goal:
This Query evaluate the yearly performance of every player showing their Kills, Deaths and Assits(KDA) so the management of every club are able to identify
good candidates for their club or player that need to improve their skills.
*/
SELECT
    pd.PlayerGameName "Player",
    cd.ClubName "Club Name",
    YEAR(dd.DateValue) "Year",
    SUM(prd.PRKills) "Total Kill",
    SUM(prd.PRDeaths) "Total Deaths",
    SUM(prd.PRAssists) "Total Assits",
    DENSE_RANK()OVER(
        PARTITION BY YEAR(dd.DateValue)
        ORDER BY SUM(prd.PRKills) DESC
    ) "Kill Rank",
    ROUND(
        CAST(SUM(prd.PRKills) + SUM(prd.PRAssists) AS FLOAT) / IIF(SUM(prd.PRDeaths) = 0, 1, SUM(prd.PRDeaths)), 2
        ) "KDA Ratio",
    IIF(SUM(prd.PRKills) >= SUM(prd.PRDeaths), 'Renew Contract / Recruite', 'Need more training') "Notes Player"
FROM
    PlayerDim pd
    JOIN PlayerInGameDim pigd ON pd.PlayerID = pigd.PlayerID
    JOIN ClubDim cd ON pigd.ClubID = cd.ClubID
    JOIN PersonalRecordDim prd ON pigd.PRID = prd.PRID
    JOIN GameFact gf ON pigd.GameID = gf.GameID
    JOIN DateDim dd ON gf.DateID = dd.DateID
GROUP BY
    pd.PlayerGameName,
    cd.ClubName,
    YEAR(dd.DateValue)
ORDER BY 
    YEAR(dd.DateValue) DESC,
    "Kill Rank"