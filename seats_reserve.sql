use test_kino;

create view seats_reserve as
select 
	scr.ScreeningDateTime, 
	scr.HallID, 
	Seats.RowNumber, 
	Seats.SeatNumber,
	case
		when count(Tickets.TicketNumber) = 0 then false
        WHEN SUM(CASE WHEN Tickets.WasRefunded = FALSE THEN 1 ELSE 0 END) > 0 THEN TRUE
        ELSE FALSE
	end as Reserved
from Screenings scr
join Seats on Seats.HallID = scr.HallID
left join Tickets on
	Tickets.HallID = scr.HallID
    and Tickets.ScreeningDateTime = scr.ScreeningDateTime
    and Tickets.RowNumber = seats.RowNumber
    and Tickets.SeatNumber = seats.SeatNumber
GROUP BY scr.ScreeningDateTime, scr.HallID, Seats.RowNumber, Seats.SeatNumber;