use test_kino;

delimiter //
create procedure try_reserve_ticket(
	p_TicketNumber VARCHAR(20),
    p_TicketSeries VARCHAR(20),
    p_FiscalDocumentNumber VARCHAR(20),
    p_ScreeningDateTime DATETIME,
    p_HallID INT,
    p_RowNumber INT,
    p_SeatNumber INT,
    p_PurchasedWithPushkinCard BOOLEAN,
    out succes  BOOLEAN
    )
begin
	if exists (
			select 1 from Tickets where 
				Tickets.TicketNumber = p_TicketNumber 
				and Tickets.TicketSeries = p_TicketSeries
		) then 
        set succes = false;
	elseif not exists (
			select 1
			from seats_reserve s_r 
			where 
				s_r.ScreeningDateTime = p_ScreeningDateTime 
				and s_r.HallID = p_HallID
				and s_r.RowNumber = p_RowNumber
				and s_r.SeatNumber = p_SeatNumber
				and s_r.Reserved = false
		) then
        set succes = false;
	else
		begin
			DECLARE EXIT HANDLER FOR SQLEXCEPTION set succes =  FALSE;
			insert into tickets (TicketNumber, TicketSeries, FiscalDocumentNumber, ScreeningDateTime, HallID, RowNumber, SeatNumber, PurchasedWithPushkinCard, WasRefunded) VALUES
				(p_TicketNumber, p_TicketSeries, p_FiscalDocumentNumber, p_ScreeningDateTime, p_HallID, p_RowNumber, p_SeatNumber, p_PurchasedWithPushkinCard, false);
			set succes = true;
		end;
	end if;
end //
delimiter ;
    