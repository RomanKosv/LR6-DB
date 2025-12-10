use test_kino;

delimiter //
create procedure try_refund_ticket(
	p_TicketNumber VARCHAR(20),
    p_TicketSeries VARCHAR(20),
    out success boolean
    )
begin
	DECLARE EXIT HANDLER FOR SQLEXCEPTION set success =  FALSE;
    update tickets t
    set t.WasRefunded = true
    where 
		t.TicketNumber = p_TicketNumber
        and t.TicketSeries = p_TicketSeries
        and t.WasRefunded = false;
	IF ROW_COUNT() = 0 THEN
        SET success = FALSE;
    ELSE
        SET success = TRUE;
    END IF;
end//
delimiter ;